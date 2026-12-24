//
//  ServerFolderLayout.swift
//  Aicord
//

import Foundation

/// The account's server folders as plain values, with the edits the server list offers.
/// A server alone in the list is an item without an `id`, as Discord stores it.
/// The edits are pure, so they can be tried without an account.
struct ServerFolderLayout: Equatable {
  struct Item: Equatable {
    /// Discord's folder id; `nil` for a server that is in no folder.
    var id: Int64?
    var name: String?
    var color: UInt64?
    var guilds: [UInt64]

    var isFolder: Bool { id != nil }

    static func single(_ guild: UInt64) -> Item {
      Item(id: nil, name: nil, color: nil, guilds: [guild])
    }
  }

  var items: [Item]

  /// The layout as the server list shows it: servers no folder lists come first, newest
  /// first (`unlisted`), then the account's own order. Writing this layout back leaves
  /// every server where it is on screen.
  init(listed: [Item], unlisted: [UInt64] = []) {
    items = unlisted.map(Item.single) + listed
  }

  func folder(_ id: Int64) -> Item? {
    items.first { $0.id == id }
  }

  /// The folder that holds the server, if any.
  func folder(containing guild: UInt64) -> Item? {
    items.first { $0.isFolder && $0.guilds.contains(guild) }
  }

  // MARK: - Edits

  /// Puts the server into the folder, at its end. It leaves the folder it was in.
  mutating func add(_ guild: UInt64, toFolder id: Int64) {
    guard folder(id) != nil else { return }
    removeEverywhere([guild], keepingFolder: id)
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    if !items[index].guilds.contains(guild) { items[index].guilds.append(guild) }
  }

  /// Takes the server out of its folder; it stays in the list right after the folder.
  mutating func remove(_ guild: UInt64) {
    guard let index = items.firstIndex(where: { $0.isFolder && $0.guilds.contains(guild) })
    else { return }
    items[index].guilds.removeAll { $0 == guild }
    if items[index].guilds.isEmpty {
      // the folder held only this server
      items[index] = .single(guild)
    } else {
      items.insert(.single(guild), at: index + 1)
    }
  }

  /// Turns the folder back into its servers, in place and in order.
  mutating func dissolve(_ id: Int64) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    let guilds = items[index].guilds.map(Item.single)
    items.replaceSubrange(index...index, with: guilds)
  }

  /// A new folder where `anchor` is, holding `guilds` (the anchor first). Servers that
  /// were in other folders leave them.
  mutating func makeFolder(
    id: Int64, name: String?, color: UInt64?, guilds: [UInt64], anchor: UInt64? = nil
  ) {
    let members = guilds.reduce(into: [UInt64]()) { if !$0.contains($1) { $0.append($1) } }
    guard !members.isEmpty else { return }
    let spot = anchor ?? members[0]
    // the place the new folder takes: the anchor's, or where the first server was
    removeEverywhere(members.filter { $0 != spot }, keepingFolder: nil)
    let folder = Item(id: id, name: Self.clean(name), color: color, guilds: members)
    if let index = items.firstIndex(where: { $0.guilds.contains(spot) }) {
      if items[index].isFolder {
        // the anchor sits in a folder: the new one follows it, the anchor moves over
        items[index].guilds.removeAll { $0 == spot }
        if items[index].guilds.isEmpty {
          items[index] = folder
        } else {
          items.insert(folder, at: index + 1)
        }
      } else {
        items[index] = folder
      }
    } else {
      items.append(folder)
    }
  }

  /// Changes a folder's name and color.
  mutating func update(_ id: Int64, name: String?, color: UInt64?) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    items[index].name = Self.clean(name)
    items[index].color = color
  }

  /// A server dropped on another: on one in a folder it joins that folder, otherwise
  /// the two make a new folder.
  mutating func drop(_ guild: UInt64, onto target: UInt64, newFolderID: Int64) {
    guard guild != target else { return }
    if let folder = folder(containing: target), let id = folder.id {
      add(guild, toFolder: id)
    } else {
      makeFolder(id: newFolderID, name: nil, color: nil, guilds: [target, guild], anchor: target)
    }
  }

  // MARK: - Helpers

  /// Takes the servers out of every folder and single place, except `id`'s folder.
  /// Folders that end up empty go away.
  private mutating func removeEverywhere(_ guilds: [UInt64], keepingFolder id: Int64?) {
    for index in items.indices where id == nil || items[index].id != id {
      items[index].guilds.removeAll { guilds.contains($0) }
    }
    items.removeAll { $0.guilds.isEmpty }
  }

  private static func clean(_ name: String?) -> String? {
    guard let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty
    else { return nil }
    return trimmed
  }
}
