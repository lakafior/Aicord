//
//  GuildScrollBar.swift
//  Aicord
//
//  Created by Lakhan Lothiyi on 23/09/2025.
//  Copyright © 2025 Lakhan Lothiyi.
//

import AicordKit
import SwiftUI

struct GuildScrollBar: View {
  @Environment(\.gateway) var gw
  @Environment(\.userInterfaceIdiom) var idiom
  @State private var showsCreateServer = false

  var body: some View {
    #if os(iOS)
      // plain scroll view so the list keeps scrolling under the glass tab bar
      ScrollView { guildList }
        .scrollEdgeEffectStyle(.soft, for: .vertical)
    #else
      // the profile bar has no background of its own; the soft scroll edge leaves the
      // icons showing under it, so the fade stays on Mac
      ScrollFadeMask { guildList }
    #endif
  }

  private var guildList: some View {
    LazyVStack {
      // on iPhone direct messages have their own tab
      if idiom != .phone {
        GuildButton(guild: nil)  // becomes dms "guild"

        Divider()
          .padding(.horizontal, 8)
      }

      ForEach(gw.serverListEntries) { entry in
        switch entry {
        case .guild(let guild):
          GuildButton(guild: guild)
        case .folder(let folder, let guilds):
          GuildButton(folder: folder, guilds: guilds)
        }
      }

      Button {
        showsCreateServer = true
      } label: {
        Image(systemName: "plus")
          .font(.title3.weight(.semibold))
          .foregroundStyle(.green)
          .frame(width: GuildButton.iconSize, height: GuildButton.iconSize)
          .background(.fill.tertiary, in: .circle)
      }
      .buttonStyle(.plain)
      .help(Text("Create a Server"))
      .accessibilityLabel(Text("Create a Server"))
      .padding(.top, 4)
    }
    .safeAreaPadding(.all, GuildButton.railPadding)
    .sheet(isPresented: $showsCreateServer) {
      CreateServerSheet()
    }
  }
}
