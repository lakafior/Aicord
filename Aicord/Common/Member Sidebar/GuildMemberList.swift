//
//  GuildMemberList.swift
//  Aicord
//
//  Created by Lakhan Lothiyi on 03/02/2026.
//  Copyright © 2026 Lakhan Lothiyi.
//

import AicordKit
import SwiftUI

extension MemberSidebarView {
  struct GuildMemberList: View {
    var guildStore: GuildStore
    var channelStore: ChannelStore
    var accumulator: ChannelStore.MemberListAccumulator

    /// The block of 100 rows that last scrolled into view. Only the block is
    /// kept, so scrolling within one doesn't refresh the whole list.
    @State var upperBound: Int? = nil

    var scrollPairs: [IntPair] {
      var pairs: [(Int, Int)] = [(0, 99)]
      guard let upperBound else {
        return pairs.map(IntPair.init)
      }
      let maxIndex = accumulator.rowCount - 1
      guard maxIndex >= 100 else {
        return pairs.map(IntPair.init)
      }
      let currentBlock = upperBound
      let maxBlock = maxIndex / 100
      let clampedBlock = min(currentBlock, maxBlock)
      var blocks: [Int] = []
      for i in stride(
        from: clampedBlock,
        through: max(clampedBlock - 1, 1),
        by: -1
      ) {
        blocks.append(i)
      }
      for block in blocks {
        let start = block * 100
        pairs.insert((start, start + 99), at: 1)
      }
      let mapped = pairs.map(IntPair.init)
      return mapped.count <= 3 ? mapped : [.init(0, 99)]
    }

    /// Each role group with the rows of its members; row indices count the group
    /// headings too, as the gateway does.
    var sections: [(id: RoleSnowflake, header: Int, members: Range<Int>)] {
      var offset = 0
      return accumulator.groups.map { id, group in
        defer { offset += 1 + group.count }
        return (id, offset, (offset + 1)..<(offset + 1 + group.count))
      }
    }

    var body: some View {
      list
        .task(id: scrollPairs) {
          do {
            try await Task.sleep(for: .milliseconds(300))
          } catch {
            return
          }
          await channelStore.requestMemberListRange(scrollPairs)
        }
    }

    #if os(macOS)
      /// A lazy stack, not a `List`: AppKit's outline view behind a sidebar list
      /// walks every row on each update (to expand sections and to pick its
      /// indentation), which froze the app for seconds on servers with tens of
      /// thousands of members. The stack builds only the rows on screen.
      private var list: some View {
        let headers = Dictionary(
          uniqueKeysWithValues: sections.map { ($0.header, $0.id) }
        )
        return ScrollView {
          LazyVStack(alignment: .leading, spacing: 2) {
            ForEach(0..<accumulator.rowCount, id: \.self) { itemIndex in
              if let groupID = headers[itemIndex] {
                GroupHeaderCell(groupID: groupID, guildStore: guildStore)
                  .environment(\.memberListAccumulator, accumulator)
                  .font(.subheadline.weight(.semibold))
                  .foregroundStyle(.secondary)
                  .padding(.top, itemIndex == 0 ? 4 : 12)
                  .padding(.bottom, 2)
              } else {
                memberRow(itemIndex)
              }
            }
          }
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
        }
      }
    #else
      private var list: some View {
        List {
          ForEach(sections, id: \.id) { section in
            Section {
              ForEach(section.members, id: \.self) { itemIndex in
                memberRow(itemIndex)
              }
            } header: {
              GroupHeaderCell(groupID: section.id, guildStore: guildStore)
                .environment(\.memberListAccumulator, accumulator)
            }
          }
        }
        .channelListStyle()
      }
    #endif

    private func memberRow(_ itemIndex: Int) -> some View {
      MemberListCell(
        index: itemIndex,
        accumulator: accumulator,
        guildStore: guildStore
      )
      #if os(macOS)
        // one height for every row, loaded or not, so the list can
        // place rows without measuring them
        .frame(height: 32)
      #endif
      .environment(\.memberListItemIndex, itemIndex)
      .environment(\.memberListAccumulator, accumulator)
      // rows load as they scroll in; the last block seen picks the ranges to ask for
      .onAppear {
        if upperBound != itemIndex / 100 { upperBound = itemIndex / 100 }
      }
      .channelListRow()
    }
  }

  private struct MemberListCell: View {
    let index: Int
    let accumulator: ChannelStore.MemberListAccumulator
    let guildStore: GuildStore

    var body: some View {
      // looked up here, not in the list: a changed row then refreshes only itself
      let row = accumulator.row(at: index)
      switch row?.value {
      case .member(let member):
        if let user = member.user {
          MemberRowView(member: member.toPartialMember(), user: user)
        }
      default:
        // not loaded yet: an empty row of the same height, so the scroll bar stays put
        Color.clear
          .frame(height: 32)
          .accessibilityHidden(true)
      }
    }
  }

  private struct GroupHeaderCell: View {
    let groupID: RoleSnowflake
    @Environment(\.memberListAccumulator) var accumulator: ChannelStore.MemberListAccumulator!
    let guildStore: GuildStore

    var body: some View {
      if let group = accumulator.groups[groupID] {
        let text: Text = {
          if let role = guildStore.role(groupID) {
            return Text(verbatim: "\(role.name) — \(group.count)")
          } else {
            let name: String = groupID.rawValue.capitalized
            return Text(verbatim: "\(name) — \(group.count)")
          }
        }()

        text
          .lineLimit(1)
      } else {
        // idk man
        Text(verbatim: "\(groupID.rawValue)")
      }
    }
  }
}

extension EnvironmentValues {
  @Entry var memberListItemIndex: Int?
  @Entry var memberListAccumulator: ChannelStore.MemberListAccumulator?
}
