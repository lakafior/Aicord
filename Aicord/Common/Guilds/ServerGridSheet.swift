//
//  ServerGridSheet.swift
//  Aicord
//

#if os(iOS)
  import AicordKit
  import SwiftUI

  /// The servers as a grid, with direct messages on top, folders that open in place and a
  /// search. Picking a server opens it and closes the sheet.
  struct ServerGridSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appState) private var appState
    @Environment(\.gateway) private var gw
    @Environment(\.theme) private var theme
    /// The compact layout (iPhone, iPad in Slide Over or a narrow Split View) has direct
    /// messages in their own tab.
    var isCompact = false

    @State private var query = ""
    @State private var openFolders: Set<String> = []

    private static let columns = 4

    var body: some View {
      NavigationStack {
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 14) {
            if showsDirectMessages {
              directMessagesRow
            }
            if searchText.isEmpty {
              ForEach(rows(of: gw.serverListEntries), id: \.first?.id) { row in
                entryRow(row)
              }
            } else {
              ForEach(rows(of: matches), id: \.first?.id) { row in
                entryRow(row)
              }
              if matches.isEmpty && !showsDirectMessages {
                ContentUnavailableView.search(text: searchText)
              }
            }
          }
          .padding(.horizontal, 12)
          .padding(.vertical, 8)
          .animation(.smooth(duration: 0.25), value: openFolders)
        }
        .navigationTitle("Server")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { dismiss() }
          }
        }
        .searchable(
          text: $query,
          placement: .navigationBarDrawer(displayMode: .always),
          prompt: Text("Search")
        )
      }
      // the sheet's handle sits above the title bar, not on it
      .safeAreaPadding(.top, isCompact ? 12 : 0)
    }

    private var searchText: String {
      query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Every server whose name contains the search, from its first letter.
    private var matches: [ServerListEntry] {
      gw.serverListEntries
        .flatMap(\.guilds)
        .filter { $0.name.localizedStandardContains(searchText) }
        .map(ServerListEntry.guild)
    }

    private var showsDirectMessages: Bool {
      searchText.isEmpty
        || String(localized: "Direct Messages").localizedStandardContains(searchText)
    }

    // MARK: - Rows

    private var directMessagesRow: some View {
      let isSelected = appState.selectedGuild == nil
      let mentions = GuildButton.dmMentionCount(gw)
      return Button {
        open(nil)
      } label: {
        HStack(spacing: 12) {
          GuildIconView(guild: nil, isSelected: isSelected)
            .frame(width: 44, height: 44)
            .clipShape(.rect(cornerRadius: 12, style: .continuous))
          Text("Direct Messages")
            .font(.body.weight(.semibold))
            .foregroundStyle(.primary)
          Spacer(minLength: 8)
          if GuildButton.hasUnreadDMs(gw) {
            UnreadDot()
          }
          MentionCountBadge(count: mentions)
          Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(.fill.tertiary)
        )
        .overlay {
          if isSelected {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
              .strokeBorder(theme.common.accent, lineWidth: 3)
          }
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(
        Self.spokenLabel(
          String(localized: "Direct Messages"),
          hasUnread: GuildButton.hasUnreadDMs(gw), mentions: mentions)
      )
      .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// "Swift Studio, unread, 2 mentions" for VoiceOver.
    private static func spokenLabel(_ name: String, hasUnread: Bool, mentions: Int) -> Text {
      var parts = [name]
      if hasUnread { parts.append(String(localized: "Unread")) }
      if mentions > 0 { parts.append(String(localized: "\(mentions) mentions")) }
      return Text(parts.joined(separator: ", "))
    }

    private func rows(of entries: [ServerListEntry]) -> [[ServerListEntry]] {
      stride(from: 0, to: entries.count, by: Self.columns).map {
        Array(entries[$0..<min($0 + Self.columns, entries.count)])
      }
    }

    @ViewBuilder
    private func entryRow(_ row: [ServerListEntry]) -> some View {
      HStack(alignment: .top, spacing: 8) {
        ForEach(row) { entry in
          tile(entry)
        }
        // keeps a short last row's tiles at the width of the others
        ForEach(0..<(Self.columns - row.count), id: \.self) { _ in
          Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
        }
      }

      // an open folder's servers, indented under the row that holds it
      ForEach(row) { entry in
        if case .folder(let folder, let guilds) = entry, openFolders.contains(entry.id) {
          folderContents(folder: folder, guilds: guilds)
        }
      }
    }

    private func folderContents(
      folder: ServerListEntry.Folder,
      guilds: [Guild]
    ) -> some View {
      VStack(alignment: .leading, spacing: 12) {
        ForEach(rows(of: guilds.map(ServerListEntry.guild)), id: \.first?.id) { row in
          HStack(alignment: .top, spacing: 8) {
            ForEach(row) { tile($0) }
            ForEach(0..<(Self.columns - row.count), id: \.self) { _ in
              Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
            }
          }
        }
      }
      .padding(10)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .fill(folderColor(folder)?.opacity(0.18) ?? Color.secondary.opacity(0.12))
      )
      .padding(.leading, 20)
      .transition(.move(edge: .top).combined(with: .opacity))
    }

    private func folderColor(_ folder: ServerListEntry.Folder) -> Color? {
      guard folder.hasColor else { return nil }
      return DiscordColor(value: Int(folder.color.value))?.asColor()
    }

    // MARK: - Tiles

    @ViewBuilder
    private func tile(_ entry: ServerListEntry) -> some View {
      switch entry {
      case .guild(let guild):
        guildTile(guild)
      case .folder(let folder, let guilds):
        folderTile(entry.id, folder: folder, guilds: guilds)
      }
    }

    private func guildTile(_ guild: Guild) -> some View {
      let isSelected = appState.selectedGuild == guild.id
      let mentions = GuildButton.mentionCount(guild, readStates: gw.readStates)
      let hasUnread = GuildButton.hasUnreadChannels(guild, readStates: gw.readStates)
      return Button {
        open(guild.id)
      } label: {
        VStack(spacing: 6) {
          GuildIconView(guild: guild, isSelected: isSelected)
            .aspectRatio(1, contentMode: .fit)
            .clipShape(.rect(cornerRadius: 16, style: .continuous))
            .overlay {
              if isSelected {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                  .strokeBorder(theme.common.accent, lineWidth: 4)
              }
            }
            .overlay(alignment: .topLeading) {
              if hasUnread { UnreadDot().offset(x: -3, y: -3) }
            }
            .overlay(alignment: .bottomTrailing) {
              MentionCountBadge(count: mentions).offset(x: 4, y: 4)
            }
          Text(guild.name)
            .font(.caption)
            .foregroundStyle(isSelected ? .primary : .secondary)
            .lineLimit(2)
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .guildContextMenu(guild)
      .serverDragDrop(guild)
      .accessibilityLabel(
        Self.spokenLabel(guild.name, hasUnread: hasUnread, mentions: mentions)
      )
      .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func folderTile(
      _ id: String,
      folder: ServerListEntry.Folder,
      guilds: [Guild]
    ) -> some View {
      let isOpen = openFolders.contains(id)
      let mentions = guilds.reduce(0) {
        $0 + GuildButton.mentionCount($1, readStates: gw.readStates)
      }
      let hasUnread = guilds.contains {
        GuildButton.hasUnreadChannels($0, readStates: gw.readStates)
      }
      let containsSelected = guilds.contains { $0.id == appState.selectedGuild }
      let name = gw.serverFolderTitle(folder)
      return Button {
        ImpactGenerator.impact(style: .light)
        if isOpen { openFolders.remove(id) } else { openFolders.insert(id) }
      } label: {
        VStack(spacing: 6) {
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(folderColor(folder)?.opacity(0.3) ?? Color.secondary.opacity(0.2))
            .aspectRatio(1, contentMode: .fit)
            .overlay { folderMosaic(guilds) }
            .overlay {
              if containsSelected {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                  .strokeBorder(theme.common.accent, lineWidth: 4)
              }
            }
            .overlay(alignment: .topLeading) {
              if hasUnread { UnreadDot().offset(x: -3, y: -3) }
            }
            .overlay(alignment: .bottomTrailing) {
              MentionCountBadge(count: mentions).offset(x: 4, y: 4)
            }
          VStack(spacing: 0) {
            Text(name)
              .font(.caption)
              .foregroundStyle(.secondary)
              .lineLimit(1)
            Text("\(guilds.count) servers")
              .font(.caption2)
              .foregroundStyle(.tertiary)
          }
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .serverFolderContextMenu(folder)
      .serverFolderDrop(folder)
      .accessibilityLabel(Self.spokenLabel(name, hasUnread: hasUnread, mentions: mentions))
      .accessibilityValue(isOpen ? Text("Expanded") : Text("Collapsed"))
      .accessibilityAddTraits(containsSelected ? .isSelected : [])
    }

    /// The first four servers of a folder as small icons.
    private func folderMosaic(_ guilds: [Guild]) -> some View {
      let shown = Array(guilds.prefix(4))
      return Grid(horizontalSpacing: 3, verticalSpacing: 3) {
        ForEach(0..<2, id: \.self) { row in
          GridRow {
            ForEach(0..<2, id: \.self) { column in
              if let guild = shown[safe: row * 2 + column] {
                GuildIconView(guild: guild)
                  .aspectRatio(1, contentMode: .fit)
                  .clipShape(.circle)
              } else {
                Color.clear.aspectRatio(1, contentMode: .fit)
              }
            }
          }
        }
      }
      .padding(8)
    }

    private func open(_ guild: GuildSnowflake?) {
      ImpactGenerator.impact(style: .light)
      appState.selectedGuild = guild
      // in the compact layout, direct messages live in the Messages tab
      if guild == nil, isCompact { appState.messagesTabRequests += 1 }
      dismiss()
    }
  }

  /// A small dot: something in here is unread.
  private struct UnreadDot: View {
    var body: some View {
      Circle()
        .fill(.primary)
        .frame(width: 10, height: 10)
        .overlay(Circle().strokeBorder(.background, lineWidth: 2))
        .accessibilityLabel(Text("Unread"))
    }
  }
#endif
