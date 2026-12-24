//
//  ServerList.swift
//  Aicord
//

import AicordKit
import SwiftUI

/// One place in the server list: a server, or a folder of them.
enum ServerListEntry: Identifiable {
  typealias Folder = DiscordProtos_DiscordUsers_V1_PreloadedUserSettings.GuildFolder

  case guild(Guild)
  case folder(Folder, [Guild])

  var id: String {
    switch self {
    case .guild(let guild): "guild-\(guild.id.rawValue)"
    case .folder(let folder, _): "folder-\(folder.id.value)"
    }
  }

  /// Every server the entry stands for.
  var guilds: [Guild] {
    switch self {
    case .guild(let guild): [guild]
    case .folder(_, let guilds): guilds
    }
  }
}

extension GatewayStore {
  /// The servers in the order the server bar shows them: the ones pinned in Aicord first,
  /// then servers no folder lists (newest first), then the account's folders and servers.
  var serverListEntries: [ServerListEntry] {
    var entries: [ServerListEntry] = []
    let folders = settings.userSettings.guildFolders.folders

    // servers pinned in Aicord, taken out of their place below
    let pinned = PinnedPlacesStore.shared.guilds
    entries += pinned.compactMap { user.guilds[$0] }.map(ServerListEntry.guild)

    entries += unlistedGuildIDs(pinned: pinned).compactMap { user.guilds[$0] }.map(
      ServerListEntry.guild)

    for folder in folders {
      if folder.hasID == false {
        // anon folder, should have only one guild id
        if let guildIDString = folder.guildIds.first?.description,
          let guild = user.guilds[GuildSnowflake(guildIDString)],
          !pinned.contains(guild.id)
        {
          entries.append(.guild(guild))
        }
      } else {
        let guilds = folder.guildIds.compactMap { guildID -> Guild? in
          let guildID = GuildSnowflake(guildID.description)
          return pinned.contains(guildID) ? nil : user.guilds[guildID]
        }
        if !guilds.isEmpty {
          entries.append(.folder(folder, guilds))
        }
      }
    }
    return entries
  }

  /// Servers no folder lists, newest first.
  /// The account's folders can sometimes not cover all servers, for instance when the
  /// user never reordered them. Reordering writes the folders and so lists them all.
  func unlistedGuildIDs(pinned: [GuildSnowflake]) -> [GuildSnowflake] {
    guard let userID = user.currentUser?.id else { return [] }
    let folders = settings.userSettings.guildFolders.folders
    return user.guilds.values.filter { guild in
      !pinned.contains(guild.id)
        && !folders.contains { folder in
          folder.guildIds.contains(where: { $0.description == guild.id.rawValue })
        }
    }.sorted { a, b in
      let aMember = user.guilds[a.id]?.members?.first(where: { $0.user?.id == userID })
      let bMember = user.guilds[b.id]?.members?.first(where: { $0.user?.id == userID })
      return (bMember?.joined_at ?? .init(date: .now))
        < (aMember?.joined_at ?? .init(date: .now))
    }.map(\.id)
  }

  /// The name a folder goes by, as in Discord: its own, or the names of its first servers.
  func serverFolderTitle(_ folder: ServerListEntry.Folder) -> String {
    if folder.hasName, !folder.name.value.isEmpty { return folder.name.value }
    let names = folder.guildIds.compactMap { user.guilds[GuildSnowflake(String($0))]?.name }
    guard !names.isEmpty else { return String(localized: "Folder") }
    let shown = names.prefix(3).joined(separator: ", ")
    return names.count > 3 ? shown + "…" : shown
  }
}
