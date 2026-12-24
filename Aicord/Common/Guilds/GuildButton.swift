//
//  GuildButton.swift
//  PaiCord
//
// Created by Lakhan Lothiyi on 02/09/2025.
// Copyright © 2025 Lakhan Lothiyi.
//

import AicordKit
import Playgrounds
import SwiftUI

/// Shows a guild folder or standalone guild
struct GuildButton: View {
  var guild: Guild?
  var guilds: [Guild]?
  var folder: DiscordProtos_DiscordUsers_V1_PreloadedUserSettings.GuildFolder?
  @Environment(\.appState) var appState
  @Environment(\.gateway) var gw
  @Environment(\.colorScheme) var colorScheme
  @Environment(\.theme) var theme
  @State var isHovering: Bool = false

  #if os(macOS)
    static let railWidth: CGFloat = 52
    static let railPadding: CGFloat = 8
  #else
    static let railPadding: CGFloat = 10
  #endif
  /// The icon fills the rail between its padding.
  static var iconSize: CGFloat {
    #if os(macOS)
      railWidth - 2 * railPadding
    #else
      48
    #endif
  }

  init(guild: Guild?) {
    self.guild = guild
    self.guilds = nil
    self.folder = nil
  }

  init(
    folder: DiscordProtos_DiscordUsers_V1_PreloadedUserSettings.GuildFolder,
    guilds: [Guild]
  ) {
    self.guilds = guilds
    self.folder = folder
  }

  var body: some View {
    if let folder, let guilds, folder.hasID {
      // must be a folder
      FolderButtons(id: folder.id.value, folder: folder, guilds: guilds)
        .padding(-2)
    } else {
      // either a guild or DMs
      let badgeCount = guild.map(mentionCount) ?? dmMentionCount
      let hasUnread = guild.map(hasUnreadChannels) ?? hasUnreadDMs
      guildButton(from: guild)
        .reverseMask(alignment: .bottomTrailing) {
          if badgeCount > 0 {
            Circle()
              .frame(width: 20, height: 20)
              .offset(x: 2, y: 2)
          }
        }
        .onHover { isHovering = $0 }
        .overlay(alignment: .leading) {
          // the pill's heights follow the icon's size (38 of 48 on iOS)
          let scale = Self.iconSize / 48
          let height: CGFloat = {
            // if the guild is selected
            if appState.selectedGuild == guild?.id {
              return 38 * scale
            } else if isHovering {
              return 20 * scale
            } else if hasUnread {
              return 8
            } else {
              return 0
            }
          }()

          RailPill(height: height)
            .offset(x: -Self.railPadding)
        }
        .overlay(alignment: .bottomTrailing) {
          MentionCountBadge(count: badgeCount)
        }
    }
  }

  /// Contains its own list of buttons, expands and contracts.
  struct FolderButtons: View {
    @Environment(\.appState) var appState
    @Environment(\.gateway) var gw
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.theme) var theme

    var id: Int64
    var folder: DiscordProtos_DiscordUsers_V1_PreloadedUserSettings.GuildFolder
    var guilds: [Guild]

    // key is GuildFolders.\(id).isExpanded
    @State var isExpanded: Bool {
      didSet {
        UserDefaults.standard.set(
          isExpanded,
          forKey: "GuildFolders.\(id).isExpanded"
        )
      }
    }
    @State var isHovering: Bool = false

    /// The open server is in this folder, which is closed.
    var containsSelectedGuild: Bool {
      guard !isExpanded, let selected = appState.selectedGuild else { return false }
      return guilds.contains { $0.id == selected }
    }

    var folderMentionCount: Int {
      guilds.reduce(0) {
        $0 + GuildButton.mentionCount($1, readStates: gw.readStates)
      }
    }

    init(
      id: Int64,
      folder: DiscordProtos_DiscordUsers_V1_PreloadedUserSettings.GuildFolder,
      guilds: [Guild]
    ) {
      self.id = id
      self.folder = folder
      self.guilds = guilds
      self._isExpanded = .init(
        initialValue: UserDefaults.standard.bool(
          forKey: "GuildFolders.\(id).isExpanded"
        )
      )
    }

    var body: some View {
      VStack {
        Button {
          ImpactGenerator.impact(style: .light)
          withAnimation {
            isExpanded.toggle()
          }
        } label: {
          if isExpanded {
            Rectangle()
              .fill(.clear)
              .aspectRatio(1, contentMode: .fit)
              .overlay {
                if folder.hasColor,
                  let color = DiscordColor(value: Int(folder.color.value))?
                    .asColor()
                {
                  Image(systemName: "folder.fill")
                    .font(.title2)
                    .foregroundStyle(color)
                } else {
                  Image(systemName: "folder.fill")
                    .font(.title2)
                    .foregroundStyle(.primary)
                }
              }
              .transition(.blurReplace)
          } else {
            // 2 x 2 grid of first 4 guilds. If less than 4, just show what we have with empty spaces. no animated icons here.
            Rectangle()
              .fill(.clear)
              .aspectRatio(1, contentMode: .fit)
              .overlay {
                VStack(spacing: 2) {
                  HStack(spacing: 2) {
                    if let guild = guilds[safe: 0] {
                      icon(for: guild)
                    } else {
                      Color.clear
                    }
                    if let guild = guilds[safe: 1] {
                      icon(for: guild)
                    } else {
                      Color.clear
                    }
                  }
                  HStack(spacing: 2) {
                    if let guild = guilds[safe: 2] {
                      icon(for: guild)
                    } else {
                      Color.clear
                    }
                    if let guild = guilds[safe: 3] {
                      icon(for: guild)
                    } else {
                      Color.clear
                    }
                  }
                }
                .padding(2)
              }
              .transition(.blurReplace)
          }
        }
        .buttonStyle(.borderless)
        .clipShape(.rect(cornerRadius: 14, style: .continuous))
        .serverFolderContextMenu(folder)
        .serverFolderDrop(folder)
        .accessibilityLabel(gw.serverFolderTitle(folder))
        .accessibilityValue(isExpanded ? Text("Expanded") : Text("Collapsed"))
        .accessibilityAddTraits(containsSelectedGuild ? .isSelected : [])
        .reverseMask(alignment: .bottomTrailing) {
          if !isExpanded, folderMentionCount > 0 {
            Circle()
              .frame(width: 20, height: 20)
              .offset(x: 2, y: 2)
          }
        }
        .onHover { self.isHovering = $0 }
        .background {
          if containsSelectedGuild {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
              .fill(theme.common.accent.opacity(0.3))
          }
        }
        .overlay(alignment: .leading) {
          let height: CGFloat = {
            if isExpanded {  // priority: the open server shows its own pill
              return 0
            } else if containsSelectedGuild {
              return 38 * GuildButton.iconSize / 48
            } else if isHovering {
              return 20
            } else if guilds.contains(where: {
              GuildButton.hasUnreadChannels($0, readStates: gw.readStates)
            }) {
              return 8
            } else {
              return 0
            }
          }()
          RailPill(height: height)
            .frame(maxWidth: .infinity, alignment: .leading)
            .offset(x: -(GuildButton.railPadding - 2))
        }
        .overlay(alignment: .bottomTrailing) {
          if !isExpanded {
            MentionCountBadge(count: folderMentionCount)
          }
        }

        if isExpanded {
          // the folder was given its guilds without the pinned ones
          ForEach(guilds) { guild in
            GuildButton(guild: guild)  // imagine recursion lol (i joke)
              .padding(.horizontal, 2)
              .padding(
                .top,
                guild.id == guilds.first?.id ? 2 : 0
              )
              .padding(
                .bottom,
                guild.id == (guilds.last?.id ?? (try! .makeFake())) ? 2 : 0
              )
          }
          .transition(.move(edge: .top).combined(with: .opacity))
        }
      }
      .background {
        if folder.hasColor,
          let color = DiscordColor(value: Int(folder.color.value))?.asColor()
        {
          Rectangle()
            .fill(color.secondary.opacity(0.35))
            .clipShape(.rect(cornerRadius: 10, style: .continuous))
        } else {
          Rectangle()
            .fill(theme.common.secondaryBackground.secondary)
            .clipShape(.rect(cornerRadius: 10, style: .continuous))
        }
      }
    }

    @ViewBuilder
    func icon(for guild: Guild) -> some View {
      if let icon = guild.icon {
        NukeImage(animation: .never) { animated in
          DiscordImageURL.guildIcon(
            id: guild.id,
            icon: icon,
            animated: animated
          )
        }
        .resizable()
        .scaledToFill()
          .aspectRatio(1, contentMode: .fit)
          .clipShape(.circle)
      } else {
        Rectangle()
          .fill(.gray.opacity(0.3))
          .aspectRatio(1, contentMode: .fit)
          .overlay {
            //            // get initials from guild name
            let initials: String = guild.name
              .split(separator: " ")
              .compactMap(\.first)
              .reduce("") { $0 + String($1) }

            Text(initials)
              .minimumScaleFactor(0.1)
              .foregroundStyle(
                colorScheme == .dark
                  ? .white
                  : .black
              )
          }
          .clipShape(.rounded)
      }
    }

  }

  /// A button representing a guild or DMs
  func guildButton(from guild: Guild?) -> some View {
    Button {
      ImpactGenerator.impact(style: .light)
      appState.selectedGuild = guild?.id
    } label: {
      let isSelected = appState.selectedGuild == guild?.id
      GuildIconView(guild: guild, isSelected: isSelected, animates: isSelected)
        .clipShape(.rect(cornerRadius: isSelected ? 14 : 32, style: .continuous))
        .animation(.smooth(duration: 0.25), value: isSelected)
    }
    .help(guild == nil ? "Direct Messages" : guild!.name)
    .accessibilityLabel(guild?.name ?? String(localized: "Direct Messages"))
    .accessibilityAddTraits(appState.selectedGuild == guild?.id ? .isSelected : [])
    .buttonStyle(.borderless)
    .modifier(OptionalGuildContextMenu(guild: guild))
  }

  /// Direct messages have no server menu.
  private struct OptionalGuildContextMenu: ViewModifier {
    let guild: Guild?
    func body(content: Content) -> some View {
      if let guild {
        content.guildContextMenu(guild).serverDragDrop(guild)
      } else {
        content
      }
    }
  }

  var hasUnreadDMs: Bool {
    GuildButton.hasUnreadDMs(gw)
  }

  var dmMentionCount: Int {
    GuildButton.dmMentionCount(gw)
  }

  static func hasUnreadDMs(_ gw: GatewayStore) -> Bool {
    gw.user.privateChannels.values.contains {
      !$0.isPendingMessageRequest && !$0.isSpam
        && gw.readStates.isUnread(channelId: $0.id, lastMessageId: $0.last_message_id)
    }
  }

  static func dmMentionCount(_ gw: GatewayStore) -> Int {
    gw.user.privateChannels.values
      .filter { !$0.isPendingMessageRequest && !$0.isSpam }
      .reduce(0) { $0 + gw.readStates.mentionCount(channelId: $1.id) }
  }

  func hasUnreadChannels(_ guild: Guild) -> Bool {
    GuildButton.hasUnreadChannels(guild, readStates: gw.readStates)
  }

  static func hasUnreadChannels(_ guild: Guild, readStates: ReadStateStore)
    -> Bool
  {
    (guild.channels ?? []).contains { channel in
      guard channel.type == .guildText || channel.type == .guildAnnouncement
      else {
        return false
      }
      return readStates.isUnread(
        channelId: channel.id,
        lastMessageId: channel.last_message_id
      )
    }
  }

  func mentionCount(_ guild: Guild) -> Int {
    GuildButton.mentionCount(guild, readStates: gw.readStates)
  }

  static func mentionCount(_ guild: Guild, readStates: ReadStateStore) -> Int {
    (guild.channels ?? []).reduce(0) { partial, channel in
      guard channel.type == .guildText || channel.type == .guildAnnouncement
      else {
        return partial
      }
      return partial + readStates.mentionCount(channelId: channel.id)
    }
  }
}

/// A server's icon, or its initials, or the speech bubbles for direct messages.
/// Square and unclipped: the caller picks the shape.
struct GuildIconView: View {
  var guild: Guild?
  var isSelected = false
  var animates = false
  @Environment(\.colorScheme) var colorScheme
  @Environment(\.theme) var theme

  var body: some View {
    if let guild {
      if let icon = guild.icon {
        NukeImage(animation: .enabled(animates)) { animated in
          DiscordImageURL.guildIcon(id: guild.id, icon: icon, animated: animated)
        }
        .resizable()
        .scaledToFill()
      } else {
        Rectangle()
          .fill(.clear)
          .aspectRatio(1, contentMode: .fit)
          .background(isSelected ? .accent : .gray.opacity(0.3))
          .overlay {
            // get initials from guild name
            let initials = guild.name
              .split(separator: " ")
              .compactMap(\.first)
              .reduce("") { $0 + String($1) }

            Text(initials)
              .font(.title2)
              .minimumScaleFactor(0.1)
              .foregroundStyle(
                colorScheme == .dark ? Color.white : (isSelected ? Color.white : Color.black)
              )
          }
      }
    } else {
      Rectangle()
        .fill(.clear)
        .aspectRatio(1, contentMode: .fit)
        .overlay {
          Image(systemName: "bubble.left.and.bubble.right.fill")
            .font(.title2)
            .foregroundStyle(
              colorScheme == .dark ? .white : isSelected ? .white : .black
            )
        }
        .background(
          isSelected
            ? theme.common.accent
            : theme.common.primaryButtonBackground.opacity(0.5)
        )
    }
  }
}

/// Discord's marker at the rail's edge: tall for the open place, short for unread.
struct RailPill: View {
  var height: CGFloat

  var body: some View {
    UnevenRoundedRectangle(bottomTrailingRadius: 4, topTrailingRadius: 4)
      .fill(.primary)
      .frame(width: 4, height: height)
      .opacity(height == 0 ? 0 : 1)
      .offset(x: height == 0 ? -4 : 0)
      .animation(.smooth(duration: 0.25), value: height)
      .accessibilityHidden(true)
  }
}

#Preview {
  ScrollView {
    GuildButton(guild: nil)
  }
}
