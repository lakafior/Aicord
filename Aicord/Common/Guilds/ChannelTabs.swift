//
//  ChannelTabs.swift
//  Aicord
//
//  Channels open in tabs, as pages in a browser: picking a channel anywhere
//  opens it in the current tab, "Open in New Tab" adds one. On the Mac and
//  iPad the tabs are a strip above the chat, on iPhone a switcher from the
//  chat's toolbar.
//

import AicordKit
import SwiftUI

// MARK: - Title and state of a tab

/// What a tab shows: the channel's name, its server, and whether it has news.
@MainActor
struct ChannelTabInfo {
  var title: String
  var subtitle: String
  var isDM: Bool
  var unread: Bool
  var mentions: Int

  init(_ tab: AicordAppState.ChannelTab, gw: GatewayStore) {
    if let guildId = tab.guild {
      let guild = gw.user.guilds[guildId]
      let channel =
        gw.existingGuildStore(for: guildId)?.channels[tab.channel]
        ?? guild?.channels?.first { $0.id == tab.channel }
      title = "#" + (channel?.name ?? String(localized: "channel"))
      subtitle = guild?.name ?? ""
      isDM = false
      unread =
        gw.readStates.isUnread(channelId: tab.channel, lastMessageId: channel?.last_message_id)
    } else {
      let channel = gw.user.privateChannels[tab.channel]
      title = channel.map(SystemIntegration.directMessageName) ?? String(localized: "Conversation")
      if title.isEmpty { title = String(localized: "Conversation") }
      subtitle = String(localized: "Direct Messages")
      isDM = true
      unread =
        gw.readStates.isUnread(channelId: tab.channel, lastMessageId: channel?.last_message_id)
    }
    mentions = gw.readStates.mentionCount(channelId: tab.channel)
  }
}

// MARK: - Menu item

/// "Open in New Tab" for a channel's or conversation's context menu.
struct OpenInNewTabButton: View {
  @Environment(\.appState) var appState
  let guild: GuildSnowflake?
  let channel: ChannelSnowflake

  var body: some View {
    Button("Open in New Tab", systemImage: "plus.square.on.square") {
      appState.openInNewTab(guild: guild, channel: channel)
    }
  }
}

// MARK: - Strip (Mac, iPad)

/// The tabs above the chat, shown once there are two or more.
struct ChannelTabStrip: View {
  @Environment(\.gateway) var gw
  @Environment(\.appState) var appState

  var body: some View {
    if appState.tabs.count > 1 {
      HStack(spacing: 4) {
        ScrollView(.horizontal) {
          HStack(spacing: 4) {
            ForEach(appState.tabs) { tab in
              ChannelTabItem(
                tab: tab, info: ChannelTabInfo(tab, gw: gw),
                isActive: tab.id == appState.activeTabID)
            }
          }
          .padding(.horizontal, 8)
        }
        .scrollIndicators(.never)

        Button {
          appState.duplicateCurrentTab()
        } label: {
          Image(systemName: "plus")
            .frame(width: 24, height: 24)
            .contentShape(.rect)
        }
        .buttonStyle(.borderless)
        .help("New Tab (⌘T)")
        .padding(.trailing, 8)
      }
      .padding(.vertical, 5)
      .background(.bar)
      .overlay(alignment: .bottom) { Divider() }
    }
  }
}

private struct ChannelTabItem: View {
  @Environment(\.appState) var appState
  let tab: AicordAppState.ChannelTab
  let info: ChannelTabInfo
  let isActive: Bool
  @State private var hovering = false

  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: info.isDM ? "person.crop.circle" : "number")
        .foregroundStyle(.secondary)
        .imageScale(.small)
      Text(info.isDM ? info.title : String(info.title.dropFirst()))
        .lineLimit(1)
        .fontWeight(info.unread && !isActive ? .semibold : .regular)
      if info.mentions > 0 {
        Text(info.mentions, format: .number)
          .font(.caption2.bold())
          .foregroundStyle(.white)
          .padding(.horizontal, 5)
          .padding(.vertical, 1)
          .background(.red, in: .capsule)
      }
      Button {
        appState.close(tab)
      } label: {
        Image(systemName: "xmark")
          .imageScale(.small)
          .fontWeight(.semibold)
          .frame(width: 14, height: 14)
      }
      .buttonStyle(.borderless)
      .opacity(hovering || isActive ? 1 : 0)
      .help("Close Tab")
    }
    .font(.callout)
    .padding(.leading, 10)
    .padding(.trailing, 6)
    .frame(minWidth: 90, maxWidth: 200, minHeight: 26, alignment: .leading)
    .background {
      RoundedRectangle(cornerRadius: 7)
        .fill(
          isActive
            ? AnyShapeStyle(.selection.opacity(0.25))
            : AnyShapeStyle(.quaternary.opacity(hovering ? 1 : 0.5)))
    }
    .contentShape(.rect(cornerRadius: 7))
    .onTapGesture { appState.activate(tab) }
    .onHover { hovering = $0 }
    .help(info.subtitle.isEmpty ? info.title : "\(info.title) · \(info.subtitle)")
    .contextMenu {
      Button("Close Tab") { appState.close(tab) }
      Button("Close Other Tabs") { appState.closeOtherTabs(than: tab) }
    }
  }
}

// MARK: - iPhone switcher

#if os(iOS)
  /// The chat toolbar's tab button: the number of tabs, a tap opens the switcher.
  struct PhoneTabsButton: View {
    @Environment(\.appState) var appState
    @Environment(\.theme) var theme
    @State private var showing = false

    var body: some View {
      Button {
        showing = true
      } label: {
        let count = max(appState.tabs.count, 1)
        Image(systemName: count <= 50 ? "\(count).square" : "square.on.square")
          .accessibilityLabel(Text("Tabs: \(count)"))
      }
      .tint(theme.common.tertiaryButton)
      .sheet(isPresented: $showing) {
        PhoneTabsSheet()
          .presentationDetents([.medium, .large])
      }
    }
  }

  /// The open tabs as a list, like Safari's tab overview: tap one to switch,
  /// swipe to close, "New Tab" to pick a channel for a new one.
  struct PhoneTabsSheet: View {
    @Environment(\.gateway) var gw
    @Environment(\.appState) var appState
    @Environment(\.dismiss) var dismiss

    var body: some View {
      NavigationStack {
        List {
          ForEach(shownTabs) { tab in
            let info = ChannelTabInfo(tab, gw: gw)
            let active = tab.id == appState.activeTabID || appState.tabs.isEmpty
            Button {
              if appState.tabs.isEmpty { return dismiss() }
              appState.activate(tab)
              dismiss()
            } label: {
              HStack(spacing: 12) {
                Image(systemName: info.isDM ? "person.crop.circle" : "number")
                  .font(.title3)
                  .foregroundStyle(.secondary)
                  .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                  Text(info.isDM ? info.title : String(info.title.dropFirst()))
                    .fontWeight(info.unread && !active ? .semibold : .regular)
                    .foregroundStyle(.primary)
                  if !info.subtitle.isEmpty {
                    Text(info.subtitle)
                      .font(.caption)
                      .foregroundStyle(.secondary)
                  }
                }
                Spacer()
                if info.mentions > 0 {
                  Text(info.mentions, format: .number)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(.red, in: .capsule)
                }
                if active {
                  Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
                }
              }
            }
            .buttonStyle(.plain)
            .swipeActions {
              if !appState.tabs.isEmpty {
                Button("Close", role: .destructive) { appState.close(tab) }
              }
            }
          }
        }
        .navigationTitle("Tabs")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .topBarLeading) {
            Button("New Tab", systemImage: "plus") {
              // a new tab starts as the current channel; going back to the
              // channel list then picks what the new tab shows
              appState.duplicateCurrentTab()
              dismiss()
              withAnimation { appState.chatOpen = false }
            }
          }
          ToolbarItem(placement: .confirmationAction) {
            Button("Done") { dismiss() }
          }
        }
      }
    }

    /// The tabs; with none yet, the open channel as the only one.
    private var shownTabs: [AicordAppState.ChannelTab] {
      if !appState.tabs.isEmpty { return appState.tabs }
      guard let channel = appState.selectedChannel else { return [] }
      return [.init(id: UUID(), guild: appState.selectedGuild, channel: channel)]
    }
  }
#endif
