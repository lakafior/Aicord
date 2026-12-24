//
//  EntityContextMenu.swift
//  Aicord
//
//  Created by Lakhan Lothiyi on 06/11/2025.
//  Copyright © 2025 Lakhan Lothiyi.
//

import AicordKit
import SwiftUI

extension View {
  func entityContextMenu<Entity>(
    for entity: Entity,
    case: EntityContextMenuUseCase? = nil
  ) -> some View {
    self
      .modifier(EntityContextMenu<Entity>(entity: entity))
  }
}

enum EntityContextMenuUseCase {
  case channelFromDMsScroller
  case channelFromGuildScroller
}

struct EntityContextMenu<Entity>: ViewModifier {
  @Environment(\.gateway) var gw
  @Environment(\.appState) var appState
  @Environment(\.guildStore) var guild
  @Environment(\.channelStore) var channel

  var settings: DiscordProtos_DiscordUsers_V1_PreloadedUserSettings {
    gw.settings.userSettings
  }

  var entity: Entity

  func body(content: Content) -> some View {
    content
      .contextMenu {
        switch entity {
        case let user as PartialUser:
          userContextMenu(user: user)
        case let message as DiscordChannel.Message:
          messageContextMenu(message: message)
        default: EmptyView()
        }
      }
      #if os(macOS)
        .background {
          if let message = entity as? DiscordChannel.Message {
            ReactionPickerAnchor(messageID: message.id)
          }
        }
      #endif
  }

  @ViewBuilder
  func messageContextMenu(message: DiscordChannel.Message) -> some View {
    if hasPermission(.addReactions) {
      let target = ReactionPickerTarget(message: message, guildID: guild?.guildId)
      ControlGroup {
        ForEach(quickReactions, id: \.self) { character in
          Button {
            target.react(with: .init(name: character), gw: gw, appState: appState)
          } label: {
            #if os(macOS)
              // a palette in a Mac menu shows images only, so text emoji came out blank
              Label {
                Text(verbatim: character)
              } icon: {
                Image(nsImage: Self.emojiImage(character))
              }
            #else
              Text(verbatim: character)
            #endif
          }
        }
        Button {
          appState.reactionPickerTarget = target
        } label: {
          Label("Add Reaction", systemImage: "face.smiling")
        }
      }
      .controlGroupStyle(.palette)
    }

    Section {
      if hasPermission(.sendMessages) {
        Button {
          guard let channel else { return }
          let vm = ChatView.InputBar.vm(for: channel)
          vm.messageAction = .reply(message: message, mention: true)
        } label: {
          Label("Reply", systemImage: "arrowshape.turn.up.left")
        }
      }
      if messageIsFromSelf(message) {
        Button {
          guard let channel else { return }
          let vm = ChatView.InputBar.vm(for: channel)
          vm.messageAction = .edit(message: message)
        } label: {
          Label("Edit Message", systemImage: "pencil")
        }
      }
      if let authorID = message.author?.id {
        Button {
          guard let channel else { return }
          let vm = ChatView.InputBar.vm(for: channel)
          vm.content += "<@\(authorID.rawValue)> "
        } label: {
          Label("Mention", systemImage: "at")
        }
      }
      if ForwardTarget.canForward(message) {
        Button {
          appState.forwardTarget = ForwardTarget(message: message, guildID: guild?.guildId)
        } label: {
          Label("Forward", systemImage: "arrowshape.turn.up.right")
        }
      }
      if message.replyParentID != nil {
        Button {
          appState.replyThreadTarget = ReplyThreadTarget(message: message, guildID: guild?.guildId)
        } label: {
          Label("Show Thread", systemImage: "bubble.left.and.bubble.right")
        }
      }
    }

    Section {
      if !message.content.isEmpty {
        Button {
          copyText(message.content)
        } label: {
          Label("Copy Text", systemImage: "doc.on.doc")
        }
        #if !os(visionOS)
          translateButton(message)
        #endif
      }
      Button {
        let guildID = appState.selectedGuild?.rawValue ?? "@me"
        let channelID = message.channel_id.rawValue
        let messageID = message.id.rawValue
        copyText(
          "https://discord.com/channels/\(guildID)/\(channelID)/\(messageID)"
        )
      } label: {
        Label("Copy Message Link", systemImage: "link")
      }
      if isDeveloperModeEnabled() {
        Button {
          copyText(message.id.rawValue)
        } label: {
          Label("Copy Message ID", systemImage: "circle.grid.2x1.right.filled")
        }
        if let authorID = message.author?.id.rawValue {
          Button {
            copyText(authorID)
          } label: {
            Label("Copy Author ID", systemImage: "circle.grid.2x1.right.filled")
          }
        }
      }
    }

    intelligenceSection(message)

    appsMenu(message)

    Section {
      Button {
        Task {
          do {
            try await gw.readStates.markUnread(
              channelId: message.channel_id,
              from: message.id
            )
          } catch {
            appState.error = error
          }
        }
      } label: {
        Label("Mark Unread", systemImage: "envelope.badge")
      }
      SavedItemsMenuItems(message: message, guildId: guild?.guildId)
      if hasPermission(.pinMessages) || hasPermission(.manageMessages) {
        pinButton(message)
      }
    }

    if let guild, let author = message.author?.toPartialUser(),
      !Moderation.actions(for: author, in: guild).isEmpty
    {
      Section {
        Menu {
          ModerationMenuItems(guild: guild, user: author)
        } label: {
          Label("Moderate", systemImage: "shield.lefthalf.filled")
        }
      }
    }

    if messageIsFromSelf(message) || hasPermission(.manageMessages) {
      Section {
        #if os(iOS)
          Menu {
            Section {
              deleteMessageButton(message)
            } header: {
              Text("Are you sure?")
            }
          } label: {
            Label("Delete Message", systemImage: "trash")
          }
        #elseif os(macOS)
          deleteMessageButton(message)
        #endif
      }
    }
  }

  /// Read-only language model help for this message; in DMs only when allowed.
  @ViewBuilder
  func intelligenceSection(_ message: DiscordChannel.Message) -> some View {
    let isDM = guild == nil
    if !isDM || IntelligencePreferences.allowsDMs {
      let open = { (kind: MessageIntelligenceTarget.Kind) in
        appState.messageIntelligenceTarget = MessageIntelligenceTarget(
          kind: kind, message: message, guildID: guild?.guildId)
      }
      Menu {
        Button {
          open(.context)
        } label: {
          Label("Explain Context", systemImage: "point.3.connected.trianglepath.dotted")
        }
        if !message.content.isEmpty {
          Button {
            open(.explain)
          } label: {
            Label("Explain Slang and Terms", systemImage: "character.book.closed")
          }
        }
        if message.attachments.contains(where: { $0.content_type?.hasPrefix("image") == true }) {
          Button {
            open(.images)
          } label: {
            Label("Describe Images", systemImage: "photo.badge.magnifyingglass")
          }
        }
        if message.thread != nil || message.message_reference?.message_id != nil {
          Button {
            open(.replies)
          } label: {
            Label(
              message.thread != nil ? "Summarize Thread" : "Summarize Replies",
              systemImage: "text.line.first.and.arrowtriangle.forward")
          }
        }
      } label: {
        Label("Intelligence", systemImage: "sparkles")
      }
    }
  }

  #if !os(visionOS)
    /// On-device translation, shown under the message; again to take it away.
    @ViewBuilder
    func translateButton(_ message: DiscordChannel.Message) -> some View {
      let translator = MessageTranslator.shared
      if translator.isTranslated(message.id), !translator.isStale(message.toPartialMessage()) {
        let original = translator.showingOriginal.contains(message.id)
        Button {
          translator.toggleOriginal(message.id)
        } label: {
          Label(
            original ? LocalizedStringKey("Show Translation") : LocalizedStringKey("Show Original"),
            systemImage: "translate")
        }
      } else if translator.isShowing(message.id), !translator.isTranslated(message.id) {
        Button {
          translator.hide(message.id)
        } label: {
          Label("Show Original", systemImage: "translate")
        }
      } else {
        Button {
          translator.translate(message.toPartialMessage())
        } label: {
          Label("Translate", systemImage: "translate")
        }
      }
    }
  #endif

  /// Pins or unpins; the gateway's message update then flips `pinned`.
  func pinButton(_ message: DiscordChannel.Message) -> some View {
    Button {
      Task {
        do {
          let response =
            message.pinned
            ? try await gw.client.unpinMessage(
              channelId: message.channel_id, messageId: message.id)
            : try await gw.client.pinMessage(
              channelId: message.channel_id, messageId: message.id)
          try response.guardSuccess()
        } catch {
          appState.error = error
        }
      }
    } label: {
      if message.pinned {
        Label("Unpin Message", systemImage: "pin.slash")
      } else {
        Label("Pin Message", systemImage: "pin")
      }
    }
  }

  func deleteMessageButton(_ message: DiscordChannel.Message) -> some View {
    Button(role: .destructive) {
      Task {
        var res: DiscordHTTPResponse?
        do {
          res = try await gw.client.deleteMessage(
            channelId: message.channel_id,
            messageId: message.id
          )
          try res?.guardSuccess()
        } catch {
          if let error = res?.asError() {
            appState.error = error
          } else {
            appState.error = error
          }
        }
      }
    } label: {
      Label("Delete Message", systemImage: "trash")
    }
  }

  #if os(macOS)
    /// An emoji drawn into an image, for menu palettes.
    static func emojiImage(_ character: String) -> NSImage {
      let size = NSSize(width: 22, height: 22)
      return NSImage(size: size, flipped: false) { rect in
        let text = NSAttributedString(
          string: character,
          attributes: [.font: NSFont.systemFont(ofSize: 17)]
        )
        let textSize = text.size()
        text.draw(at: NSPoint(x: rect.midX - textSize.width / 2, y: rect.midY - textSize.height / 2))
        return true
      }
    }
  #endif

  /// Unicode emoji for the quick reaction row: favourites, then the most used,
  /// topped up with defaults. Custom emoji are left to the picker, since a menu
  /// can't load their images.
  var quickReactions: [String] {
    let frecency = gw.settings.frecencySettings
    var names: [String] = []
    if frecency.hasFavoriteEmojis {
      names += frecency.favoriteEmojis.emojis
    }
    if frecency.hasEmojiReactionFrecency {
      names += frecency.emojiReactionFrecency.emojis
        .sorted { $0.value.score > $1.value.score }
        .map(\.key)
    }
    if frecency.hasEmojiFrecency {
      names += frecency.emojiFrecency.emojis
        .sorted { $0.value.score > $1.value.score }
        .map(\.key)
    }
    var characters: [String] = []
    for name in names {
      guard let character = DiscordEmojiNameIndex.character(forName: name),
        !characters.contains(character)
      else { continue }
      characters.append(character)
    }
    for fallback in ["👍", "❤️", "😂", "😮", "😢"] where !characters.contains(fallback) {
      characters.append(fallback)
    }
    return Array(characters.prefix(5))
  }

  /// Bots' message commands, and user commands run on the author, like Discord's Apps.
  @ViewBuilder
  func appsMenu(_ message: DiscordChannel.Message) -> some View {
    if let channel {
      let commands = SlashCommandIndex.shared.contextCommands[SlashCommandIndex.key(for: channel)] ?? []
      let messageCommands = commands.filter { $0.command.type == 3 }
      let userCommands = message.author == nil ? [] : commands.filter { $0.command.type == 2 }
      if !messageCommands.isEmpty || !userCommands.isEmpty {
        Section {
          Menu {
            ForEach(messageCommands) { entry in
              appButton(entry, target: AnySnowflake(message.id), channel: channel)
            }
            if !userCommands.isEmpty, let author = message.author {
              Section(author.global_name ?? author.username) {
                ForEach(userCommands) { entry in
                  appButton(entry, target: AnySnowflake(author.id), channel: channel)
                }
              }
            }
          } label: {
            Label("Apps", systemImage: "square.grid.2x2")
          }
        }
      }
    }
  }

  private func appButton(_ entry: SlashCommandEntry, target: AnySnowflake, channel: ChannelStore)
    -> some View
  {
    Button {
      BotInteractions.shared.runContextCommand(entry, target: target, channel: channel, gw: gw) {
        appState.error = $0
      }
    } label: {
      if let app = entry.application?.name {
        Text(verbatim: entry.command.displayName + " · " + app)
      } else {
        Text(verbatim: entry.command.displayName)
      }
    }
  }

  @ViewBuilder
  func userContextMenu(user: PartialUser) -> some View {
    if let guild {
      ModerationMenuItems(guild: guild, user: user)
    }
    if isDeveloperModeEnabled() {
      Button {
        copyText(user.id.rawValue)
      } label: {
        Label("Copy User ID", systemImage: "circle.grid.2x1.right.filled")
      }
    }
  }

  // Helpers

  func messageIsFromSelf(_ msg: DiscordChannel.Message) -> Bool {
    guard let currentUserID = gw.user.currentUser?.id else {
      return false
    }
    return msg.author?.id == currentUserID
  }

  func isDeveloperModeEnabled() -> Bool {
    settings.appearance.developerMode
  }

  func hasPermission(
    _ permission: Permission
  ) -> Bool {
    guard let guild else { return true }
    return guild.hasPermission(channel: channel, permission)
  }

  func copyText(_ string: String) {
    #if os(iOS)
      UIPasteboard.general.string = string
    #elseif os(macOS)
      NSPasteboard.general.clearContents()
      NSPasteboard.general.setString(string, forType: .string)
    #endif
  }
}
