import DiscordModels
import XCTest

/// Modal components as Discord documents them:
/// https://docs.discord.com/developers/components/reference
final class InteractionModalTests: XCTestCase {
  typealias Answer = Payloads.ModalSubmitInteraction.Answer

  private let modalJSON = """
    {
      "id": "1000", "channel_id": "2000", "custom_id": "form", "title": "Everything",
      "application": {"id": "3000", "name": "Bot"},
      "components": [
        {"type": 10, "content": "Fill in **all**."},
        {"type": 18, "label": "Name", "description": "Who are you?",
         "component": {"type": 4, "custom_id": "name", "style": 1, "min_length": 3, "required": true, "value": "Ada"}},
        {"type": 18, "label": "Colour",
         "component": {"type": 3, "custom_id": "str", "options": [
           {"label": "A", "value": "a", "default": true}, {"label": "B", "value": "b"}],
           "min_values": 1, "max_values": 2}},
        {"type": 18, "label": "User",
         "component": {"type": 5, "custom_id": "usr", "min_values": 0, "max_values": 3, "required": false,
           "default_values": [{"id": "11", "type": "user"}]}},
        {"type": 18, "label": "Role", "component": {"type": 6, "custom_id": "rol"}},
        {"type": 18, "label": "Both", "component": {"type": 7, "custom_id": "men"}},
        {"type": 18, "label": "Channel",
         "component": {"type": 8, "custom_id": "chn", "channel_types": [0, 5]}},
        {"type": 18, "label": "File",
         "component": {"type": 19, "custom_id": "file", "min_values": 1, "max_values": 2, "file_types": ["image", ".pdf"]}},
        {"type": 18, "label": "Pick one",
         "component": {"type": 21, "custom_id": "radio", "options": [
           {"label": "X", "value": "x", "description": "first"}, {"label": "Y", "value": "y", "default": true}]}},
        {"type": 18, "label": "Pick many",
         "component": {"type": 22, "custom_id": "boxes", "min_values": 1, "max_values": 2, "options": [
           {"label": "P", "value": "p", "default": true}, {"label": "Q", "value": "q"}, {"label": "R", "value": "r"}]}},
        {"type": 18, "label": "Agree", "component": {"type": 23, "custom_id": "agree", "default": true}},
        {"type": 18, "label": "Tint", "component": {"type": 28, "custom_id": "tint", "required": false, "default": 255}},
        {"type": 99, "whatever": 1}
      ]
    }
    """

  private func decode() throws -> Gateway.InteractionModalCreate {
    try JSONDecoder().decode(Gateway.InteractionModalCreate.self, from: Data(modalJSON.utf8))
  }

  func testDecodesEveryComponent() throws {
    let modal = try decode()
    XCTAssertEqual(modal.components.count, 13)
    var kinds: [String] = []
    for field in modal.components {
      switch field.input {
      case .display: kinds.append("display")
      case .text: kinds.append("text")
      case .select(let select): kinds.append("select\(select.type)")
      case .radio: kinds.append("radio")
      case .checkboxes: kinds.append("boxes")
      case .checkbox: kinds.append("checkbox")
      case .fileUpload: kinds.append("file")
      case .colorPicker: kinds.append("color")
      case .unsupported(let type): kinds.append("unsupported\(type)")
      }
    }
    XCTAssertEqual(
      kinds,
      [
        "display", "text", "select3", "select5", "select6", "select7", "select8", "file", "radio",
        "boxes",
        "checkbox", "color", "unsupported99",
      ])
    XCTAssertEqual(modal.components[1].label, "Name")
    XCTAssertEqual(modal.components[1].description, "Who are you?")
    guard case .select(let channel) = modal.components[6].input else { return XCTFail() }
    XCTAssertEqual(channel.channel_types, [0, 5])
    guard case .fileUpload(let upload) = modal.components[7].input else { return XCTFail() }
    XCTAssertEqual(upload.file_types, ["image", ".pdf"])
    XCTAssertEqual(modal.components[7].valueRange, 1...2)
  }

  func testDefaultsAndRanges() throws {
    let modal = try decode()
    let byID = Dictionary(
      uniqueKeysWithValues: modal.components.compactMap { f in f.customID.map { ($0, f) } })
    XCTAssertEqual(byID["name"]?.defaultAnswer, .text("Ada"))
    XCTAssertEqual(byID["str"]?.defaultAnswer, .values(["a"]))
    XCTAssertEqual(byID["usr"]?.defaultAnswer, .values(["11"]))
    XCTAssertEqual(byID["radio"]?.defaultAnswer, .text("y"))
    XCTAssertEqual(byID["boxes"]?.defaultAnswer, .values(["p"]))
    XCTAssertEqual(byID["agree"]?.defaultAnswer, .flag(true))
    XCTAssertEqual(byID["tint"]?.defaultAnswer, .number(255))
    XCTAssertEqual(byID["rol"]?.valueRange, 1...1)
    XCTAssertEqual(byID["usr"]?.valueRange, 0...3)
    XCTAssertEqual(byID["usr"]?.isRequired, false)
  }

  func testValidation() throws {
    let modal = try decode()
    let byID = Dictionary(
      uniqueKeysWithValues: modal.components.compactMap { f in f.customID.map { ($0, f) } })
    XCTAssertEqual(byID["name"]?.problem(for: nil), .required)
    XCTAssertEqual(byID["name"]?.problem(for: .text("Al")), .tooShort(3))
    XCTAssertNil(byID["name"]?.problem(for: .text("Alan")))
    XCTAssertEqual(byID["str"]?.problem(for: .values([])), .required)
    XCTAssertEqual(byID["str"]?.problem(for: .values(["a", "b", "c"])), .tooMany(2))
    XCTAssertNil(byID["usr"]?.problem(for: nil))
    XCTAssertEqual(byID["file"]?.problem(for: .values([])), .required)
    XCTAssertNil(byID["file"]?.problem(for: .values(["1"])))
    XCTAssertEqual(byID["radio"]?.problem(for: .text("")), .required)
    XCTAssertNil(byID["tint"]?.problem(for: nil))
  }

  /// The submit payload: labels with `component`, scalar `value`s, `values`, and
  /// `attachments` whose ids are the file upload's values.
  func testSubmitPayload() throws {
    let modal = try decode()
    let answers: [String: Answer] = [
      "name": .text("Alan"), "str": .values(["a", "b"]), "usr": .values(["11", "12"]),
      "rol": .values(["21"]), "men": .values(["31"]), "chn": .values(["41"]),
      "file": .files([.init(filename: "a.pdf", uploaded_filename: "up/1/a.pdf")]),
      "radio": .text("x"), "boxes": .values(["p", "q"]), "agree": .flag(false),
    ]
    let payload = Payloads.ModalSubmitInteraction(
      modal: modal, answers: answers, application_id: ApplicationSnowflake("3000"),
      guild_id: nil, channel_id: ChannelSnowflake("2000"), session_id: "s", nonce: "n")
    let data = try JSONEncoder().encode(payload)
    let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    XCTAssertEqual(json["type"] as? Int, 5)
    let body = try XCTUnwrap(json["data"] as? [String: Any])
    XCTAssertEqual(body["custom_id"] as? String, "form")
    let rows = try XCTUnwrap(body["components"] as? [[String: Any]])
    XCTAssertEqual(rows.count, 11)  // text display is not sent
    XCTAssertTrue(rows.allSatisfy { $0["type"] as? Int == 18 })
    func component(_ index: Int) -> [String: Any] {
      rows[index]["component"] as? [String: Any] ?? [:]
    }
    XCTAssertEqual(component(0)["value"] as? String, "Alan")
    XCTAssertEqual(component(0)["type"] as? Int, 4)
    XCTAssertEqual(component(1)["values"] as? [String], ["a", "b"])
    XCTAssertEqual(component(2)["type"] as? Int, 5)
    XCTAssertEqual(component(3)["type"] as? Int, 6)
    XCTAssertEqual(component(4)["type"] as? Int, 7)
    XCTAssertEqual(component(5)["values"] as? [String], ["41"])
    XCTAssertEqual(component(6)["type"] as? Int, 19)
    XCTAssertEqual(component(6)["values"] as? [String], ["0"])
    XCTAssertEqual(component(7)["value"] as? String, "x")
    XCTAssertEqual(component(8)["values"] as? [String], ["p", "q"])
    XCTAssertEqual(component(9)["value"] as? Bool, false)
    // untouched colour picker sends an explicit null
    XCTAssertTrue(component(10).keys.contains("value"))
    XCTAssertTrue(component(10)["value"] is NSNull)
    let attachments = try XCTUnwrap(body["attachments"] as? [[String: Any]])
    XCTAssertEqual(attachments.count, 1)
    XCTAssertEqual(attachments[0]["id"] as? String, "0")
    XCTAssertEqual(attachments[0]["filename"] as? String, "a.pdf")
    XCTAssertEqual(attachments[0]["uploaded_filename"] as? String, "up/1/a.pdf")
  }

  func testLegacyActionRowStillWorks() throws {
    let text = """
      {"id": "1", "custom_id": "old", "title": "Old", "components": [
        {"type": 1, "components": [{"type": 4, "custom_id": "t", "label": "T", "style": 2}]}]}
      """
    let modal = try JSONDecoder().decode(Gateway.InteractionModalCreate.self, from: Data(text.utf8))
    let payload = Payloads.ModalSubmitInteraction(
      modal: modal, answers: ["t": .text("hi")], application_id: ApplicationSnowflake("3"),
      guild_id: nil, channel_id: ChannelSnowflake("2"), session_id: "s", nonce: "n")
    let json = try XCTUnwrap(
      JSONSerialization.jsonObject(with: JSONEncoder().encode(payload)) as? [String: Any])
    let rows = try XCTUnwrap((json["data"] as? [String: Any])?["components"] as? [[String: Any]])
    XCTAssertEqual(rows[0]["type"] as? Int, 1)
    XCTAssertNil((json["data"] as? [String: Any])?["attachments"])
  }

  /// Discord: `required` defaults to true for text inputs, also in action rows.
  func testTextInputIsRequiredByDefault() throws {
    let text = """
      {"id": "1", "custom_id": "f", "title": "F", "components": [
        {"type": 18, "label": "A", "component": {"type": 4, "custom_id": "a", "style": 1}},
        {"type": 1, "components": [{"type": 4, "custom_id": "b", "label": "B", "style": 1}]},
        {"type": 18, "label": "C",
         "component": {"type": 4, "custom_id": "c", "style": 1, "required": false}}]}
      """
    let modal = try JSONDecoder().decode(Gateway.InteractionModalCreate.self, from: Data(text.utf8))
    XCTAssertEqual(modal.components.map(\.isRequired), [true, true, false])
    XCTAssertEqual(modal.components[0].problem(for: nil), .required)
    XCTAssertEqual(modal.components[0].problem(for: .text("  ")), .required)
    XCTAssertEqual(modal.components[1].problem(for: nil), .required)
    XCTAssertNil(modal.components[2].problem(for: nil))
  }

  /// A child that doesn't decode becomes `unsupported` with its own type; its siblings stay.
  func testBrokenChildDoesNotDropTheRow() throws {
    let text = """
      {"id": "1", "custom_id": "f", "title": "F", "components": [
        {"type": 1, "components": [
          {"type": 4, "custom_id": "ok", "label": "OK", "style": 1},
          {"type": 4, "label": "no custom id"},
          {"type": 3, "options": []}]},
        {"type": 18, "label": "Pick", "component": {"type": 5, "default_values": 7}}]}
      """
    let modal = try JSONDecoder().decode(Gateway.InteractionModalCreate.self, from: Data(text.utf8))
    XCTAssertEqual(modal.components.count, 4)
    guard case .text = modal.components[0].input else { return XCTFail("first child lost") }
    XCTAssertEqual(modal.components[1].input, .unsupported(4))
    XCTAssertEqual(modal.components[2].input, .unsupported(3))
    XCTAssertEqual(modal.components[3].input, .unsupported(5))
  }

  /// Fields without custom_id or label still get distinct ids, as ForEach needs.
  func testFieldIDsAreUnique() throws {
    let text = """
      {"id": "1", "custom_id": "f", "title": "F", "components": [
        {"type": 10, "content": "same"}, {"type": 10, "content": "same"},
        {"type": 1, "components": [{"type": 4, "label": "x"}]},
        {"type": 1, "components": [{"type": 4, "label": "x"}]}]}
      """
    let modal = try JSONDecoder().decode(Gateway.InteractionModalCreate.self, from: Data(text.utf8))
    XCTAssertEqual(modal.components.count, 4)
    XCTAssertEqual(Set(modal.components.map(\.id)).count, 4)
  }
}
