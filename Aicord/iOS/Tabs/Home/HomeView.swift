//
//  HomeView.swift
//  PaiCord
//
// Created by Lakhan Lothiyi on 31/08/2025.
// Copyright © 2025 Lakhan Lothiyi.
//

import SwiftUI

/// Discord iOS Home View: the server picker (a column of servers at the side, or the server's name
/// above the channels) and the selected server's channels.
struct HomeView: View {
  @Environment(\.gateway) var gw
  @Environment(\.appState) var appState

  var guild: GuildStore?

  var body: some View {
    #if os(iOS)
      ServerNavigation(showsTopHeader: true) { channels }
        .padding(.top, 4)
    #else
      HStack(spacing: 0) {
        GuildScrollBar()
          .scrollIndicators(.hidden)
          .frame(width: 65)
        channels
      }
      .padding(.top, 4)
    #endif
  }

  @ViewBuilder
  private var channels: some View {
    if let guild {
      GuildView(guild: guild)
    } else {
      DMsView()
    }
  }
}
