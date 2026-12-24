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

// MARK: - Pure logic (segmenting, cache); no UI, no Translation framework

/// A message text cut into pieces worth translating, and the pieces kept as they are
/// (line breaks, list markers, code blocks, URLs), so the result can be put back together.
struct TranslationPlan: Equatable {
  enum Piece: Equatable {
    case literal(String)
    case segment(Int)
  }

  private(set) var pieces: [Piece] = []
  private(set) var segments: [String] = []

  /// Segments are at most about this long (characters) unless a single sentence is longer.
  static let segmentLength = 300

  init(_ text: String, segmentLength: Int = TranslationPlan.segmentLength) {
    var inCode = false
    let lines = text.components(separatedBy: "\n")
    for (index, line) in lines.enumerated() {
      if index > 0 { pieces.append(.literal("\n")) }
      let trimmed = line.trimmingCharacters(in: .whitespaces)
      if trimmed.hasPrefix("```") {
        inCode.toggle()
        pieces.append(.literal(line))
      } else if inCode {
        pieces.append(.literal(line))
      } else {
        appendLine(line, segmentLength: segmentLength)
      }
    }
  }

  private static let marker = try? NSRegularExpression(
    pattern: #"^\s*(?:[-*+•]|\d{1,3}[.)]|>+|#{1,6})\s+"#)

  private mutating func appendLine(_ line: String, segmentLength: Int) {
    var body = Substring(line)
    if let marker = Self.marker,
      let match = marker.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
      let range = Range(match.range, in: line)
    {
      pieces.append(.literal(String(line[range])))
      body = line[range.upperBound...]
    }
    let lead = body.prefix(while: \.isWhitespace)
    body = body.dropFirst(lead.count)
    let trail = body.reversed().prefix(while: \.isWhitespace).count
    let trailing = String(body.suffix(trail))
    body = body.dropLast(trail)
    if !lead.isEmpty { pieces.append(.literal(String(lead))) }
    if !body.isEmpty { appendBody(String(body), segmentLength: segmentLength) }
    if !trailing.isEmpty { pieces.append(.literal(trailing)) }
  }

  private mutating func appendBody(_ body: String, segmentLength: Int) {
    guard body.count > segmentLength else { return appendSegment(body) }
    let tokenizer = NLTokenizer(unit: .sentence)
    tokenizer.string = body
    var ranges: [Range<String.Index>] = []
    tokenizer.enumerateTokens(in: body.startIndex..<body.endIndex) { range, _ in
      ranges.append(range)
      return true
    }
    guard !ranges.isEmpty else { return appendSegment(body) }
    // Sentences are joined up to the segment length.
    var groups: [Range<String.Index>] = []
    var current = ranges[0]
    for range in ranges.dropFirst() {
      if body.distance(from: current.lowerBound, to: range.upperBound) <= segmentLength {
        current = current.lowerBound..<range.upperBound
      } else {
        groups.append(current)
        current = range
      }
    }
    groups.append(current)
    var cursor = body.startIndex
    for group in groups {
      if cursor < group.lowerBound {
        pieces.append(.literal(String(body[cursor..<group.lowerBound])))
      }
      appendSegment(String(body[group]))
      cursor = group.upperBound
    }
    if cursor < body.endIndex { pieces.append(.literal(String(body[cursor...]))) }
  }

  /// Text without a letter (a link alone, emoji, numbers) is not worth a request.
  private mutating func appendSegment(_ text: String) {
    guard text.contains(where: \.isLetter), !Self.isLinkOnly(text) else {
      return pieces.append(.literal(text))
    }
    segments.append(text)
    pieces.append(.segment(segments.count - 1))
  }

  private static func isLinkOnly(_ text: String) -> Bool {
    !text.contains(where: \.isWhitespace)
      && (text.hasPrefix("http://") || text.hasPrefix("https://"))
  }

  /// The text with each translated segment in place; a missing one keeps its original.
  func assemble(_ translated: [String?]) -> String {
    var result = ""
    for piece in pieces {
      switch piece {
      case .literal(let text): result += text
      case .segment(let index):
        result += (index < translated.count ? translated[index] : nil) ?? segments[index]
      }
    }
    return result
  }

  /// Like `assemble`, but only the segments before the first missing one are translated,
  /// so the text reads from the top down while the rest is still on its way.
  func assembleLeadingPart(_ translated: [String?]) -> String? {
    guard translated.first.flatMap({ $0 }) != nil else { return nil }
    var leading = translated
    if let gap = translated.firstIndex(where: { $0 == nil }) {
      for index in gap..<leading.count { leading[index] = nil }
    }
    return assemble(leading)
  }
}

/// Finished translations by message, text and language, least recently used out first.
struct TranslationCacheStore: Codable, Equatable, Sendable {
  struct Entry: Codable, Equatable, Sendable {
    var text: String
    var source: String
    var tick: Int
  }

  var entries: [String: Entry] = [:]
  var tick = 0
  var limit = 2000

  /// A hash that stays the same between launches (`hashValue` doesn't).
  static func fingerprint(_ text: String) -> String {
    var hash: UInt64 = 0xcbf2_9ce4_8422_2325
    for byte in text.utf8 {
      hash ^= UInt64(byte)
      hash = hash &* 0x100_0000_01b3
    }
    return String(hash, radix: 16)
  }

  static func key(id: String, text: String, target: String) -> String {
    "\(id)|\(fingerprint(text))|\(target)"
  }

  /// Reads without counting as a use, for code that runs while a view renders.
  func peek(_ key: String) -> Entry? { entries[key] }

  mutating func lookup(_ key: String) -> Entry? {
    guard var entry = entries[key] else { return nil }
    tick += 1
    entry.tick = tick
    entries[key] = entry
    return entry
  }

  mutating func store(_ key: String, text: String, source: String) {
    tick += 1
    entries[key] = Entry(text: text, source: source, tick: tick)
    trim()
  }

  mutating func trim() {
    guard entries.count > limit else { return }
    // down to 90 %, so the sort doesn't run on every insert
    let keep = limit * 9 / 10
    let drop = entries.sorted { $0.value.tick < $1.value.tick }.prefix(entries.count - keep)
    for (key, _) in drop { entries[key] = nil }
  }
}

/// The cache on disk (Library/Caches, which the system may clear), written a few seconds
/// after the last change.
/// Writes snapshots in order, off the main thread; a snapshot older than one already
/// written is dropped, so the newest state always wins.
actor TranslationDiskWriter {
  private let url: URL
  private var latest = 0

  init(url: URL) { self.url = url }

  func write(_ snapshot: TranslationCacheStore, version: Int) {
    guard version > latest else { return }
    latest = version
    guard let data = try? JSONEncoder().encode(snapshot) else { return }
    try? data.write(to: url, options: .atomic)
  }
}

@MainActor
final class TranslationDiskCache {
  private var store: TranslationCacheStore
  private(set) var loaded = false
  private let url: URL
  private let writer: TranslationDiskWriter
  private var saveTask: Task<Void, Never>?
  private var loadTask: Task<Void, Never>?
  private var version = 0

  init(url: URL, limit: Int = 2000) {
    self.url = url
    writer = TranslationDiskWriter(url: url)
    store = TranslationCacheStore(limit: limit)
    load()
  }

  static var defaultURL: URL {
    URL.cachesDirectory.appending(path: "Translations.json")
  }

  /// Reads the file in the background (started with the cache) and merges it in as the
  /// oldest entries. Lookups wait for it with `ready()`; nothing is written before it.
  private func load() {
    guard loadTask == nil else { return }
    loadTask = Task { [url] in
      let saved = await Task.detached(priority: .userInitiated) { () -> TranslationCacheStore? in
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(TranslationCacheStore.self, from: data)
      }.value
      if let saved {
        for (key, entry) in saved.entries where store.entries[key] == nil {
          var old = entry
          old.tick = entry.tick - saved.tick
          store.entries[key] = old
        }
        store.trim()
      }
      loaded = true
    }
  }

  /// Returns once the file is merged in.
  func ready() async {
    await loadTask?.value
  }

  func lookup(_ key: String) -> TranslationCacheStore.Entry? {
    store.lookup(key)
  }

  func peek(_ key: String) -> TranslationCacheStore.Entry? {
    store.peek(key)
  }

  func insert(_ key: String, text: String, source: String) {
    store.store(key, text: text, source: source)
    version += 1
    let stamp = version
    saveTask?.cancel()
    saveTask = Task { [writer] in
      try? await Task.sleep(for: .seconds(3))
      guard !Task.isCancelled else { return }
      // The file is only replaced once its old entries are merged in.
      await ready()
      await writer.write(store, version: stamp)
    }
  }

  var count: Int { store.entries.count }
}

// MARK: - End pure logic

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

    var states: [MessageSnowflake: State] = [:]
    /// Counts finished downloads, so visible messages try again.
    var downloads = 0
    /// Automatic translations the reader closed, so they don't come back.
    @ObservationIgnored private var dismissed: Set<MessageSnowflake> = []
    /// Messages whose translation the reader switched back to the original.
    private(set) var showingOriginal: Set<MessageSnowflake> = []
    /// The text each translation was made from, so an edited message drops it.
    @ObservationIgnored private var sourceTexts: [MessageSnowflake: String] = [:]
    @ObservationIgnored private var inFlight: Set<MessageSnowflake> = []
    /// Language pairs the reader was already asked to download, so the prompt shows once.
    @ObservationIgnored private var prompted: Set<String> = []
    /// What has been translated of a message so far, top down, while the rest runs.
    private(set) var partials: [MessageSnowflake: Partial] = [:]
    @ObservationIgnored private var running = 0
    @ObservationIgnored private var runningLong = 0
    @ObservationIgnored private var runningPrefetch = 0
    /// Session slots in use per language pair; each session takes one request at a time.
    @ObservationIgnored private var busySlots: [String: Set<Int>] = [:]
    @ObservationIgnored private var waiting: [Waiter] = []

    struct Partial: Equatable {
      let source: String
      let text: String
    }

    /// Who goes first: the reader's own request, then messages on screen, then those
    /// loaded for scrolling ahead.
    enum Priority: Int, Comparable {
      case manual, visible, prefetch
      static func < (a: Priority, b: Priority) -> Bool { a.rawValue < b.rawValue }
    }

    private struct Waiter {
      let token: UUID
      let id: MessageSnowflake
      let key: String
      var priority: Priority
      let cost: Int
      let since: ContinuousClock.Instant
      let continuation: CheckedContinuation<Lease?, Never>
    }

    private struct Lease {
      let key: String
      let slot: Int
      let priority: Priority
      let long: Bool
    }

    private static let maxConcurrent = 3
    /// Sessions per language pair: one request each, so several run side by side.
    private static let poolSize = 3
    /// From this many characters a message is long: one lane stays free for short ones.
    private static let longText = 400
    /// A message waiting this long no longer yields to shorter ones.
    private static let patience = Duration.seconds(8)
    /// Messages kept translated in memory; older ones come back from the disk cache.
    private static let memoryLimit = 1500
    @ObservationIgnored private var sessions: [String: [Int: TranslationSession]] = [:]
    @ObservationIgnored private let cache = TranslationDiskCache(
      url: TranslationDiskCache.defaultURL)
    @ObservationIgnored private var translatedOrder: [MessageSnowflake] = []
    @ObservationIgnored private var prefetchTasks: [MessageSnowflake: Task<Void, Never>] = [:]
    @ObservationIgnored private var prefetchSeen: Set<MessageSnowflake> = []
    /// Prefetch tasks whose message has since come on screen; scrolling never cancels them.
    @ObservationIgnored private var promoted: Set<MessageSnowflake> = []
    @ObservationIgnored private var prefetchChannel: ObjectIdentifier?
    @ObservationIgnored private var warmed: Set<String> = []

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
      if let hit = cached(message.id, text: text, target: target) {
        return finishTranslation(
          message.id, text: text, translated: hit.text, source: hit.source, store: false)
      }
      states[message.id] = .working
      Task {
        await cache.ready()
        if let hit = cached(message.id, text: text, target: target) {
          return finishTranslation(
            message.id, text: text, translated: hit.text, source: hit.source, store: false)
        }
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
      guard !showingOriginal.contains(id) else { return nil }
      if case .working = states[id], let partial = partials[id],
        partial.source == Self.text(of: message)
      {
        return partial.text
      }
      guard case .translated(let text, _) = states[id], !isStale(message) else {
        return states[id] == nil ? preview(for: message)?.text : nil
      }
      return text
    }

    /// A finished translation from the cache for a message that has no state yet, so a
    /// reopened channel shows it at once instead of after the cell's task has run.
    /// Reads only; the task takes over the state right after.
    func preview(for message: DiscordChannel.PartialMessage) -> (
      text: String, source: Locale.Language
    )? {
      let id = message.id
      guard states[id] == nil, !dismissed.contains(id), cache.loaded else { return nil }
      let codes =
        UserDefaults.standard.string(
          forKey: IntelligencePreferences.Key.autoTranslateLanguages) ?? ""
      guard !codes.isEmpty else { return nil }
      let text = Self.text(of: message)
      guard text.count >= 4,
        let hit = cached(id, text: text, target: Self.target, touch: false),
        codes.split(separator: ",").contains(where: {
          Self.sameLanguage(Self.base(Locale.Language(identifier: String($0))), hit.source)
        })
      else { return nil }
      return hit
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
    func translateAutomatically(
      _ message: DiscordChannel.PartialMessage, priority: Priority = .visible
    ) async {
      let codes =
        UserDefaults.standard.string(
          forKey: IntelligencePreferences.Key.autoTranslateLanguages) ?? ""
      discardIfStale(message)
      let id = message.id.rawValue
      guard !codes.isEmpty else { return }
      if inFlight.contains(message.id) {
        // On screen now: the running prefetch goes up front, and this waits for it, so a
        // cancelled one can't leave the message untranslated.
        guard priority == .visible else { return }
        promote(message.id)
        while inFlight.contains(message.id) {
          try? await Task.sleep(for: .milliseconds(100))
          if Task.isCancelled { return }
        }
        discardIfStale(message)
      }
      guard !dismissed.contains(message.id), states[message.id] == nil,
        !inFlight.contains(message.id)
      else { return }
      let text = Self.text(of: message)
      guard text.count >= 4 else { return }
      let target = Self.target
      let wanted = codes.split(separator: ",").map {
        Self.base(Locale.Language(identifier: String($0)))
      }
      // Seen before: no recogniser, no queue, no framework.
      await cache.ready()
      if let hit = cached(message.id, text: text, target: target),
        wanted.contains(where: { Self.sameLanguage($0, hit.source) })
      {
        return finishTranslation(
          message.id, text: text, translated: hit.text, source: hit.source, store: false)
      }
      guard let source = Self.detect(text) else { return }
      guard wanted.contains(where: { Self.sameLanguage($0, source) }),
        !Self.sameLanguage(source, target)
      else { return }
      inFlight.insert(message.id)
      defer {
        inFlight.remove(message.id)
        promoted.remove(message.id)
      }
      let key = Self.key(source, target)
      let status = await Self.status(from: source, to: target)
      switch status {
      case .installed:
        await run(
          message.id, text: text, source: source, target: target, quietly: true,
          priority: priority)
      default:
        // Prefetch touches nothing the reader would see or be asked about.
        guard priority != .prefetch else { return }
        // The status can lag behind what is usable; the manual path's own session
        // decides. Only when that fails does the reader get the download prompt.
        await run(
          message.id, text: text, source: source, target: target, quietly: true,
          priority: priority)
        guard states[message.id] == nil, !dismissed.contains(message.id) else { return }
        guard status == .supported else { return }
        guard prompted.insert(key).inserted else { return }
        states[message.id] = .needsDownload(source: source, target: target)
      }
    }

    private static func key(_ source: Locale.Language, _ target: Locale.Language) -> String {
      source.minimalIdentifier + ">" + target.minimalIdentifier
    }

    // MARK: Queue

    private func freeSlot(_ key: String) -> Int? {
      (0..<Self.poolSize).first { !(busySlots[key]?.contains($0) ?? false) }
    }

    private func slot(for key: String, priority: Priority, long: Bool) -> Int? {
      guard running < Self.maxConcurrent else { return nil }
      if long, runningLong >= Self.maxConcurrent - 1 { return nil }
      if priority == .prefetch, runningPrefetch >= Self.maxConcurrent - 1 { return nil }
      return freeSlot(key)
    }

    private func begin(key: String, slot: Int, priority: Priority, long: Bool) -> Lease {
      running += 1
      busySlots[key, default: []].insert(slot)
      if long { runningLong += 1 }
      if priority == .prefetch { runningPrefetch += 1 }
      return Lease(key: key, slot: slot, priority: priority, long: long)
    }

    /// Up to `maxConcurrent` translations at once, each on its own session of the
    /// pair. The reader's own requests go first, then messages on screen, then
    /// prefetch; among equals the shorter goes first, and a long one never takes
    /// the last lane. A cancelled waiter leaves the queue (nil).
    private func acquire(id: MessageSnowflake, key: String, priority: Priority, cost: Int) async
      -> Lease?
    {
      if Task.isCancelled { return nil }
      let long = cost >= Self.longText
      if waiting.isEmpty, let slot = slot(for: key, priority: priority, long: long) {
        return begin(key: key, slot: slot, priority: priority, long: long)
      }
      let token = UUID()
      return await withTaskCancellationHandler {
        await withCheckedContinuation { continuation in
          waiting.append(
            Waiter(
              token: token, id: id, key: key, priority: priority, cost: cost,
              since: .now, continuation: continuation))
          pump()
        }
      } onCancel: {
        Task { @MainActor in self.cancelWaiter(token) }
      }
    }

    private func cancelWaiter(_ token: UUID) {
      guard let index = waiting.firstIndex(where: { $0.token == token }) else { return }
      waiting.remove(at: index).continuation.resume(returning: nil)
    }

    private func release(_ lease: Lease) {
      running -= 1
      busySlots[lease.key]?.remove(lease.slot)
      if lease.long { runningLong -= 1 }
      if lease.priority == .prefetch { runningPrefetch -= 1 }
      pump()
    }

    /// Starts waiters while there is room, best first.
    private func pump() {
      let now = ContinuousClock.now
      while !waiting.isEmpty {
        let order = waiting.indices.sorted { a, b in
          let x = waiting[a]
          let y = waiting[b]
          if x.priority != y.priority { return x.priority < y.priority }
          let cx = now - x.since > Self.patience ? 0 : x.cost
          let cy = now - y.since > Self.patience ? 0 : y.cost
          return cx != cy ? cx < cy : x.since < y.since
        }
        var started = false
        for index in order {
          let waiter = waiting[index]
          let long = waiter.cost >= Self.longText
          guard let slot = slot(for: waiter.key, priority: waiter.priority, long: long) else {
            continue
          }
          waiting.remove(at: index)
          let lease = begin(
            key: waiter.key, slot: slot, priority: waiter.priority, long: long)
          waiter.continuation.resume(returning: lease)
          started = true
          break
        }
        if !started { return }
      }
    }

    /// A message that scrolled into view while it waited as prefetch moves up.
    private func promote(_ id: MessageSnowflake) {
      promoted.insert(id)
      guard let index = waiting.firstIndex(where: { $0.id == id }),
        waiting[index].priority > .visible
      else { return }
      waiting[index].priority = .visible
      pump()
    }

    // MARK: Sessions

    private func session(
      _ lease: Lease, source: Locale.Language, target: Locale.Language
    ) -> TranslationSession {
      if let session = sessions[lease.key]?[lease.slot] { return session }
      let session = TranslationSession(installedSource: source, target: target)
      sessions[lease.key, default: [:]][lease.slot] = session
      return session
    }

    /// Loads the model of each picked language before the first message needs it.
    func warmUp() {
      let codes =
        UserDefaults.standard.string(
          forKey: IntelligencePreferences.Key.autoTranslateLanguages) ?? ""
      let target = Self.target
      for code in codes.split(separator: ",") {
        let source = Self.base(Locale.Language(identifier: String(code)))
        guard !Self.sameLanguage(source, target) else { continue }
        let key = Self.key(source, target)
        guard warmed.insert(key).inserted else { continue }
        Task {
          guard await Self.status(from: source, to: target) == .installed else {
            warmed.remove(key)
            return
          }
          // Only a free slot, held while it prepares, so no running request shares it.
          guard let slot = freeSlot(key) else {
            warmed.remove(key)
            return
          }
          busySlots[key, default: []].insert(slot)
          defer {
            busySlots[key]?.remove(slot)
            pump()
          }
          let session =
            sessions[key]?[slot] ?? TranslationSession(installedSource: source, target: target)
          sessions[key, default: [:]][slot] = session
          do {
            try await session.prepareTranslation()
          } catch {
            warmed.remove(key)
          }
        }
      }
    }

    // MARK: Prefetch

    /// Translates messages that are loaded but not on screen yet, at low priority, so
    /// they are done when the reader gets there. Another channel drops the old ones.
    func prefetch(_ messages: [DiscordChannel.PartialMessage], channel: ObjectIdentifier) {
      if channel != prefetchChannel {
        cancelPrefetch()
        prefetchChannel = channel
        warmUp()
      }
      let codes =
        UserDefaults.standard.string(
          forKey: IntelligencePreferences.Key.autoTranslateLanguages) ?? ""
      guard !codes.isEmpty else { return }
      let wanted = Set(messages.map(\.id))
      // Waiting ones that are no longer near go; running ones finish.
      for (id, task) in prefetchTasks
      where !wanted.contains(id) && !promoted.contains(id) && states[id] != .working {
        task.cancel()
        prefetchTasks[id] = nil
        prefetchSeen.remove(id)
      }
      for message in messages where !prefetchSeen.contains(message.id) {
        let id = message.id
        guard states[id] == nil, !inFlight.contains(id), !dismissed.contains(id) else { continue }
        prefetchSeen.insert(id)
        prefetchTasks[id] = Task {
          await translateAutomatically(message, priority: .prefetch)
          prefetchTasks[id] = nil
        }
      }
    }

    func cancelPrefetch() {
      for task in prefetchTasks.values { task.cancel() }
      prefetchTasks = [:]
      prefetchSeen = []
      promoted = []
      prefetchChannel = nil
    }

    // MARK: Results

    /// `touch: false` for the render path: marking an entry as used is left to the task.
    private func cached(
      _ id: MessageSnowflake, text: String, target: Locale.Language, touch: Bool = true
    ) -> (text: String, source: Locale.Language)? {
      let key = TranslationCacheStore.key(
        id: String(describing: id.rawValue), text: text, target: target.minimalIdentifier)
      guard let entry = touch ? cache.lookup(key) : cache.peek(key) else { return nil }
      return (entry.text, Locale.Language(identifier: entry.source))
    }

    private func finishTranslation(
      _ id: MessageSnowflake, text: String, translated: String, source: Locale.Language,
      store: Bool
    ) {
      states[id] = .translated(text: translated, source: source)
      sourceTexts[id] = text
      partials[id] = nil
      if store {
        let key = TranslationCacheStore.key(
          id: String(describing: id.rawValue), text: text, target: Self.target.minimalIdentifier)
        cache.insert(key, text: translated, source: source.minimalIdentifier)
      }
      translatedOrder.removeAll { $0 == id }
      translatedOrder.append(id)
      while translatedOrder.count > Self.memoryLimit {
        let old = translatedOrder.removeFirst()
        guard case .translated = states[old] else { continue }
        states[old] = nil
        sourceTexts[old] = nil
        showingOriginal.remove(old)
      }
    }

    /// Translates the segments of `text` as one batch; the result shows in `partials`
    /// as it comes in.
    private func translated(
      _ text: String, with session: TranslationSession, id: MessageSnowflake
    ) async throws -> (text: String, segments: Int, complete: Bool) {
      let plan = TranslationPlan(text)
      guard !plan.segments.isEmpty else { return (text, 0, true) }
      var results = [String?](repeating: nil, count: plan.segments.count)
      // A second pass asks only for what the first one left out.
      for _ in 0..<2 {
        let requests = plan.segments.enumerated().filter { results[$0.offset] == nil }.map {
          TranslationSession.Request(sourceText: $1, clientIdentifier: String($0))
        }
        guard !requests.isEmpty else { break }
        try await translate(
          requests, plan: plan, results: &results, with: session, id: id, text: text)
      }
      guard results.contains(where: { $0 != nil }) else { throw EmptyTranslation() }
      return (plan.assemble(results), plan.segments.count, !results.contains { $0 == nil })
    }

    private struct EmptyTranslation: LocalizedError {
      var errorDescription: String? { String(localized: "The translation came back empty.") }
    }

    private func translate(
      _ requests: [TranslationSession.Request], plan: TranslationPlan,
      results: inout [String?], with session: TranslationSession, id: MessageSnowflake,
      text: String
    ) async throws {
      for try await response in session.translate(batch: requests) {
        guard let identifier = response.clientIdentifier, let index = Int(identifier),
          results.indices.contains(index)
        else { continue }
        results[index] = response.targetText
        if results.count > 1, let leading = plan.assembleLeadingPart(results),
          states[id] == .working
        {
          partials[id] = Partial(source: text, text: leading)
        }
      }
    }

    private func run(
      _ id: MessageSnowflake, text: String, source: Locale.Language, target: Locale.Language,
      quietly: Bool = false, priority: Priority = .visible
    ) async {
      let key = Self.key(source, target)
      guard
        let lease = await acquire(id: id, key: key, priority: priority, cost: text.count)
      else { return }
      defer { release(lease) }
      guard !dismissed.contains(id) || !quietly else { return }
      // Visible only once the translation really runs, not while it waits in the queue.
      if states[id] == nil { states[id] = .working }
      defer {
        if states[id] == .working { states[id] = nil }
        partials[id] = nil
      }
      var lastError: Error?
      for _ in 0..<2 {
        if Task.isCancelled { return }
        let session = session(lease, source: source, target: target)
        do {
          let result = try await translated(text, with: session, id: id)
          finishTranslation(
            id, text: text, translated: result.text, source: source, store: result.complete)
          return
        } catch {
          // A scrolled-away message isn't a broken session: no retry, keep the session.
          if error is CancellationError || Task.isCancelled {
            return
          }
          sessions[key]?[lease.slot] = nil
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
        let result = try await translated(text, with: session, id: id)
        finishTranslation(
          id, text: text, translated: result.text, source: source, store: result.complete)
      } catch {
        partials[id] = nil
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
  /// exists (the message body), because `MessageTranslationView` is empty until
  /// a translation has a state, and a `.task` on an empty view never runs.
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
      if let state = translator.states[message.id] {
        if !translator.isStale(message) { box(for: state) }
      } else if let hit = translator.preview(for: message) {
        box(for: .translated(text: hit.text, source: hit.source))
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
