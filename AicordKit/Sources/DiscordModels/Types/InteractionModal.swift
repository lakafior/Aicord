//
//  InteractionModal.swift
//  AicordKit
//

import Foundation

extension Gateway {
  /// INTERACTION_MODAL_CREATE: a bot answered the user's interaction with a form.
  /// https://docs.discord.food/topics/gateway-events#interaction-modal-create
  public struct InteractionModalCreate: Sendable, Decodable, Identifiable {
    public var id: AnySnowflake
    public var nonce: String?
    public var channel_id: ChannelSnowflake?
    public var custom_id: String
    public var title: String
    public var components: [ModalField]
    public var application: Application?

    public struct Application: Sendable, Decodable {
      public var id: ApplicationSnowflake
      public var name: String?
      public var icon: String?
    }

    enum CodingKeys: String, CodingKey {
      case id, nonce, channel_id, custom_id, title, components, application
    }

    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      id = try container.decode(AnySnowflake.self, forKey: .id)
      nonce = try? container.decode(String.self, forKey: .nonce)
      channel_id = try? container.decode(ChannelSnowflake.self, forKey: .channel_id)
      custom_id = try container.decode(String.self, forKey: .custom_id)
      title = try container.decode(String.self, forKey: .title)
      application = try? container.decode(Application.self, forKey: .application)
      // old forms put each text input in an action row; new ones use labels
      components = try container.decode([ModalField.Lossy].self, forKey: .components)
        .flatMap(\.fields)
      for index in components.indices { components[index].position = index }
    }
  }

  /// One entry of a modal: an input of any kind, wrapped in an action row (old
  /// forms) or a label (new ones), or a line of text.
  /// https://docs.discord.com/developers/components/reference
  public struct ModalField: Sendable, Hashable, Identifiable {
    public typealias Option = Interaction.ActionRow.StringSelectMenu.Option

    public enum Input: Sendable, Hashable {
      case text(Interaction.ActionRow.TextInput)
      /// String (3), user (5), role (6), mentionable (7) or channel (8) select.
      case select(Interaction.MessageComponent.Select)
      /// Radio group (21): exactly one option.
      case radio(ChoiceGroup)
      /// Checkbox group (22): any number of options.
      case checkboxes(ChoiceGroup)
      /// A single checkbox (23).
      case checkbox(Checkbox)
      /// File upload (19).
      case fileUpload(FileUpload)
      /// Color picker (28).
      case colorPicker(ColorPicker)
      /// A text display: shown, never sent.
      case display(String)
      /// A kind Aicord doesn't know yet.
      case unsupported(Int)
    }

    /// Options of a radio group (21) or checkbox group (22).
    public struct ChoiceGroup: Sendable, Hashable {
      public var type: Int
      public var custom_id: String
      public var options: [Option]
      public var min_values: Int?
      public var max_values: Int?
      public var required: Bool?
    }

    public struct Checkbox: Sendable, Hashable {
      public var custom_id: String
      public var `default`: Bool?
    }

    public struct FileUpload: Sendable, Hashable {
      public var custom_id: String
      public var min_values: Int?
      public var max_values: Int?
      public var required: Bool?
      /// `image`, `video`, `audio` or extensions such as `.pdf`.
      public var file_types: [String]?
    }

    public struct ColorPicker: Sendable, Hashable {
      public var custom_id: String
      public var required: Bool?
      /// RGB as an integer, 0 to 16777215.
      public var `default`: Int?
    }

    public var input: Input
    /// Set when the input sits in a label, which then carries the field's title.
    public var label: String?
    public var description: String?
    /// The label's component type: 18 for a label, 1 for an action row, nil for none.
    public var wrapper: Int?
    /// Place in the modal, so fields without a custom_id or label still get distinct ids.
    public var position = 0

    public var id: String {
      switch input {
      case .display(let text): "display:\(position):" + text
      case .unsupported(let type): "unsupported:\(position):\(type):\(label ?? "")"
      default:
        if let customID, !customID.isEmpty { customID } else { "field:\(position)" }
      }
    }

    public var customID: String? {
      switch input {
      case .text(let text): text.custom_id
      case .select(let select): select.custom_id
      case .radio(let group), .checkboxes(let group): group.custom_id
      case .checkbox(let checkbox): checkbox.custom_id
      case .fileUpload(let upload): upload.custom_id
      case .colorPicker(let picker): picker.custom_id
      case .display, .unsupported: nil
      }
    }

    /// Whether the user has to answer; the checkbox is never required.
    public var isRequired: Bool {
      switch input {
      case .text(let text): text.required ?? true
      case .select(let select): select.required ?? true
      case .radio(let group), .checkboxes(let group): group.required ?? true
      case .fileUpload(let upload): upload.required ?? true
      case .colorPicker(let picker): picker.required ?? true
      default: false
      }
    }

    /// How many values a select, checkbox group or file upload takes.
    public var valueRange: ClosedRange<Int>? {
      switch input {
      case .select(let select):
        return Self.range(
          min: select.min_values, max: select.max_values, required: isRequired, cap: 25)
      case .radio:
        return isRequired ? 1...1 : 0...1
      case .checkboxes(let group):
        return Self.range(
          min: group.min_values, max: group.max_values ?? group.options.count,
          required: isRequired, cap: 10)
      case .fileUpload(let upload):
        return Self.range(
          min: upload.min_values ?? (isRequired ? 1 : 0), max: upload.max_values,
          required: isRequired,
          cap: 10)
      default: return nil
      }
    }

    private static func range(min: Int?, max: Int?, required: Bool, cap: Int) -> ClosedRange<Int> {
      let upper = Swift.min(Swift.max(max ?? 1, 1), cap)
      let lower = Swift.min(min ?? (required ? 1 : 0), upper)
      return lower...upper
    }

    /// What is wrong with an answer, if anything.
    public enum Problem: Sendable, Equatable {
      case required
      case tooFew(Int)
      case tooMany(Int)
      case tooShort(Int)
    }

    /// Checks `answer` (nil when the field wasn't touched) against the field's rules.
    /// For a file upload pass the picked files as `.values`, one entry per file.
    public func problem(for answer: Payloads.ModalSubmitInteraction.Answer?) -> Problem? {
      switch input {
      case .text(let text):
        let value: String = if case .text(let value)? = answer { value } else { "" }
        if isRequired, value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
          return .required
        }
        if !value.isEmpty, value.count < (text.min_length ?? 0) {
          return .tooShort(text.min_length ?? 0)
        }
        return nil
      case .colorPicker:
        if isRequired, answer == nil { return .required }
        return nil
      case .checkbox, .display, .unsupported:
        return nil
      case .select, .radio, .checkboxes, .fileUpload:
        guard let range = valueRange else { return nil }
        let count: Int =
          switch answer {
          case .values(let values)?: values.count
          case .text(let value)?: value.isEmpty ? 0 : 1
          case .files(let files)?: files.count
          default: 0
          }
        if count == 0 { return isRequired ? .required : nil }
        if count < range.lowerBound { return .tooFew(range.lowerBound) }
        if count > range.upperBound { return .tooMany(range.upperBound) }
        return nil
      }
    }

    /// The answer the form starts with: text value, flagged options, default
    /// selections and checked boxes.
    public var defaultAnswer: Payloads.ModalSubmitInteraction.Answer? {
      switch input {
      case .text(let text):
        return text.value.map { .text($0) }
      case .select(let select):
        let ids =
          select.type == 3
          ? select.options.filter { $0.default == true }.map(\.value)
          : (select.default_values ?? []).map(\.id.rawValue)
        return ids.isEmpty ? nil : .values(Array(ids.prefix(valueRange?.upperBound ?? ids.count)))
      case .radio(let group):
        return group.options.first { $0.default == true }.map { .text($0.value) }
      case .checkboxes(let group):
        let ids = group.options.filter { $0.default == true }.map(\.value)
        return ids.isEmpty ? nil : .values(ids)
      case .checkbox(let checkbox):
        return checkbox.default == true ? .flag(true) : nil
      case .colorPicker(let picker):
        return picker.default.map { .number($0) }
      default:
        return nil
      }
    }

    struct Lossy: Decodable {
      var fields: [ModalField]

      enum CodingKeys: String, CodingKey {
        case type, components, component, label, description, content
      }

      init(from decoder: any Decoder) throws {
        guard let container = try? decoder.container(keyedBy: CodingKeys.self) else {
          fields = []
          return
        }
        let type = (try? container.decode(Int.self, forKey: .type)) ?? 0
        switch type {
        case 1:
          let children = (try? container.decode([Child].self, forKey: .components)) ?? []
          fields = children.map { ModalField(input: $0.input, wrapper: 1) }
        case 18:
          let child =
            (try? container.decode(Child.self, forKey: .component))?.input ?? .unsupported(0)
          fields = [
            ModalField(
              input: child,
              label: try? container.decode(String.self, forKey: .label),
              description: try? container.decode(String.self, forKey: .description),
              wrapper: 18)
          ]
        case 10:
          fields = [
            ModalField(
              input: .display((try? container.decode(String.self, forKey: .content)) ?? ""))
          ]
        case 4, 3, 5, 6, 7, 8, 19, 21, 22, 23, 28:
          fields = [ModalField(input: (try? Child(from: decoder))?.input ?? .unsupported(type))]
        default:
          fields = [ModalField(input: .unsupported(type))]
        }
      }
    }

    /// The fields the newer inputs share.
    struct Raw: Decodable {
      var custom_id: String
      var options: [Option]?
      var min_values: Int?
      var max_values: Int?
      var required: Bool?
      var file_types: [String]?
      var flag: Bool?
      var number: Int?

      enum CodingKeys: String, CodingKey {
        case custom_id, options, min_values, max_values, required, file_types
        case `default`
      }

      init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        custom_id = try container.decode(String.self, forKey: .custom_id)
        options = try? container.decode([Option].self, forKey: .options)
        min_values = try? container.decode(Int.self, forKey: .min_values)
        max_values = try? container.decode(Int.self, forKey: .max_values)
        required = try? container.decode(Bool.self, forKey: .required)
        file_types = try? container.decode([String].self, forKey: .file_types)
        flag = try? container.decode(Bool.self, forKey: .default)
        number = try? container.decode(Int.self, forKey: .default)
      }
    }

    struct Child: Decodable {
      var input: Input

      enum CodingKeys: String, CodingKey { case type }

      init(from decoder: any Decoder) throws {
        let type =
          (try? decoder.container(keyedBy: CodingKeys.self).decode(Int.self, forKey: .type)) ?? 0
        // never throws: one broken child must not take its whole row with it
        switch type {
        case 4:
          input = (try? .text(Interaction.ActionRow.TextInput(from: decoder))) ?? .unsupported(4)
        case 3, 5, 6, 7, 8:
          if let component = try? Interaction.MessageComponent(from: decoder),
            case .select(let select) = component
          {
            input = .select(select)
          } else {
            input = .unsupported(type)
          }
        case 19, 21, 22, 23, 28:
          guard let raw = try? Raw(from: decoder) else {
            input = .unsupported(type)
            return
          }
          switch type {
          case 19:
            input = .fileUpload(
              FileUpload(
                custom_id: raw.custom_id, min_values: raw.min_values, max_values: raw.max_values,
                required: raw.required, file_types: raw.file_types))
          case 21, 22:
            let group = ChoiceGroup(
              type: type, custom_id: raw.custom_id, options: raw.options ?? [],
              min_values: raw.min_values, max_values: raw.max_values, required: raw.required)
            input = type == 21 ? .radio(group) : .checkboxes(group)
          case 23:
            input = .checkbox(Checkbox(custom_id: raw.custom_id, default: raw.flag))
          default:
            input = .colorPicker(
              ColorPicker(custom_id: raw.custom_id, required: raw.required, default: raw.number))
          }
        default:
          input = .unsupported(type)
        }
      }
    }

    public init(input: Input, label: String? = nil, description: String? = nil, wrapper: Int? = nil)
    {
      self.input = input
      self.label = label
      self.description = description
      self.wrapper = wrapper
    }
  }
}

extension Payloads {
  /// A click on a bot's button or a choice in its select menu.
  /// https://docs.discord.food/interactions/receiving-and-responding#create-interaction
  public struct ComponentInteraction: Sendable, Encodable, ValidatablePayload {
    public var type = 3
    public var application_id: ApplicationSnowflake
    public var guild_id: GuildSnowflake?
    public var channel_id: ChannelSnowflake
    public var message_id: MessageSnowflake
    public var message_flags: Int
    public var session_id: String
    public var data: ComponentData
    public var nonce: String

    public struct ComponentData: Sendable, Encodable {
      public var component_type: Int
      public var custom_id: String
      /// Picked values for a select; left out for a button.
      public var values: [String]?

      public init(component_type: Int, custom_id: String, values: [String]? = nil) {
        self.component_type = component_type
        self.custom_id = custom_id
        self.values = values
      }
    }

    public init(
      application_id: ApplicationSnowflake, guild_id: GuildSnowflake?, channel_id: ChannelSnowflake,
      message_id: MessageSnowflake, message_flags: Int, session_id: String, data: ComponentData,
      nonce: String
    ) {
      self.application_id = application_id
      self.guild_id = guild_id
      self.channel_id = channel_id
      self.message_id = message_id
      self.message_flags = message_flags
      self.session_id = session_id
      self.data = data
      self.nonce = nonce
    }

    public func validate() -> [ValidationFailure] {}
  }

  /// The user's answers to a bot's modal, sent back in the shape it came in.
  /// https://docs.discord.com/developers/interactions/receiving-and-responding#modal-submit-data-structure
  public struct ModalSubmitInteraction: Sendable, Encodable, ValidatablePayload {
    public var type = 5
    public var application_id: ApplicationSnowflake
    public var guild_id: GuildSnowflake?
    public var channel_id: ChannelSnowflake
    public var session_id: String
    public var data: ModalData
    public var nonce: String

    public struct ModalData: Sendable, Encodable {
      public var id: AnySnowflake
      public var custom_id: String
      public var components: [Row]
      /// Files of file uploads, already in Discord's storage; their `id`s are the uploads' values.
      public var attachments: [CreateInteraction.UploadedAttachment]?
    }

    /// An action row with one text input, or a label with one input.
    public struct Row: Sendable, Encodable {
      public var type: Int
      public var components: [Value]?
      public var component: Value?
    }

    public struct Value: Sendable, Encodable {
      /// The single value of a text input, radio group, checkbox or color picker.
      public enum Scalar: Sendable, Equatable {
        case string(String)
        case bool(Bool)
        case int(Int)
        /// Sent as `null`: a radio group or color picker nobody chose from.
        case null
      }

      public var type: Int
      public var custom_id: String
      public var value: Scalar?
      public var values: [String]?

      enum CodingKeys: String, CodingKey { case type, custom_id, value, values }

      public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        try container.encode(custom_id, forKey: .custom_id)
        switch value {
        case .string(let string)?: try container.encode(string, forKey: .value)
        case .bool(let bool)?: try container.encode(bool, forKey: .value)
        case .int(let int)?: try container.encode(int, forKey: .value)
        case .null?: try container.encodeNil(forKey: .value)
        case nil: break
        }
        try container.encodeIfPresent(values, forKey: .values)
      }
    }

    /// A file for a file upload, put in Discord's storage already.
    public struct Upload: Sendable, Hashable {
      public var filename: String
      public var uploaded_filename: String

      public init(filename: String, uploaded_filename: String) {
        self.filename = filename
        self.uploaded_filename = uploaded_filename
      }
    }

    /// Answers by field.
    public enum Answer: Sendable, Equatable {
      /// A text input, or the chosen option of a radio group (empty for none).
      case text(String)
      /// Picked values of a select or checkbox group.
      case values([String])
      /// A checkbox.
      case flag(Bool)
      /// A color, as RGB integer.
      case number(Int)
      /// The files of a file upload.
      case files([Upload])
    }

    public init(
      modal: Gateway.InteractionModalCreate, answers: [String: Answer],
      application_id: ApplicationSnowflake,
      guild_id: GuildSnowflake?, channel_id: ChannelSnowflake, session_id: String, nonce: String
    ) {
      self.application_id = application_id
      self.guild_id = guild_id
      self.channel_id = channel_id
      self.session_id = session_id
      self.nonce = nonce
      var attachments: [CreateInteraction.UploadedAttachment] = []
      let rows: [Row] = modal.components.compactMap { field in
        let value: Value
        switch field.input {
        case .text(let input):
          let text: String =
            if case .text(let text)? = answers[input.custom_id] { text } else { "" }
          value = Value(type: 4, custom_id: input.custom_id, value: .string(text))
        case .select(let select):
          let values: [String] =
            if case .values(let values)? = answers[select.custom_id] { values } else { [] }
          value = Value(type: select.type, custom_id: select.custom_id, values: values)
        case .radio(let group):
          let text: String =
            if case .text(let text)? = answers[group.custom_id] { text } else { "" }
          value = Value(
            type: 21, custom_id: group.custom_id, value: text.isEmpty ? .null : .string(text))
        case .checkboxes(let group):
          let values: [String] =
            if case .values(let values)? = answers[group.custom_id] { values } else { [] }
          value = Value(type: 22, custom_id: group.custom_id, values: values)
        case .checkbox(let checkbox):
          let flag: Bool =
            if case .flag(let flag)? = answers[checkbox.custom_id] { flag } else { false }
          value = Value(type: 23, custom_id: checkbox.custom_id, value: .bool(flag))
        case .colorPicker(let picker):
          if case .number(let color)? = answers[picker.custom_id] {
            value = Value(type: 28, custom_id: picker.custom_id, value: .int(color))
          } else {
            value = Value(type: 28, custom_id: picker.custom_id, value: .null)
          }
        case .fileUpload(let upload):
          let files: [Upload] =
            if case .files(let files)? = answers[upload.custom_id] { files } else { [] }
          var ids: [String] = []
          for file in files {
            let id = String(attachments.count)
            attachments.append(
              .init(id: id, filename: file.filename, uploaded_filename: file.uploaded_filename))
            ids.append(id)
          }
          value = Value(type: 19, custom_id: upload.custom_id, values: ids)
        case .display, .unsupported:
          return nil
        }
        return field.wrapper == 18
          ? Row(type: 18, component: value) : Row(type: 1, components: [value])
      }
      self.data = ModalData(
        id: modal.id, custom_id: modal.custom_id, components: rows,
        attachments: attachments.isEmpty ? nil : attachments)
    }

    public func validate() -> [ValidationFailure] {}
  }
}
