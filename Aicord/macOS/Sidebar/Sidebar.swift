//
//  Sidebar.swift
//  Aicord
//
//  Created by Lakhan Lothiyi on 15/09/2025.
//  Copyright © 2025 Lakhan Lothiyi.
//

import SwiftUI

struct SidebarView: View {
  @Environment(\.gateway) var gw
  @Environment(\.appState) var appState

  @Binding var currentGuildStore: GuildStore?

  var body: some View {
    #if os(iOS)
      // the iPad sidebar: the server picker the user chose, the name in top style
      // sits in the toolbar
      ServerNavigation(showsTopHeader: false) { channels }
    #else
      HStack(spacing: 0) {
        guildScroller
          // a narrow column of small icons, like a Mac source list's
          .frame(width: GuildButton.railWidth)
        channels
      }
    #endif
  }

  @ViewBuilder
  private var channels: some View {
    if let guild = currentGuildStore {
      GuildView(guild: guild)
    } else {
      DMsView()
    }
  }

  @ViewBuilder
  var guildScroller: some View {
    GuildScrollBar()
      .scrollIndicators(.never)
  }
}
