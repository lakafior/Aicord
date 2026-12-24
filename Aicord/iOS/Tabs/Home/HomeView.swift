//
//  HomeView.swift
//  PaiCord
//
// Created by Lakhan Lothiyi on 31/08/2025.
// Copyright © 2025 Lakhan Lothiyi.
//

import SwiftUI

/// Discord iOS Home View, the left side is a list of servers, with the right being the selected server's channels etc.
/// The left side should be 1/5th of the width of both scroll views
struct HomeView: View {
  @Environment(\.gateway) var gw
  @Environment(\.appState) var appState

  var guild: GuildStore?

  var body: some View {
    #if os(iOS)
      ServerNavigation { channels }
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
