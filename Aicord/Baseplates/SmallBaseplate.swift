//
//  SmallBaseplate.swift
//  PaiCord
//
// Created by Lakhan Lothiyi on 31/08/2025.
// Copyright © 2025 Lakhan Lothiyi.
//

import AicordKit
import SwiftUI

@available(macOS, unavailable)
struct SmallBaseplate: View {
  @Bindable var appState: AicordAppState
  @Environment(\.gateway) var gw
  @Environment(\.theme) var theme

  @State var currentGuildStore: GuildStore? = nil
  @State var currentChannelStore: ChannelStore? = nil

  @State private var currentTab: CurrentTab = .home
  /// The server Home showed last, so opening a DM from Messages doesn't empty Home.
  @State private var lastHomeGuild: GuildSnowflake? = nil
  var disableSlideover: Bool {
    self.currentTab == .settings || currentChannelStore == nil
  }

  var body: some View {
    SlideoverDoubleView(swap: $appState.chatOpen) {
      TabView(selection: $currentTab) {
        Tab("Home", systemImage: "house", value: CurrentTab.home) {
          NavigationStack {
            HomeView(guild: currentGuildStore)
              .frame(maxWidth: .infinity, maxHeight: .infinity)
              .background(theme.common.primaryBackground)
          }
        }
        Tab("Messages", systemImage: "bubble.left.and.bubble.right", value: CurrentTab.messages) {
          MessagesView()
            .tint(nil)
        }
        .badge(messagesBadge)
        Tab("Search", systemImage: "magnifyingglass", value: CurrentTab.search) {
          SearchView(
            onOpen: { withAnimation { appState.chatOpen = true } },
            // a server has no chat to slide in until a channel is picked
            onOpenServer: { currentTab = .home }
          )
          .tint(nil)
        }
        Tab("Settings", systemImage: "gearshape", value: CurrentTab.settings) {
          SettingsView(initialTab: nil, showsDoneButton: false)
            .tint(nil)
        }
      }
      .tint(theme.common.tertiaryButton)
      .modifier(VoiceCallAccessoryModifier(isInCall: gw.voice.call != nil))
      .environment(\.guildStore, currentGuildStore)
      .environment(\.channelStore, currentChannelStore)
    } secondary: {
      NavigationStack {
        if let currentChannelStore {
          ChannelContentView(vm: currentChannelStore)
            .id(currentChannelStore.channelId)  // force view update
            .environment(\.guildStore, currentGuildStore)
            .environment(\.channelStore, currentChannelStore)
            #if os(iOS)
              .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                  Button {
                    withAnimation {
                      appState.chatOpen.toggle()
                    }
                  } label: {
                    Image(systemName: "arrow.left")
                  }
                  .tint(theme.common.tertiaryButton)
                }
                ToolbarItem(placement: .topBarLeading) {
                  PhoneTabsButton()
                }
              }
            #endif
        } else {
          // never shown: the slideover stays shut until a channel is picked
          Color.clear
        }
      }
    }
    .slideoverDisabled(disableSlideover)
    .onChange(of: currentTab) { _, _ in showServerOnHome() }
    .onChange(of: appState.openedFromNotification) {
      // the chat can't slide over Settings
      if currentTab == .settings {
        currentTab = appState.selectedGuild == nil ? .messages : .home
      }
    }
    .onAppear { showServerOnHome() }
    .task(id: appState.selectedGuild) {
      if let selected = appState.selectedGuild { lastHomeGuild = selected }
      if let selected = appState.selectedGuild {
        self.currentGuildStore = gw.getGuildStore(for: selected)
      } else {
        self.currentGuildStore = nil
      }
    }
    .task(id: appState.selectedChannel) {
      if let selected = appState.selectedChannel {
        // the server comes from the selection, not `currentGuildStore`: the
        // two tasks run in either order, and switching tabs changes both
        let guild = appState.selectedGuild.map { gw.getGuildStore(for: $0) }
        self.currentChannelStore = gw.getChannelStore(for: selected, from: guild)
      } else {
        self.currentChannelStore = nil
      }
    }
  }

  /// Unread direct messages, like Discord's own badge. Server mentions are counted
  /// per channel and can pile up into thousands, so they stay in the Mentions list.
  var messagesBadge: Int {
    // requests and spam have their own folders and don't add to the badge
    gw.user.privateChannels.values
      .filter { !$0.isPendingMessageRequest && !$0.isSpam }
      .reduce(0) { total, channel in
        total + gw.readStates.mentionCount(channelId: channel.id)
      }
  }

  /// Home lists servers only; with no server chosen it falls back to the last one.
  func showServerOnHome() {
    guard currentTab == .home, appState.selectedGuild == nil else { return }
    let fallback = gw.user.guilds.values.min {
      $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
    }?.id
    if let guild = lastHomeGuild ?? fallback {
      // Home showing a server isn't picking one: a conversation's tab stays
      appState.withoutTabSync { appState.selectedGuild = guild }
    }
  }

  enum CurrentTab {
    case home, messages, search, settings
  }
}
