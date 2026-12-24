//
//  ServerFolders.swift
//  Aicord
//

import AicordKit
import SwiftUI
import UniformTypeIdentifiers

typealias GuildFolderProto = DiscordProtos_DiscordUsers_V1_PreloadedUserSettings.GuildFolder

// MARK: - Saving

extension ServerFolderLayout.Item {
  init(_ folder: GuildFolderProto) {
    self.init(
      id: folder.hasID ? folder.id.value : nil,
      name: folder.hasName && !folder.name.value.isEmpty ? folder.name.value : nil,
      color: folder.hasColor ? folder.color.value : nil,
      guilds: folder.guildIds)
  }
}

extension GatewayStore {
  /// Changes the account's server folders with `edit` and saves them the way Discord does:
  /// the folders, each with its id, name, color and servers; a server on its own is a
  /// folder without id. The list shows the change at once; if saving fails it goes
  /// back to how it was and the error is thrown. Nothing is sent when `edit` changes
  /// nothing.
  func editServerFolders(_ edit: (inout ServerFolderLayout) -> Void) async throws {
    let folders = settings.userSettings.guildFolders.folders
    let unlisted = unlistedGuildIDs(pinned: PinnedPlacesStore.shared.guilds)
      .compactMap { UInt64($0.rawValue) }
    var layout = ServerFolderLayout(
      listed: folders.map(ServerFolderLayout.Item.init), unlisted: unlisted)
    let before = layout
    edit(&layout)
    guard layout != before else { return }

    let saved = layout.items.map { item -> GuildFolderProto in
      // keep what Aicord doesn't know about a folder
      var folder =
        folders.first { existing in
          item.id != nil
            ? existing.hasID && existing.id.value == item.id
            : !existing.hasID && existing.guildIds == item.guilds
        } ?? GuildFolderProto()
      folder.guildIds = item.guilds
      if let id = item.id { folder.id.value = id } else { folder.clearID() }
      if let name = item.name { folder.name.value = name } else { folder.clearName() }
      if let color = item.color { folder.color.value = color } else { folder.clearColor() }
      return folder
    }
    let previous = settings.userSettings.guildFolders
    do {
      try await settings.patchUserSettings { $0.guildFolders.folders = saved }
    } catch {
      if settings.userSettings.guildFolders.folders == saved {
        settings.userSettings.guildFolders = previous
      }
      throw error
    }
  }

  /// An id for a new folder that no folder of the account has.
  func newServerFolderID() -> Int64 {
    let taken = Set(settings.userSettings.guildFolders.folders.filter(\.hasID).map(\.id.value))
    while true {
      let id = Int64.random(in: 1...Int64(UInt32.max))
      if !taken.contains(id) { return id }
    }
  }

  /// The name a folder goes by, as in Discord: its own, or the names of its first servers.
  func serverFolderTitle(_ folder: GuildFolderProto) -> String {
    if folder.hasName, !folder.name.value.isEmpty { return folder.name.value }
    let names = folder.guildIds.compactMap { user.guilds[GuildSnowflake(String($0))]?.name }
    guard !names.isEmpty else { return String(localized: "Folder") }
    let shown = names.prefix(3).joined(separator: ", ")
    return names.count > 3 ? shown + "…" : shown
  }

  /// The account's folders, not the servers on their own.
  var serverFolders: [GuildFolderProto] {
    settings.userSettings.guildFolders.folders.filter(\.hasID)
  }
}

// MARK: - Palette

/// The colors Discord offers for a folder.
enum ServerFolderPalette {
  static let colors: [(name: LocalizedStringResource, value: UInt64)] = [
    ("Blurple", 0x5865F2), ("Blue", 0x3498DB), ("Green", 0x57F287),
    ("Yellow", 0xFEE75C), ("Orange", 0xE67E22), ("Red", 0xED4245), ("Pink", 0xEB459E),
  ]
  static let standard: UInt64 = 0x5865F2

  static func color(_ value: UInt64) -> Color {
    DiscordColor(value: Int(value))?.asColor() ?? .accentColor
  }
}

// MARK: - Menus

/// "Add to Folder" and "Remove from Folder" for a server's menu.
struct ServerFolderMenuItems: View {
  @Environment(\.gateway) private var gw
  let guild: Guild
  @Binding var showsNewFolder: Bool
  @Binding var error: String?

  private var rawID: UInt64? { UInt64(guild.id.rawValue) }

  var body: some View {
    let current = gw.serverFolders.first { rawID.map($0.guildIds.contains) ?? false }
    Menu("Add to Folder", systemImage: "folder.badge.plus") {
      ForEach(gw.serverFolders.filter { $0.id.value != current?.id.value }, id: \.id.value) {
        folder in
        Button(gw.serverFolderTitle(folder), systemImage: "folder") {
          add(to: folder.id.value)
        }
      }
      Button("New Folder…", systemImage: "plus") { showsNewFolder = true }
    }
    if current != nil {
      Button("Remove from Folder", systemImage: "folder.badge.minus") {
        guard let rawID else { return }
        saveInBackground($error) { try await gw.editServerFolders { $0.remove(rawID) } }
      }
    }
  }

  private func add(to folder: Int64) {
    guard let rawID else { return }
    saveInBackground($error) { try await gw.editServerFolders { $0.add(rawID, toFolder: folder) } }
  }
}

/// The menu of a folder on long press or right click.
struct FolderContextMenu: ViewModifier {
  @Environment(\.gateway) private var gw
  let folder: GuildFolderProto
  @State private var showsEdit = false
  @State private var error: String?

  func body(content: Content) -> some View {
    content
      .contextMenu {
        Button("Edit Folder…", systemImage: "pencil") { showsEdit = true }
        Button("Dissolve Folder", systemImage: "folder.badge.minus", role: .destructive) {
          let id = folder.id.value
          saveInBackground($error) { try await gw.editServerFolders { $0.dissolve(id) } }
        }
      }
      .sheet(isPresented: $showsEdit) {
        ServerFolderSheet(mode: .edit(folder: folder.id.value), error: $error)
      }
      .saveErrorAlert($error)
  }
}

// MARK: - Sheet

/// Name and color of a new folder or an existing one.
struct ServerFolderSheet: View {
  enum Mode {
    /// A new folder that starts with this server.
    case new(guild: UInt64)
    case edit(folder: Int64)
  }

  @Environment(\.dismiss) private var dismiss
  @Environment(\.gateway) private var gw
  let mode: Mode
  @Binding var error: String?
  @State private var name = ""
  /// nil: the folder has no color of its own
  @State private var color: UInt64? = ServerFolderPalette.standard

  var body: some View {
    NavigationStack {
      Form {
        Section {
          TextField("Name (optional)", text: $name)
            .autocorrectionDisabled()
        } header: {
          Text("Folder Name")
        }
        Section {
          // four per row, so the eight swatches always fill two even rows
          LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
            spacing: 10
          ) {
            noColorSwatch
            ForEach(ServerFolderPalette.colors, id: \.value) { entry in
              swatch(entry)
            }
          }
          .padding(.vertical, 4)
        } header: {
          Text("Folder Color")
        }
      }
      .formStyle(.grouped)
      .navigationTitle(title)
      #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
      #endif
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button(isNew ? "Create" : "Save") { save() }
        }
      }
    }
    #if os(macOS)
      .frame(width: 420, height: 360)
    #else
      .presentationDetents([.medium])
    #endif
    .onAppear(perform: load)
  }

  private var isNew: Bool {
    if case .new = mode { true } else { false }
  }

  private var title: LocalizedStringKey {
    isNew ? "New Folder" : "Edit Folder"
  }

  private var noColorSwatch: some View {
    Button {
      color = nil
    } label: {
      Circle()
        .fill(Color.secondary.opacity(0.25))
        .frame(width: 28, height: 28)
        .overlay {
          Image(systemName: color == nil ? "checkmark" : "slash.circle")
            .font(.footnote.weight(.bold))
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(Text("No Color"))
    .accessibilityAddTraits(color == nil ? .isSelected : [])
  }

  private func swatch(_ entry: (name: LocalizedStringResource, value: UInt64)) -> some View {
    Button {
      color = entry.value
    } label: {
      Circle()
        .fill(ServerFolderPalette.color(entry.value))
        .frame(width: 28, height: 28)
        .overlay {
          if color == entry.value {
            Image(systemName: "checkmark")
              .font(.footnote.weight(.bold))
              .foregroundStyle(.white)
          }
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(Text(entry.name))
    .accessibilityAddTraits(color == entry.value ? .isSelected : [])
  }

  private func load() {
    guard case .edit(let id) = mode,
      let folder = gw.serverFolders.first(where: { $0.id.value == id })
    else { return }
    name = folder.hasName ? folder.name.value : ""
    color = folder.hasColor ? folder.color.value : nil
  }

  private func save() {
    let name = name
    let color = color
    let newID = gw.newServerFolderID()
    let mode = mode
    dismiss()
    saveInBackground($error) {
      try await gw.editServerFolders { layout in
        switch mode {
        case .new(let guild):
          layout.makeFolder(id: newID, name: name, color: color, guilds: [guild])
        case .edit(let id):
          layout.update(id, name: name, color: color)
        }
      }
    }
  }
}

// MARK: - Drag and drop

/// Dropping a server on another makes a folder, on a folder adds it.
/// Servers pinned in Aicord stay out: their place in the list is not theirs.
struct ServerDrag: Codable, Transferable {
  let guild: UInt64

  init(_ guild: Guild) { self.guild = UInt64(guild.id.rawValue) ?? 0 }

  static var transferRepresentation: some TransferRepresentation {
    CodableRepresentation(contentType: .aicordServerDrag)
  }
}

extension UTType {
  /// A server dragged in the list: only Aicord takes it, text fields do not.
  static let aicordServerDrag = UTType(exportedAs: "net.smigi.aicord.server-drag")
}

private struct ServerDragDrop: ViewModifier {
  @Environment(\.gateway) private var gw
  @Environment(\.theme) private var theme
  /// A server: it can be dragged and dropped on. A folder: it takes drops only.
  let guild: Guild?
  let folder: GuildFolderProto?
  @State private var isTargeted = false
  @State private var error: String?

  func body(content: Content) -> some View {
    let isPinned = guild.map { PinnedPlacesStore.shared.isPinned($0.id) } ?? false
    if isPinned {
      content
    } else {
      dropping(draggable(content))
    }
  }

  @ViewBuilder
  private func draggable(_ content: Content) -> some View {
    if let guild {
      content.draggable(ServerDrag(guild))
    } else {
      content
    }
  }

  private func dropping(_ content: some View) -> some View {
    content
      .dropDestination(for: ServerDrag.self) { items, _ in
        guard let dragged = items.first?.guild, dragged != 0 else { return false }
        drop(dragged)
        return true
      } isTargeted: {
        isTargeted = $0
      }
      .overlay {
        if isTargeted {
          RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(theme.common.accent, lineWidth: 3)
            .allowsHitTesting(false)
        }
      }
      .saveErrorAlert($error)
  }

  private func drop(_ dragged: UInt64) {
    let newID = gw.newServerFolderID()
    if let folder {
      let id = folder.id.value
      saveInBackground($error) { try await gw.editServerFolders { $0.add(dragged, toFolder: id) } }
    } else if let target = guild.flatMap({ UInt64($0.id.rawValue) }) {
      saveInBackground($error) {
        try await gw.editServerFolders { $0.drop(dragged, onto: target, newFolderID: newID) }
      }
    }
  }
}

extension View {
  /// A server that can be dragged onto other servers and folders, and takes drops.
  func serverDragDrop(_ guild: Guild) -> some View {
    modifier(ServerDragDrop(guild: guild, folder: nil))
  }

  /// A folder that takes servers dropped on it.
  func serverFolderDrop(_ folder: GuildFolderProto) -> some View {
    modifier(ServerDragDrop(guild: nil, folder: folder))
  }

  /// The menu a folder shows on long press or right click.
  func serverFolderContextMenu(_ folder: GuildFolderProto) -> some View {
    modifier(FolderContextMenu(folder: folder))
  }
}
