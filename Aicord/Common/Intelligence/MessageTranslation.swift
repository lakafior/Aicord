//
//  MessageTranslation.swift
//  Aicord
//
//  "Translate" in the message menu and automatic translation, with Apple's
//  Translation on this device. No language model and no network once a
//  language is downloaded.
//

import AicordKit
import NaturalLanguage
import SwiftUI

#if !os(visionOS)
  @preconcurrency import Translation

  @MainActor
  @Observable
  final class MessageTranslator {
    static let shared = MessageTranslator()

    enum State: Equatable {
      case working
      /// The language pair isn't downloaded; the view asks the system to get it.
      case needsDownload(source: Locale.Language, target: Locale.Language)
      /// The reader declined the system's download sheet; it only returns on a tap.
      case downloadAvailable(source: Locale.Language, target: Locale.Language)
      case translated(text: String, source: Locale.Language)
      case failed(String)
    }

    /// Who goes first: the reader's own request, then messages on screen.
    enum Priority: Int, Comparable {
      case manual, visible
      static func < (a: Priority, b: Priority) -> Bool { a.rawValue < b.rawValue }
    }

    private struct Waiter {
      let token: UUID
      let priority: Priority
      let since: ContinuousClock.Instant
      let continuation: CheckedContinuation<Bool, Never>
    }

    var states: [MessageSnowflake: State] = [:]
    /// Counts finished downloads, so visible messages try again.
    var downloads = 0
    /// Messages whose translation the reader switched back to the original.
    private(set) var showingOriginal: Set<MessageSnowflake> = []
    /// The text each translation was made from, so an edited message drops it.
    @ObservationIgnored private var sourceTexts: [MessageSnowflake: String] = [:]
    /// Automatic translations the reader closed, so they don't come back.
    @ObservationIgnored private var dismissed: Set<MessageSnowflake> = []
    /// Automatic translations under way, so a message isn't started twice at once.
    @ObservationIgnored private var inFlight: Set<MessageSnowflake> = []
    /// Language pairs the reader was already asked to download, so the prompt shows once.
    @ObservationIgnored private var prompted: Set<String> = []
    @ObservationIgnored private var sessions: [String: TranslationSession] = [:]
    /// A session takes one request at a time, so translations run one after the other.
    @ObservationIgnored private var busy = false
    @ObservationIgnored private var waiting: [Waiter] = []

    static var target: Locale.Language {
      let saved =
        UserDefaults.standard.string(forKey: IntelligencePreferences.Key.translationTarget) ?? ""
      let language =
        saved.isEmpty
        ? (Locale.preferredLanguages.first.map(Locale.Language.init(identifier:))
          ?? Locale.current.language)
        : Locale.Language(identifier: saved)
      return base(language)
    }

    /// "de-DE" becomes "de": availability and sessions are keyed by language, not region.
    static func base(_ language: Locale.Language) -> Locale.Language {
      guard let code = language.languageCode else { return language }
      return Locale.Language(languageCode: code, script: language.script, region: nil)
    }

    nonisolated static func supportedLanguages() async -> [Locale.Language] {
      await LanguageAvailability().supportedLanguages
    }

    nonisolated static func status(from source: Locale.Language, to target: Locale.Language) async
      -> LanguageAvailability.Status
    {
      await LanguageAvailability().status(from: source, to: target)
    }

    static func name(of language: Locale.Language) -> String {
      Locale.current.localizedString(forIdentifier: language.minimalIdentifier)
        ?? language.minimalIdentifier
    }

    /// The language a message is written in, when the recogniser is fairly sure.
    static func detect(_ text: String) -> Locale.Language? {
      let recognizer = NLLanguageRecognizer()
      recognizer.processString(text)
      guard let (language, confidence) = recognizer.languageHypotheses(withMaximum: 1).first,
        confidence > 0.35, language != .undetermined
      else { return nil }
      return base(Locale.Language(identifier: language.rawValue))
    }

    static func sameLanguage(_ a: Locale.Language, _ b: Locale.Language) -> Bool {
      a.languageCode == b.languageCode
        && (a.script == nil || b.script == nil || a.script == b.script)
    }

    /// The message text worth translating: mentions as names, emoji codes kept, lines kept.
    static func text(of message: DiscordChannel.PartialMessage) -> String {
      var names: [String: String] = [:]
      for user in message.mentions ?? [] {
        names[user.id.rawValue] = user.global_name ?? user.username
      }
      return (message.content ?? "")
        .components(separatedBy: .newlines)
        .map { IntelligenceText.clean($0, userNames: names) }
        .joined(separator: "\n")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func isShowing(_ id: MessageSnowflake) -> Bool { states[id] != nil }

    func isTranslated(_ id: MessageSnowflake) -> Bool {
      if case .translated = states[id] { return true }
      return false
    }

    /// True when a finished translation was made from a text the message no longer has.
    func isStale(_ message: DiscordChannel.PartialMessage) -> Bool {
      guard isTranslated(message.id) else { return false }
      return sourceTexts[message.id] != Self.text(of: message)
    }

    /// Drops the translation of an edited message; the original shows again.
    func discardIfStale(_ message: DiscordChannel.PartialMessage) {
      guard isStale(message) else { return }
      states[message.id] = nil
      showingOriginal.remove(message.id)
      sourceTexts[message.id] = nil
      dismissed.remove(message.id)
    }

    /// From the message menu.
    func translate(_ message: DiscordChannel.PartialMessage) {
      discardIfStale(message)
      let text = Self.text(of: message)
      let target = Self.target
      guard !text.isEmpty else { return }
      showingOriginal.remove(message.id)
      guard let source = Self.detect(text) else {
        states[message.id] = .failed(String(localized: "Couldn't tell which language this is."))
        return
      }
      if Self.sameLanguage(source, target) {
        states[message.id] = .failed(
          String(localized: "This message is already in \(Self.name(of: target))."))
        return
      }
      states[message.id] = .working
      Task {
        switch await Self.status(from: source, to: target) {
        case .installed:
          await run(message.id, text: text, source: source, target: target, priority: .manual)
        case .supported:
          states[message.id] = .needsDownload(source: source, target: target)
        case .unsupported:
          states[message.id] = .failed(
            String(localized: "Translation from \(Self.name(of: source)) isn't available."))
        @unknown default:
          states[message.id] = .failed(String(localized: "Translation isn't available."))
        }
      }
    }

    /// The translation to show in place of the text, nil while the original shows.
    func replacement(for message: DiscordChannel.PartialMessage) -> String? {
      let id = message.id
      guard !showingOriginal.contains(id), case .translated(let text, _) = states[id],
        !isStale(message)
      else { return nil }
      return text
    }

    /// "Show Original" / "Show Translation": a switch, the translation is kept.
    func toggleOriginal(_ id: MessageSnowflake) {
      if showingOriginal.contains(id) {
        showingOriginal.remove(id)
      } else {
        showingOriginal.insert(id)
      }
    }

    /// Closes a note (failure, download offer); an automatic translation stays away.
    func hide(_ id: MessageSnowflake) {
      states[id] = nil
      showingOriginal.remove(id)
      dismissed.insert(id)
    }

    /// Translates a message on its own when its language is one picked in
    /// Settings. If the language isn't downloaded yet, asks once, visibly.
    func translateAutomatically(_ message: DiscordChannel.PartialMessage) async {
      let codes =
        UserDefaults.standard.string(
          forKey: IntelligencePreferences.Key.autoTranslateLanguages) ?? ""
      discardIfStale(message)
      guard !codes.isEmpty, !dismissed.contains(message.id), states[message.id] == nil,
        inFlight.insert(message.id).inserted
      else { return }
      defer { inFlight.remove(message.id) }
      let text = Self.text(of: message)
      guard text.count >= 4, let source = Self.detect(text) else { return }
      let target = Self.target
      let wanted = codes.split(separator: ",").map {
        Self.base(Locale.Language(identifier: String($0)))
      }
      guard wanted.contains(where: { Self.sameLanguage($0, source) }),
        !Self.sameLanguage(source, target)
      else { return }
      let key = Self.key(source, target)
      let status = await Self.status(from: source, to: target)
      guard status != .unsupported else { return }
      // The status can lag behind what is usable, so the session decides. Only when
      // it fails does the reader get the download prompt, and only once per pair.
      await run(message.id, text: text, source: source, target: target, quietly: true)
      guard states[message.id] == nil, !dismissed.contains(message.id),
        status == .supported, prompted.insert(key).inserted
      else { return }
      states[message.id] = .needsDownload(source: source, target: target)
    }

    private static func key(_ source: Locale.Language, _ target: Locale.Language) -> String {
      source.minimalIdentifier + ">" + target.minimalIdentifier
    }

    // MARK: Queue

    /// Waits for the session's turn: the reader's own request goes first, otherwise
    /// first come, first served. A cancelled waiter leaves the queue and gets false.
    private func acquire(priority: Priority) async -> Bool {
      if Task.isCancelled { return false }
      if !busy, waiting.isEmpty {
        busy = true
        return true
      }
      let token = UUID()
      return await withTaskCancellationHandler {
        await withCheckedContinuation { continuation in
          waiting.append(
            Waiter(
              token: token, priority: priority, since: .now, continuation: continuation))
        }
      } onCancel: {
        Task { @MainActor in self.cancelWaiter(token) }
      }
    }

    private func cancelWaiter(_ token: UUID) {
      guard let index = waiting.firstIndex(where: { $0.token == token }) else { return }
      waiting.remove(at: index).continuation.resume(returning: false)
    }

    private func release() {
      busy = false
      guard
        let next = waiting.indices.min(by: {
          (waiting[$0].priority, waiting[$0].since) < (waiting[$1].priority, waiting[$1].since)
        })
      else { return }
      busy = true
      waiting.remove(at: next).continuation.resume(returning: true)
    }

    private func run(
      _ id: MessageSnowflake, text: String, source: Locale.Language, target: Locale.Language,
      quietly: Bool = false, priority: Priority = .visible
    ) async {
      let key = Self.key(source, target)
      guard await acquire(priority: priority) else { return }
      defer { release() }
      guard !dismissed.contains(id) || !quietly else { return }
      var lastError: Error?
      // A second try on a fresh session, since a session can go stale.
      for _ in 0..<2 {
        if Task.isCancelled { return }
        let session =
          sessions[key] ?? TranslationSession(installedSource: source, target: target)
        sessions[key] = session
        do {
          let response = try await session.translate(text)
          states[id] = .translated(text: response.targetText, source: source)
          sourceTexts[id] = text
          return
        } catch {
          // A cancelled task isn't a broken session: no retry, keep the session.
          if error is CancellationError || Task.isCancelled { return }
          sessions[key] = nil
          lastError = error
        }
      }
      if !quietly, let lastError { states[id] = .failed(lastError.localizedDescription) }
    }

    /// After the system's download sheet, from `translationTask`. Visible messages
    /// only try again once the language is really installed; if the reader
    /// declined, the sheet stays away until they tap "Download".
    func finish(
      _ id: MessageSnowflake, text: String, source: Locale.Language, target: Locale.Language,
      session: TranslationSession
    ) async {
      do {
        let response = try await session.translate(text)
        states[id] = .translated(text: response.targetText, source: source)
        sourceTexts[id] = text
      } catch {
        if await Self.status(from: source, to: target) != .installed {
          states[id] = .downloadAvailable(source: source, target: target)
          return
        }
        states[id] = .failed(error.localizedDescription)
      }
      prompted.removeAll()
      downloads += 1
    }
  }

  /// Starts automatic translation for a message. It hangs on a view that always
  /// exists (the message body): `MessageTranslationView` is empty until a translation
  /// has a state, and a `.task` on an empty view never runs.
  private struct AutoTranslation: ViewModifier {
    let message: DiscordChannel.PartialMessage
    let enabled: Bool
    @AppStorage(IntelligencePreferences.Key.autoTranslateLanguages) private var autoLanguages = ""

    func body(content: Content) -> some View {
      content.task(
        id:
          "\(enabled)|\(autoLanguages)|\(MessageTranslator.shared.downloads)|\(MessageTranslator.text(of: message))"
      ) {
        MessageTranslator.shared.discardIfStale(message)
        guard enabled, !autoLanguages.isEmpty else { return }
        await MessageTranslator.shared.translateAutomatically(message)
      }
    }
  }

  extension View {
    func autoTranslation(of message: DiscordChannel.PartialMessage, enabled: Bool) -> some View {
      modifier(AutoTranslation(message: message, enabled: enabled))
    }
  }

  /// The note under a message's text: progress, the download offer, or the
  /// "Translated from …" footer with the switch between translation and original.
  /// The translated text itself replaces the message text in `MessageBody`.
  struct MessageTranslationView: View {
    let message: DiscordChannel.PartialMessage
    private var translator: MessageTranslator { .shared }

    var body: some View {
      if let state = translator.states[message.id], !translator.isStale(message) {
        box(for: state)
      }
    }
    @ViewBuilder
    private func box(for state: MessageTranslator.State) -> some View {
      VStack(alignment: .leading, spacing: 4) {
        switch state {
        case .working:
          HStack(spacing: 6) {
            ProgressView().controlSize(.small)
            Text("Translating…")
          }
          .font(.caption)
          .foregroundStyle(.secondary)
        case .needsDownload(let source, let target):
          HStack(spacing: 6) {
            ProgressView().controlSize(.small)
            Text("Getting \(MessageTranslator.name(of: source)) ready…")
          }
          .font(.caption)
          .foregroundStyle(.secondary)
          .translationTask(.init(source: source, target: target)) { session in
            await translator.finish(
              message.id, text: MessageTranslator.text(of: message), source: source,
              target: target, session: session)
          }
        case .downloadAvailable(let source, let target):
          HStack(spacing: 8) {
            Label(
              "Download \(MessageTranslator.name(of: source)) to translate",
              systemImage: "translate"
            )
            .labelStyle(.titleAndIcon)
            Button("Download") {
              translator.states[message.id] = .needsDownload(source: source, target: target)
            }
            .buttonStyle(.borderless)
            Button("Close") {
              translator.hide(message.id)
            }
            .buttonStyle(.borderless)
          }
          .font(.caption)
          .foregroundStyle(.secondary)
        case .translated(_, let source):
          let original = translator.showingOriginal.contains(message.id)
          HStack(spacing: 6) {
            Label(
              original
                ? LocalizedStringKey("Original · \(MessageTranslator.name(of: source))")
                : LocalizedStringKey("Translated from \(MessageTranslator.name(of: source))"),
              systemImage: "translate"
            )
            .labelStyle(.titleAndIcon)
            Text("·")
            Button(
              original
                ? LocalizedStringKey("Show Translation") : LocalizedStringKey("Show Original")
            ) {
              translator.toggleOriginal(message.id)
            }
            .buttonStyle(.borderless)
          }
          .font(.caption)
          .foregroundStyle(.secondary)
        case .failed(let reason):
          HStack(spacing: 8) {
            Label(LocalizedStringKey(reason), systemImage: "translate")
              .labelStyle(.titleAndIcon)
            Button("Close") {
              translator.hide(message.id)
            }
            .buttonStyle(.borderless)
          }
          .font(.caption)
          .foregroundStyle(.secondary)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
#endif
