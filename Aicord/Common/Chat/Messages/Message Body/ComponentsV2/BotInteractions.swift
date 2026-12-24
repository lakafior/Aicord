//
//  BotInteractions.swift
//  Aicord
//

import AicordKit
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Clicks on bots' buttons and picks in their menus, sent as interactions the
/// way Discord's own apps send them, plus the modals bots answer with. Every
/// interaction starts from the user's tap; nothing here runs on its own.
@MainActor
@Observable
final class BotInteractions {
  static let shared = BotInteractions()

  /// "message/custom_id" of components waiting for the bot.
  private(set) var sending: Set<String> = []
  /// Messages whose last interaction failed, with Discord's text for it.
  private(set) var failures: [MessageSnowflake: String] = [:]
  /// What the user picked in a select, by "message/custom_id", until the message changes.
  private(set) var picks: [String: (labels: [String], components: Int)] = [:]
  /// The modal a bot opened, shown as a sheet over the chat.
  var modal: PresentedModal?

  struct PresentedModal: Identifiable {
    var modal: Gateway.InteractionModalCreate
    var origin: InteractionWatcher.Origin
    var id: AnySnowflake { modal.id }
  }

  static func key(_ message: MessageSnowflake, _ customID: String) -> String {
    message.rawValue + "/" + customID
  }

  func isSending(_ message: MessageSnowflake, _ customID: String) -> Bool {
    sending.contains(Self.key(message, customID))
  }

  func pickedLabels(
    _ message: DiscordChannel.PartialMessage, _ customID: String
  ) -> [String]? {
    guard let pick = picks[Self.key(message.id, customID)],
      pick.components == message.components.hashValue
    else { return nil }
    return pick.labels
  }

  func dismissFailure(_ message: MessageSnowflake) {
    failures.removeValue(forKey: message)
  }

  func present(_ modal: Gateway.InteractionModalCreate, origin: InteractionWatcher.Origin?) {
    guard
      let origin = origin
        ?? modal.application.flatMap({ app in
          modal.channel_id.map { .init(applicationID: app.id, guildID: nil, channelID: $0) }
        })
    else { return }
    self.modal = PresentedModal(modal: modal, origin: origin)
  }

  /// A button click (no values) or a select pick, on a bot's message.
  func send(
    componentType: Int,
    customID: String,
    values: [String]? = nil,
    labels: [String] = [],
    message: DiscordChannel.PartialMessage,
    channel: ChannelStore,
    gw: GatewayStore
  ) {
    guard let gateway = gw.gateway,
      let applicationID = message.application_id
        ?? message.author.map({ ApplicationSnowflake($0.id) })
    else { return }
    let key = Self.key(message.id, customID)
    guard !sending.contains(key) else { return }
    sending.insert(key)
    failures.removeValue(forKey: message.id)
    if values != nil {
      picks[key] = (labels, message.components.hashValue)
    }
    Task {
      defer { sending.remove(key) }
      do {
        guard let sessionID = await gateway.getSessionID() else {
          throw URLError(.notConnectedToInternet)
        }
        let nonce = try MessageSnowflake.makeFake(date: .now).rawValue
        let payload = Payloads.ComponentInteraction(
          application_id: applicationID,
          guild_id: channel.guildStore?.guildId,
          channel_id: message.channel_id,
          message_id: message.id,
          message_flags: Int(message.flags?.rawValue ?? 0),
          session_id: sessionID,
          data: .init(component_type: componentType, custom_id: customID, values: values),
          nonce: nonce
        )
        InteractionWatcher.shared.sent(
          nonce: nonce,
          origin: .init(
            applicationID: applicationID, guildID: payload.guild_id, channelID: payload.channel_id),
          gateway: gateway)
        try await gw.client.createInteraction(payload: payload).guardSuccess()
        let outcome = await InteractionWatcher.shared.outcome(of: nonce, gateway: gateway)
        if outcome == .failure {
          failures[message.id] = String(localized: "This interaction failed")
          picks.removeValue(forKey: key)
        }
      } catch {
        print("[Interactions] Component failed:", error)
        failures[message.id] = error.localizedDescription
        picks.removeValue(forKey: key)
      }
    }
  }

  /// Sends a modal's answers; throws so the sheet can stay open with the error.
  func submit(
    _ presented: PresentedModal,
    answers: [String: Payloads.ModalSubmitInteraction.Answer],
    files: [String: [PickedFile]] = [:],
    gw: GatewayStore
  ) async throws {
    guard let gateway = gw.gateway, let sessionID = await gateway.getSessionID() else {
      throw URLError(.notConnectedToInternet)
    }
    // files of file uploads go to Discord's storage first; the submit refers to them
    var answers = answers
    for (customID, picked) in files where !picked.isEmpty {
      var uploads: [Payloads.ModalSubmitInteraction.Upload] = []
      for file in picked {
        let uploaded = try await InteractionUpload.upload(
          fileAt: file.url, size: file.size, filename: file.filename,
          channel: presented.origin.channelID, client: gw.client)
        uploads.append(.init(filename: file.filename, uploaded_filename: uploaded))
      }
      answers[customID] = .files(uploads)
    }
    // cancelled while uploading: nothing goes out
    try Task.checkCancellation()
    let nonce = try MessageSnowflake.makeFake(date: .now).rawValue
    let payload = Payloads.ModalSubmitInteraction(
      modal: presented.modal,
      answers: answers,
      application_id: presented.origin.applicationID,
      guild_id: presented.origin.guildID,
      channel_id: presented.origin.channelID,
      session_id: sessionID,
      nonce: nonce
    )
    InteractionWatcher.shared.sent(nonce: nonce, origin: presented.origin, gateway: gateway)
    try await gw.client.createInteraction(payload: payload).guardSuccess()
    if await InteractionWatcher.shared.outcome(of: nonce, gateway: gateway) == .failure {
      throw ModalError.didNotRespond
    }
  }

  /// Runs a user or message context menu command on a target.
  func runContextCommand(
    _ entry: SlashCommandEntry, target: AnySnowflake, channel: ChannelStore, gw: GatewayStore,
    onError: @escaping @MainActor (any Error) -> Void
  ) {
    guard let gateway = gw.gateway else { return }
    Task {
      do {
        guard let sessionID = await gateway.getSessionID() else {
          throw URLError(.notConnectedToInternet)
        }
        let payload = Payloads.CreateInteraction(
          type: 2,
          application_id: entry.command.application_id,
          guild_id: channel.guildStore?.guildId,
          channel_id: channel.channelId,
          session_id: sessionID,
          data: .init(command: entry.command, options: [], target_id: target),
          nonce: try MessageSnowflake.makeFake(date: .now).rawValue,
          analytics_location: nil
        )
        InteractionWatcher.shared.sent(
          nonce: payload.nonce,
          origin: .init(
            applicationID: payload.application_id, guildID: payload.guild_id,
            channelID: payload.channel_id),
          gateway: gateway)
        try await gw.client.createInteraction(payload: payload).guardSuccess()
        if await InteractionWatcher.shared.outcome(of: payload.nonce, gateway: gateway) == .failure
        {
          onError(ModalError.didNotRespond)
        }
      } catch {
        onError(error)
      }
    }
  }

  enum ModalError: LocalizedError {
    case didNotRespond
    var errorDescription: String? { String(localized: "The application did not respond.") }
  }
}

// MARK: - Choices for selects

/// The entries a select offers, by its kind: the bot's options, or the
/// server's people, roles and channels Aicord has loaded.
struct SelectChoice: Identifiable, Hashable {
  var value: String
  var label: String
  var description: String?
  var emoji: Emoji?
  var isDefault: Bool
  var id: String { value }

  @MainActor
  static func choices(
    for select: Interaction.MessageComponent.Select, channel: ChannelStore, gw: GatewayStore
  ) -> [SelectChoice] {
    let defaults = Set((select.default_values ?? []).map(\.id.rawValue))
    switch select.type {
    case 3:
      return select.options.map {
        SelectChoice(
          value: $0.value, label: $0.label, description: $0.description, emoji: $0.emoji,
          isDefault: $0.default == true)
      }
    case 5:
      return users(channel: channel, gw: gw, defaults: defaults)
    case 6:
      return roles(channel: channel, defaults: defaults)
    case 7:
      return users(channel: channel, gw: gw, defaults: defaults)
        + roles(channel: channel, defaults: defaults)
    case 8:
      guard let guild = channel.guildStore else { return [] }
      let allowed = select.channel_types.map(Set.init)
      return guild.channels.values
        .filter { $0.type != .guildCategory }
        .filter { channel in
          guard let allowed, let raw = channel.type?.rawValue else { return true }
          return allowed.contains(Int(raw))
        }
        .sorted { ($0.position ?? 0) < ($1.position ?? 0) }
        .map {
          SelectChoice(
            value: $0.id.rawValue, label: "#" + ($0.name ?? ""),
            isDefault: defaults.contains($0.id.rawValue))
        }
    default:
      return []
    }
  }

  @MainActor
  private static func users(channel: ChannelStore, gw: GatewayStore, defaults: Set<String>)
    -> [SelectChoice]
  {
    var people: [(String, UserSnowflake)] = []
    if let guild = channel.guildStore {
      people = guild.loadedMembers.compactMap { member in
        guard let user = member.user else { return nil }
        return (member.nick ?? user.global_name ?? user.username, user.id)
      }
    } else {
      people = (channel.channel?.recipients ?? []).map { ($0.global_name ?? $0.username, $0.id) }
    }
    if let me = gw.user.currentUser, !people.contains(where: { $0.1 == me.id }) {
      people.append((me.global_name ?? me.username, me.id))
    }
    return
      people
      .sorted { $0.0.localizedCaseInsensitiveCompare($1.0) == .orderedAscending }
      .map {
        SelectChoice(value: $0.1.rawValue, label: $0.0, isDefault: defaults.contains($0.1.rawValue))
      }
  }

  @MainActor
  private static func roles(channel: ChannelStore, defaults: Set<String>) -> [SelectChoice] {
    (channel.guildStore?.allRoles ?? []).map {
      SelectChoice(
        value: $0.id.rawValue, label: $0.name.hasPrefix("@") ? $0.name : "@" + $0.name,
        isDefault: defaults.contains($0.id.rawValue))
    }
  }
}

/// A select's list: one tap picks when it takes a single value, otherwise
/// checkmarks and Done once the minimum is reached.
struct SelectPickerSheet: View {
  var select: Interaction.MessageComponent.Select
  var choices: [SelectChoice]
  var initial: Set<String>
  /// Reads the choices again, for lists that fill while the sheet is open.
  var reload: (() -> [SelectChoice])?
  /// Looks for more entries matching the search text, for lists that are only partly loaded.
  var search: ((String) async -> Void)?
  var onPick: ([SelectChoice]) -> Void
  @Environment(\.dismiss) var dismiss
  @State private var picked: Set<String> = []
  @State private var query = ""

  private var current: [SelectChoice] { reload?() ?? choices }
  private var minValues: Int { select.min_values ?? ((select.required ?? true) ? 1 : 0) }
  private var maxValues: Int { min(select.max_values ?? 1, max(current.count, 1)) }

  private var shown: [SelectChoice] {
    query.isEmpty
      ? current : current.filter { $0.label.localizedCaseInsensitiveContains(query) }
  }

  var body: some View {
    NavigationStack {
      List(shown) { choice in
        Button {
          toggle(choice)
        } label: {
          HStack(spacing: 10) {
            if let emoji = choice.emoji {
              MessageCell.ComponentEmoji(emoji: emoji)
            }
            VStack(alignment: .leading, spacing: 2) {
              Text(choice.label)
              if let description = choice.description {
                Text(description).font(.caption).foregroundStyle(.secondary)
              }
            }
            Spacer()
            if picked.contains(choice.value) {
              Image(systemName: "checkmark").foregroundStyle(.tint)
            }
          }
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
      }
      .overlay {
        if current.isEmpty {
          ContentUnavailableView("Nothing to pick", systemImage: "list.bullet")
        }
      }
      .searchable(text: $query)
      .task(id: query) {
        guard let search, !query.isEmpty else { return }
        try? await Task.sleep(for: .milliseconds(300))
        guard !Task.isCancelled else { return }
        await search(query)
      }
      .navigationTitle(select.placeholder ?? String(localized: "Make a selection"))
      #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
      #endif
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }
        }
        if maxValues > 1 {
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { finish() }
              .disabled(picked.count < minValues)
          }
        } else if minValues == 0, !initial.isEmpty {
          ToolbarItem(placement: .confirmationAction) {
            Button("Clear") {
              picked = []
              finish()
            }
          }
        }
      }
    }
    #if os(macOS)
      .frame(minWidth: 360, minHeight: 420)
    #endif
    .onAppear { picked = initial }
  }

  private func toggle(_ choice: SelectChoice) {
    if maxValues == 1 {
      picked = [choice.value]
      finish()
    } else if picked.contains(choice.value) {
      picked.remove(choice.value)
    } else if picked.count < maxValues {
      picked.insert(choice.value)
    }
  }

  private func finish() {
    onPick(current.filter { picked.contains($0.value) })
    dismiss()
  }
}

// MARK: - Modal

/// A file picked for a file upload, held until the form is submitted. The
/// bytes stay in a temporary copy on disk and are streamed from there.
struct PickedFile: Identifiable, Sendable {
  var id = UUID()
  var filename: String
  var url: URL
  var size: Int

  private static var directory: URL {
    FileManager.default.temporaryDirectory.appending(
      path: "ModalUploads", directoryHint: .isDirectory)
  }

  /// Size of the file at `url`, without reading it.
  static func size(of url: URL) -> Int {
    (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
  }

  /// Copies the file into the app's temporary folder, off the main thread.
  static func copy(of source: URL) async throws -> PickedFile {
    try await Task.detached(priority: .userInitiated) {
      let scoped = source.startAccessingSecurityScopedResource()
      defer { if scoped { source.stopAccessingSecurityScopedResource() } }
      return try copyNow(of: source)
    }.value
  }

  static func copyNow(of source: URL) throws -> PickedFile {
    let folder = directory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let target = folder.appending(path: source.lastPathComponent)
    try FileManager.default.copyItem(at: source, to: target)
    return PickedFile(filename: source.lastPathComponent, url: target, size: size(of: target))
  }

  /// Empties the upload folder once per launch, dropping copies a crash left behind.
  static let clearStale: Void = {
    try? FileManager.default.removeItem(at: directory)
  }()

  /// Removes the temporary copy.
  func discard() {
    try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
  }
}

/// A photo or video from the library, copied to a temporary file when imported.
private struct PickedLibraryItem: Transferable {
  var file: PickedFile

  static var transferRepresentation: some TransferRepresentation {
    FileRepresentation(importedContentType: .item) { received in
      PickedLibraryItem(file: try PickedFile.copyNow(of: received.file))
    }
  }
}

extension InteractionUpload {
  /// Like `upload(_:filename:channel:client:)`, but streams the bytes from a file.
  static func upload(
    fileAt fileURL: URL, size: Int, filename: String, channel: ChannelSnowflake,
    client: any DiscordClient
  ) async throws -> String {
    let slots = try await client.createAttachments(
      channelID: channel,
      payload: .init(files: [.init(filename: filename, file_size: size)])
    ).decode()
    guard let slot = slots.attachments.first, let url = URL(string: slot.upload_url) else {
      throw URLError(.badServerResponse)
    }
    var request = URLRequest(url: url)
    request.httpMethod = "PUT"
    request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
    let (_, response) = try await URLSession.shared.upload(for: request, fromFile: fileURL)
    guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status)
    else {
      throw URLError(.cannotWriteToFile)
    }
    return slot.upload_filename
  }
}

/// A bot's modal as a native form: text fields, selects, checkboxes, radio
/// groups, color pickers, file uploads and lines of text, sent back only when
/// the user taps Submit.
struct InteractionModalSheet: View {
  typealias Answer = Payloads.ModalSubmitInteraction.Answer

  var presented: BotInteractions.PresentedModal
  @Environment(\.gateway) var gw
  @Environment(\.channelStore) var channelStore
  @Environment(\.dismiss) var dismiss
  @State private var answers: [String: Answer] = [:]
  @State private var files: [String: [PickedFile]] = [:]
  /// Names of picked users, roles and channels, by value, for ones the stores don't hold.
  @State private var names: [String: String] = [:]
  @State private var isSending = false
  @State private var showProblems = false
  @State private var error: String?
  @State private var sendTask: Task<Void, Never>?

  private var modal: Gateway.InteractionModalCreate { presented.modal }

  /// What the validation sees; picked files count as values, as they're uploaded on submit.
  private func answer(for field: Gateway.ModalField) -> Answer? {
    guard let id = field.customID else { return nil }
    if case .fileUpload = field.input {
      return .values((files[id] ?? []).map { $0.id.uuidString })
    }
    return answers[id]
  }

  private func problem(_ field: Gateway.ModalField) -> Gateway.ModalField.Problem? {
    field.problem(for: answer(for: field))
  }

  private func message(for problem: Gateway.ModalField.Problem) -> String {
    switch problem {
    case .required: String(localized: "This field is required.")
    case .tooFew(let count): String(localized: "Choose at least \(count).")
    case .tooMany(let count): String(localized: "Choose at most \(count).")
    case .tooShort(let count): String(localized: "Enter at least \(count) characters.")
    }
  }

  var body: some View {
    NavigationStack {
      Form {
        if let app = modal.application, let name = app.name {
          Section {
            Text(name).font(.caption).foregroundStyle(.secondary)
          }
        }
        ForEach(modal.components) { field in
          Section {
            row(field)
          } header: {
            if let title = title(field) {
              Text(title)
            }
          } footer: {
            footer(field)
          }
        }
        if let error {
          Section {
            Label(error, systemImage: "exclamationmark.triangle.fill")
              .foregroundStyle(.red)
          }
        }
      }
      .formStyle(.grouped)
      .navigationTitle(modal.title)
      #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
      #endif
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") {
            sendTask?.cancel()
            dismiss()
          }
        }
        ToolbarItem(placement: .confirmationAction) {
          if isSending {
            ProgressView()
          } else {
            Button("Submit") { submit() }
          }
        }
      }
    }
    #if os(macOS)
      .frame(minWidth: 420, minHeight: 360)
    #endif
    .onAppear {
      _ = PickedFile.clearStale
      fillDefaults()
    }
    .onDisappear {
      // closing the form while it sends stops the upload and the submit
      sendTask?.cancel()
      for picked in files.values.joined() { picked.discard() }
    }
  }

  private func title(_ field: Gateway.ModalField) -> String? {
    // a lone checkbox carries its label itself
    if case .checkbox = field.input { return nil }
    if let label = field.label { return label }
    if case .text(let input) = field.input { return input.label }
    return nil
  }

  /// Nothing at all without a description or problem, so no empty line is left under the field.
  @ViewBuilder
  private func footer(_ field: Gateway.ModalField) -> some View {
    let problem = showProblems ? problem(field) : nil
    if field.description != nil || problem != nil {
      VStack(alignment: .leading, spacing: 2) {
        if let description = field.description {
          Text(description)
        }
        if let problem {
          Text(message(for: problem)).foregroundStyle(.red)
        }
      }
    }
  }

  /// What to call a field in an error: its title, else its placeholder, else its id.
  private func name(_ field: Gateway.ModalField) -> String {
    if let title = title(field), !title.isEmpty { return title }
    if case .text(let input) = field.input, let hint = input.placeholder, !hint.isEmpty {
      return hint
    }
    if case .select(let select) = field.input, let hint = select.placeholder, !hint.isEmpty {
      return hint
    }
    return field.customID ?? ""
  }

  private func values(_ id: String) -> Binding<[String]> {
    Binding(
      get: { if case .values(let values)? = answers[id] { values } else { [] } },
      set: { answers[id] = .values($0) })
  }

  @ViewBuilder
  private func row(_ field: Gateway.ModalField) -> some View {
    switch field.input {
    case .text(let input):
      let binding = Binding(
        get: { if case .text(let text)? = answers[input.custom_id] { text } else { "" } },
        set: { answers[input.custom_id] = .text(String($0.prefix(input.max_length ?? 4000))) })
      VStack(alignment: .trailing, spacing: 4) {
        if input.style == .paragraph {
          TextField(input.placeholder ?? "", text: binding, axis: .vertical)
            .lineLimit(4...10)
        } else {
          TextField(input.placeholder ?? "", text: binding)
        }
        if let max = input.max_length {
          Text(verbatim: "\(binding.wrappedValue.count)/\(max)")
            .font(.caption2)
            .foregroundStyle(.tertiary)
        }
      }
    case .select(let select):
      if select.type == 3 {
        ModalSelectField(select: select, selection: values(select.custom_id))
      } else if let channelStore {
        ModalDirectoryField(
          select: select, selection: values(select.custom_id), names: $names,
          channel: channelStore, gw: gw)
      } else {
        Text("Aicord can't fill in this kind of field yet.")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    case .radio(let group):
      ModalChoiceRows(
        options: group.options, limit: 1, allowsEmpty: !field.isRequired,
        selection: Binding(
          get: {
            if case .text(let text)? = answers[group.custom_id], !text.isEmpty {
              [text]
            } else {
              []
            }
          },
          set: { answers[group.custom_id] = .text($0.first ?? "") }))
    case .checkboxes(let group):
      ModalChoiceRows(
        options: group.options, limit: field.valueRange?.upperBound ?? group.options.count,
        allowsEmpty: true, selection: values(group.custom_id))
    case .checkbox(let checkbox):
      Toggle(
        field.label ?? "",
        isOn: Binding(
          get: { if case .flag(let on)? = answers[checkbox.custom_id] { on } else { false } },
          set: { answers[checkbox.custom_id] = .flag($0) }))
    case .fileUpload(let upload):
      ModalFileField(
        upload: upload, limit: field.valueRange?.upperBound ?? 1, maxBytes: maxUploadBytes,
        files: Binding(
          get: { files[upload.custom_id] ?? [] }, set: { files[upload.custom_id] = $0 }))
    case .colorPicker(let picker):
      ModalColorField(
        title: field.label ?? "", isRequired: field.isRequired,
        color: Binding(
          get: { if case .number(let value)? = answers[picker.custom_id] { value } else { nil } },
          set: { answers[picker.custom_id] = $0.map { .number($0) } }))
    case .display(let text):
      if let channelStore {
        MarkdownText(content: text, channelStore: channelStore)
      } else {
        Text(text)
      }
    case .unsupported:
      Text("Aicord can't fill in this kind of field yet.")
        .font(.caption)
        .foregroundStyle(.secondary)
    }
  }

  /// The largest file the account may attach here, as for a normal message.
  private var maxUploadBytes: Int? {
    channelStore.map { gw.user.premiumKind.fileUpload(size: 0, to: $0).limit }
  }

  private func fillDefaults() {
    for field in modal.components {
      guard let id = field.customID, answers[id] == nil, let value = field.defaultAnswer else {
        continue
      }
      answers[id] = value
    }
  }

  private func submit() {
    guard sendTask == nil else { return }
    if let (field, problem) = modal.components.lazy.compactMap({ f in
      self.problem(f).map { (f, $0) }
    }).first {
      showProblems = true
      let name = name(field)
      error =
        name.isEmpty
        ? message(for: problem) : String(localized: "\(name): \(message(for: problem))")
      return
    }
    showProblems = false
    var sent = answers
    // only answers of fields in the form go back; unticked boxes count too
    let known = Set(modal.components.compactMap(\.customID))
    sent = sent.filter { known.contains($0.key) }
    isSending = true
    error = nil
    sendTask = Task {
      defer {
        isSending = false
        sendTask = nil
      }
      do {
        try await BotInteractions.shared.submit(presented, answers: sent, files: files, gw: gw)
        dismiss()
      } catch is CancellationError {
        // cancelled by the user
      } catch let error as URLError where error.code == .cancelled {
        // cancelled by the user, mid-upload
      } catch {
        self.error = error.localizedDescription
      }
    }
  }
}

/// A string select inside a modal: a menu for one value, a checkmark list for several.
private struct ModalSelectField: View {
  var select: Interaction.MessageComponent.Select
  @Binding var selection: [String]

  var body: some View {
    let limit = min(select.max_values ?? 1, 25)
    if limit > 1 {
      ModalChoiceRows(
        options: select.options, limit: limit, allowsEmpty: true, selection: $selection)
    } else {
      Picker(
        select.placeholder ?? String(localized: "Make a selection"),
        selection: Binding(
          get: { selection.first ?? "" },
          set: { selection = $0.isEmpty ? [] : [$0] })
      ) {
        Text("None").tag("")
        ForEach(select.options, id: \.value) { option in
          Text(option.label).tag(option.value)
        }
      }
    }
  }
}

/// Options as a list with a checkmark on the chosen ones: one at most for a
/// radio group, up to `limit` for a checkbox group.
private struct ModalChoiceRows: View {
  var options: [Gateway.ModalField.Option]
  var limit: Int
  var allowsEmpty: Bool
  @Binding var selection: [String]

  var body: some View {
    ForEach(options, id: \.value) { option in
      Button {
        toggle(option.value)
      } label: {
        HStack(spacing: 10) {
          VStack(alignment: .leading, spacing: 2) {
            Text(option.label)
            if let description = option.description {
              Text(description).font(.caption).foregroundStyle(.secondary)
            }
          }
          Spacer()
          if selection.contains(option.value) {
            Image(systemName: "checkmark").foregroundStyle(.tint)
          }
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityAddTraits(selection.contains(option.value) ? .isSelected : [])
    }
  }

  private func toggle(_ value: String) {
    if limit == 1 {
      if selection == [value] {
        if allowsEmpty { selection = [] }
      } else {
        selection = [value]
      }
    } else if let index = selection.firstIndex(of: value) {
      selection.remove(at: index)
    } else if selection.count < limit {
      selection.append(value)
    }
  }
}

/// A user, role, mentionable or channel select: a row that opens the server's
/// list with a search field. Members the app hasn't loaded are asked from the gateway.
private struct ModalDirectoryField: View {
  var select: Interaction.MessageComponent.Select
  @Binding var selection: [String]
  @Binding var names: [String: String]
  var channel: ChannelStore
  var gw: GatewayStore
  @State private var picking = false

  private var choices: [SelectChoice] {
    SelectChoice.choices(for: select, channel: channel, gw: gw)
  }

  private var labels: [String] {
    let known = Dictionary(
      choices.map { ($0.value, $0.label) }, uniquingKeysWith: { first, _ in first })
    return selection.map { known[$0] ?? names[$0] ?? $0 }
  }

  var body: some View {
    Button {
      picking = true
    } label: {
      HStack {
        Text(
          labels.isEmpty
            ? (select.placeholder ?? String(localized: "Make a selection"))
            : labels.joined(separator: ", ")
        )
        .lineLimit(2)
        .foregroundStyle(labels.isEmpty ? .secondary : .primary)
        Spacer(minLength: 8)
        Image(systemName: "chevron.up.chevron.down")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .disabled(select.disabled)
    .task { await loadDefaults() }
    .sheet(isPresented: $picking) {
      SelectPickerSheet(
        select: select, choices: choices, initial: Set(selection),
        reload: { choices },
        search: select.type == 5 || select.type == 7 ? { query in await search(query) } : nil
      ) { picked in
        for choice in picked { names[choice.value] = choice.label }
        selection = picked.map(\.value)
      }
    }
  }

  /// Fetches the members the form pre-selects, if the app doesn't hold them yet.
  private func loadDefaults() async {
    guard let guild = channel.guildStore, select.type == 5 || select.type == 7 else { return }
    let ids = Set(
      (select.default_values ?? []).filter { $0.type == .user }.map {
        UserSnowflake($0.id.rawValue)
      })
    if !ids.isEmpty { await guild.requestMembers(for: ids) }
  }

  private func search(_ query: String) async {
    guard let guild = channel.guildStore else { return }
    await gw.gateway?.requestGuildMembersChunk(
      payload: .init(guild_id: guild.guildId, query: query, limit: 25))
  }
}

/// A file upload: picked from Files or Photos, held until Submit uploads them.
private struct ModalFileField: View {
  var upload: Gateway.ModalField.FileUpload
  var limit: Int
  var maxBytes: Int?
  @Binding var files: [PickedFile]
  @State private var importing = false
  @State private var photos: [PhotosPickerItem] = []
  @State private var failure: String?
  @State private var pickTasks: [Task<Void, Never>] = []

  private var allowedTypes: [UTType] {
    let types: [UTType] = (upload.file_types ?? []).compactMap { entry in
      switch entry.lowercased() {
      case "image": .image
      case "video": .movie
      case "audio": .audio
      default:
        UTType(filenameExtension: entry.trimmingCharacters(in: CharacterSet(charactersIn: ".")))
      }
    }
    return types.isEmpty ? [.item] : types
  }

  /// The message for a file past the account's limit, as when attaching to a message.
  private func limitFailure(_ size: Int) -> String? {
    guard let maxBytes, size > maxBytes else { return nil }
    let formatter = ByteCountFormatter()
    formatter.allowedUnits = [.useBytes, .useKB, .useMB]
    formatter.countStyle = .file
    let limit = formatter.string(fromByteCount: Int64(maxBytes))
    return String(localized: "Please keep files under \(limit).")
  }

  var body: some View {
    Group {
      content
    }
    .onDisappear {
      // closing the form stops copies still running; late ones delete themselves
      for task in pickTasks { task.cancel() }
      pickTasks = []
    }
  }

  @ViewBuilder private var content: some View {
    ForEach(files) { file in
      HStack {
        Image(systemName: "doc")
          .foregroundStyle(.secondary)
        Text(file.filename).lineLimit(1)
        Spacer()
        Button {
          file.discard()
          files.removeAll { $0.id == file.id }
        } label: {
          Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(Text("Remove File"))
      }
    }
    if files.count < limit {
      Button {
        importing = true
      } label: {
        Label("Choose File", systemImage: "folder")
      }
      .fileImporter(
        isPresented: $importing, allowedContentTypes: allowedTypes,
        allowsMultipleSelection: limit > 1
      ) { result in
        guard case .success(let urls) = result else { return }
        let chosen = Array(urls.prefix(max(limit - files.count, 0)))
        pickTasks.append(
          Task {
            for url in chosen {
              let scoped = url.startAccessingSecurityScopedResource()
              let size = PickedFile.size(of: url)
              if scoped { url.stopAccessingSecurityScopedResource() }
              if let tooLarge = limitFailure(size) {
                failure = tooLarge
                continue
              }
              do {
                let copied = try await PickedFile.copy(of: url)
                // the form closed while copying: nothing will send this file
                if Task.isCancelled {
                  copied.discard()
                  return
                }
                files.append(copied)
                failure = nil
              } catch {
                failure = error.localizedDescription
              }
            }
          })
      }
      PhotosPicker(
        selection: $photos, maxSelectionCount: max(limit - files.count, 1),
        matching: .any(of: [.images, .videos])
      ) {
        Label("Choose Photo", systemImage: "photo")
      }
      .onChange(of: photos) { _, items in
        guard !items.isEmpty else { return }
        photos = []
        pickTasks.append(
          Task {
            for item in items where files.count < limit {
              do {
                guard let loaded = try await item.loadTransferable(type: PickedLibraryItem.self)
                else { continue }
                var file = loaded.file
                if Task.isCancelled {
                  file.discard()
                  return
                }
                if let tooLarge = limitFailure(file.size) {
                  file.discard()
                  failure = tooLarge
                  continue
                }
                let ext = item.supportedContentTypes.first?.preferredFilenameExtension ?? "jpg"
                file.filename = "Photo \(files.count + 1).\(ext)"
                files.append(file)
                failure = nil
              } catch {
                failure = error.localizedDescription
              }
            }
          })
      }
    }
    if let failure {
      Text(failure).font(.caption).foregroundStyle(.red)
    }
  }
}

/// A color picker whose answer is an RGB integer, or none for an optional field.
private struct ModalColorField: View {
  var title: String
  var isRequired: Bool
  @Binding var color: Int?

  var body: some View {
    HStack {
      ColorPicker(
        title,
        selection: Binding(
          get: { Color(modalRGB: color ?? 0) },
          set: { color = $0.rgbInteger }),
        supportsOpacity: false
      )
      .labelsHidden()
      Text(color.map { String(format: "#%06X", $0) } ?? String(localized: "No color chosen"))
        .foregroundStyle(color == nil ? .secondary : .primary)
        .monospacedDigit()
      Spacer()
      if !isRequired, color != nil {
        Button("Clear", role: .destructive) { color = nil }
          .buttonStyle(.borderless)
      }
    }
  }
}

extension Color {
  fileprivate init(modalRGB rgb: Int) {
    self.init(
      .sRGB, red: Double((rgb >> 16) & 0xFF) / 255, green: Double((rgb >> 8) & 0xFF) / 255,
      blue: Double(rgb & 0xFF) / 255)
  }

  fileprivate var rgbInteger: Int {
    let resolved = resolve(in: EnvironmentValues())
    func byte(_ value: Float) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }
    return byte(resolved.red) << 16 | byte(resolved.green) << 8 | byte(resolved.blue)
  }
}

// MARK: - Message footers

extension MessageCell {
  /// "<bot> is thinking…" on a deferred reply, "Only you can see this" with
  /// Dismiss on an ephemeral one, and an interaction's failure, like Discord.
  struct InteractionFooter: View {
    var message: DiscordChannel.PartialMessage
    var channelStore: ChannelStore

    var body: some View {
      let flags = message.flags
      let failure = BotInteractions.shared.failures[message.id]
      if flags?.contains(.loading) == true {
        HStack(spacing: 6) {
          ProgressView().controlSize(.small)
          Text(
            "\(message.author?.global_name ?? message.author?.username ?? String(localized: "The application")) is thinking…"
          )
          .font(.callout)
          .foregroundStyle(.secondary)
        }
      }
      if let failure {
        Label(failure, systemImage: "exclamationmark.circle.fill")
          .font(.caption)
          .foregroundStyle(.red)
      }
      if flags?.contains(.ephemeral) == true {
        HStack(spacing: 4) {
          Image(systemName: "eye")
          Text("Only you can see this")
          Text(verbatim: "•")
          Button("Dismiss message") {
            channelStore.messages.removeValue(forKey: message.id)
          }
          .buttonStyle(.plain)
          .foregroundStyle(.tint)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
      }
    }
  }
}
