//
//  AicordAppState.swift
//  Aicord
//
//  Created by Lakhan Lothiyi on 18/09/2025.
//  Copyright © 2025 Lakhan Lothiyi.
//

import AicordKit
import SwiftUI

@MainActor
@Observable
final class AicordAppState {
  // each window gets its own app state
  static var instances: [UUID: AicordAppState] = [:]

  static var sharedEphemeral = AicordAppState()
  /// The main window's state, where notifications open channels. `instances`
  /// also holds the environment default and states SwiftUI made and dropped.
  static weak var main: AicordAppState?

  /// `remembersSelection: false` for a window that shouldn't change which
  /// server and channel the main window opens on next time.
  init(remembersSelection: Bool = true) {
    self.remembersSelection = remembersSelection
    Self.instances[id] = self

    loadPrevSelectedChannels()
    if let lastDM = self.rawPrevSelectedChannels[
      self.selectedGuild?.rawValue ?? "nil"
    ] {
      self.selectedChannel = ChannelSnowflake(lastDM)
    } else {
      self.selectedChannel = nil
    }
    if remembersSelection { loadTabs() }
  }
  deinit {
    let instanceId = id
    Task { @MainActor in
      Self.instances.removeValue(forKey: instanceId)
    }
  }

  let id = UUID()
  @ObservationIgnored let remembersSelection: Bool

  #if os(macOS)
    /// Every window has closed: their states go, and the next main window
    /// starts from the saved selection. `instances` holds them strongly, so
    /// without this they'd stay for good.
    static func releaseWindowStates() {
      main = nil
      instances = instances.filter { $0.value === sharedEphemeral }
    }
  #endif

  // MARK: - iOS Specific
  /// iPhone opens on Home; the chat slides over once a channel is picked.
  var chatOpen: Bool = false

  /// Bumped when a notification opens a channel, so the iPhone tabs leave Settings.
  var openedFromNotification = 0
  /// Counts requests to show the Messages tab on iPhone.
  var messagesTabRequests = 0

  // MARK: - General
  var showingQuickSwitcher: Bool = false

  // MARK: - Reaction Picker
  /// The message an emoji picker is currently open for, if any.
  var reactionPickerTarget: ReactionPickerTarget? = nil

  // MARK: - Invites
  /// An invite whose preview sheet is open: a tapped link, or one from Safari.
  var invitePreviewCode: String? = nil

  // MARK: - Forward
  /// The message the forward sheet is open for, if any.
  var forwardTarget: ForwardTarget? = nil

  // MARK: - Moderation
  /// A member a moderation sheet (timeout, kick, ban, roles) is open for.
  var moderationTarget: ModerationTarget? = nil

  // MARK: - Reminders
  /// A message the custom reminder time sheet is open for.
  var reminderTarget: MessageSnapshot? = nil

  // MARK: - Intelligence
  /// A message an Intelligence sheet is open for (Explain Context, Explain, replies).
  var messageIntelligenceTarget: MessageIntelligenceTarget? = nil
  /// A reply whose whole thread the Show Thread sheet is open for.
  var replyThreadTarget: ReplyThreadTarget? = nil

  // MARK: - Jump to Message
  /// A message the chat should scroll to and highlight once its channel is open,
  /// from Search or a forwarded message's source.
  var pendingJump: MessageJump? = nil

  struct MessageJump: Equatable {
    let id = UUID()
    let channelID: ChannelSnowflake
    let messageID: MessageSnowflake
  }

  /// Opens a channel and scrolls to one of its messages.
  func open(
    guild: GuildSnowflake?, channel: ChannelSnowflake, message: MessageSnowflake
  ) {
    pendingJump = MessageJump(channelID: channel, messageID: message)
    if selectedGuild != guild { selectedGuild = guild }
    selectedChannel = channel
    chatOpen = true
  }

  // MARK: - Attachment Viewer
  var showingAttachmentViewer: Bool = false
  var attachmentViewerAttachments: [DiscordMedia] = []
  var attachmentViewerIndex: Int? = nil
  var attachmentViewerContextMessage: DiscordChannel.PartialMessage? = nil

  // MARK: - Selected Guild & Channel Persistence

  private let storageKey = "AppState.PrevSelectedChannels"
  var suppressChannelSave = false

  private var _selectedGuild: GuildSnowflake? = nil {
    didSet {
      guard remembersSelection else { return }
      UserDefaults.standard.set(
        _selectedGuild?.rawValue,
        forKey: "AppState.PrevSelectedGuild"
      )
    }
  }
  var selectedGuild: GuildSnowflake? {
    get { _selectedGuild }
    set {
      let newGuildKey = newValue?.rawValue ?? "nil"

      suppressChannelSave = true
      defer { suppressChannelSave = false }

      let lastChannel = rawPrevSelectedChannels[newGuildKey]
      if let lastChannel {
        selectedChannel = ChannelSnowflake(lastChannel)
      } else {
        selectedChannel = nil
      }

      _selectedGuild = newValue
      syncActiveTab()
    }
  }

  var selectedChannel: ChannelSnowflake? {
    didSet {
      syncActiveTab()
      guard !suppressChannelSave, remembersSelection else { return }
      let key = selectedGuild?.rawValue ?? "nil"
      if let channel = selectedChannel {
        rawPrevSelectedChannels[key] = channel.rawValue
      } else {
        rawPrevSelectedChannels.removeValue(forKey: key)
      }
      savePrevSelectedChannels()
    }
  }

  // persistent mapping as [String: String] where key == guild.rawValue or "nil"
  @ObservationIgnored
  private var rawPrevSelectedChannels: [String: String] = [:]

  func resetStore() {
    tabs = []
    activeTabID = nil
    saveTabs()
    selectedGuild = nil
    selectedChannel = nil
    rawPrevSelectedChannels = [:]
    UserDefaults.standard.removeObject(
      forKey: "AppState.PrevSelectedGuild"
    )
    savePrevSelectedChannels()
  }

  // MARK: - Persistence Helpers

  func loadPrevGuild() {
    let guildIdString = UserDefaults.standard.string(
      forKey: "AppState.PrevSelectedGuild"
    )
    guard let guildIdString else { return }
    let guildId = GuildSnowflake(guildIdString)
    guard GatewayStore.shared.user.guilds.keys.contains(guildId) else { return }
    self.selectedGuild = GuildSnowflake(guildId)
  }

  private func loadPrevSelectedChannels() {
    let defaults = UserDefaults.standard

    if let data = defaults.data(forKey: storageKey) {
      if let obj = try? JSONSerialization.jsonObject(with: data),
        let dict = obj as? [String: String]
      {
        rawPrevSelectedChannels = dict
        return
      }
    }

    rawPrevSelectedChannels = [:]
  }

  private func savePrevSelectedChannels() {
    let json = rawPrevSelectedChannels
    if let data = try? JSONSerialization.data(withJSONObject: json) {
      UserDefaults.standard.set(data, forKey: storageKey)
    } else {
      // fallback: write dictionary directly
      UserDefaults.standard.set(json, forKey: storageKey)
    }
  }

  // MARK: - Tabs

  /// A channel open in a tab, like a page in a browser tab.
  struct ChannelTab: Identifiable, Hashable {
    let id: UUID
    var guild: GuildSnowflake?
    var channel: ChannelSnowflake
  }

  /// The open tabs, in order. Empty until a second tab is opened, and emptied
  /// again when only one is left: one tab is just the window.
  private(set) var tabs: [ChannelTab] = []
  /// The tab that picking a channel anywhere (sidebar, Quick Switcher, a link,
  /// a notification) opens it in.
  private(set) var activeTabID: UUID?

  var activeTab: ChannelTab? { tabs.first { $0.id == activeTabID } }

  @ObservationIgnored private var suppressTabSync = false

  /// Changes the selection without the active tab following, for a server the
  /// app shows on its own (iPhone Home falling back to a server), not one the
  /// person picked.
  func withoutTabSync(_ change: () -> Void) {
    suppressTabSync = true
    defer { suppressTabSync = false }
    change()
  }

  /// The active tab follows the selection, so a channel picked anywhere opens
  /// in the current tab, as a link does in a browser.
  private func syncActiveTab() {
    guard !suppressTabSync, let index = tabs.firstIndex(where: { $0.id == activeTabID }),
      let channel = selectedChannel
    else { return }
    let guild = _selectedGuild
    guard tabs[index].channel != channel || tabs[index].guild != guild else { return }
    tabs[index].channel = channel
    tabs[index].guild = guild
    saveTabs()
  }

  /// Opens a channel in a new tab after the current one and switches to it.
  /// The first time, the channel already open becomes the first tab.
  func openInNewTab(guild: GuildSnowflake?, channel: ChannelSnowflake) {
    if tabs.isEmpty, let current = selectedChannel {
      let first = ChannelTab(id: UUID(), guild: _selectedGuild, channel: current)
      tabs = [first]
      activeTabID = first.id
    }
    let tab = ChannelTab(id: UUID(), guild: guild, channel: channel)
    let after = tabs.firstIndex { $0.id == activeTabID }.map { $0 + 1 } ?? tabs.endIndex
    tabs.insert(tab, at: after)
    activate(tab)
  }

  /// A new tab with the channel that is open now, as ⌘T in a browser.
  func duplicateCurrentTab() {
    guard let channel = selectedChannel else { return }
    openInNewTab(guild: _selectedGuild, channel: channel)
  }

  /// Shows a tab's channel. Goes round the server setter, which would open
  /// the server's last channel instead of the tab's.
  func activate(_ tab: ChannelTab) {
    activeTabID = tab.id
    if _selectedGuild != tab.guild {
      suppressChannelSave = true
      _selectedGuild = tab.guild
      suppressChannelSave = false
    }
    selectedChannel = tab.channel
    chatOpen = true
    saveTabs()
  }

  /// The tab `step` places from the active one, wrapping round.
  func activateTab(step: Int) {
    guard tabs.count > 1, let index = tabs.firstIndex(where: { $0.id == activeTabID })
    else { return }
    let next = ((index + step) % tabs.count + tabs.count) % tabs.count
    activate(tabs[next])
  }

  func close(_ tab: ChannelTab) {
    // by id: the tab may have moved to another channel since it was passed
    guard let index = tabs.firstIndex(where: { $0.id == tab.id }) else { return }
    let wasActive = tab.id == activeTabID
    tabs.remove(at: index)
    if tabs.count <= 1 {
      // the one left stays open, without a tab bar
      if wasActive, let last = tabs.first { activate(last) }
      tabs = []
      activeTabID = nil
    } else if wasActive {
      activate(tabs[min(index, tabs.count - 1)])
    }
    saveTabs()
  }

  func closeOtherTabs(than tab: ChannelTab) {
    if tab.id != activeTabID { activate(tab) }
    tabs = []
    activeTabID = nil
    saveTabs()
  }

  /// Drops the matching tabs in every window, for a server left or a
  /// conversation closed. Only from those events: at launch the server and
  /// conversation lists fill gradually, so checking against them would drop
  /// tabs that are fine.
  static func dropTabs(where gone: (ChannelTab) -> Bool) {
    for state in instances.values where !state.tabs.isEmpty {
      state.pruneTabs { !gone($0) }
    }
  }

  /// Drops tabs whose channel is gone (a server left, a channel deleted).
  func pruneTabs(keeping exists: (ChannelTab) -> Bool) {
    let kept = tabs.filter(exists)
    guard kept.count != tabs.count else { return }
    let active = activeTab
    if kept.count <= 1 {
      if let last = kept.first, active.map(exists) != true { activate(last) }
      tabs = []
      activeTabID = nil
    } else {
      tabs = kept
      if let active, !exists(active), let first = kept.first { activate(first) }
    }
    saveTabs()
  }

  private let tabsKey = "AppState.ChannelTabs"

  private func saveTabs() {
    guard remembersSelection else { return }
    let stored = tabs.map { tab in
      [
        "id": tab.id.uuidString, "guild": tab.guild?.rawValue ?? "",
        "channel": tab.channel.rawValue,
        "active": tab.id == activeTabID ? "1" : "",
      ]
    }
    UserDefaults.standard.set(stored, forKey: tabsKey)
  }

  private func loadTabs() {
    guard let stored = UserDefaults.standard.array(forKey: tabsKey) as? [[String: String]]
    else { return }
    let loaded: [ChannelTab] = stored.compactMap { entry in
      guard let channel = entry["channel"], !channel.isEmpty else { return nil }
      let guild = entry["guild"].flatMap { $0.isEmpty ? nil : GuildSnowflake($0) }
      return ChannelTab(
        id: entry["id"].flatMap(UUID.init(uuidString:)) ?? UUID(), guild: guild,
        channel: ChannelSnowflake(channel))
    }
    guard loaded.count > 1 else { return }
    tabs = loaded
    let activeIndex = stored.firstIndex { $0["active"] == "1" } ?? 0
    let active = loaded[min(activeIndex, loaded.count - 1)]
    activeTabID = active.id
    // the window opens on the active tab, whatever was saved as the last place
    suppressChannelSave = true
    _selectedGuild = active.guild
    suppressChannelSave = false
    selectedChannel = active.channel
  }

  // MARK: - Error state
  var showingError = false
  var showingErrorSheet = false
  var error: Error? = nil {
    didSet {
      showingError = error != nil
    }
  }
}
