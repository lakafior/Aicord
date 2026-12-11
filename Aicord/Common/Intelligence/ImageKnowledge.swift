//
//  ImageKnowledge.swift
//  Aicord
//
//  What Aicord knows about an image in a message, kept on this device by
//  attachment: the text Vision read from it and the description an API model
//  wrote. The description is the better of the two and is never asked for on
//  its own: it is saved when you chose Describe Images (or VoiceOver with the
//  API model) so it isn't paid for twice. Text is read only when you open the
//  image (Live Text) or index a channel. Kept next to the channel indexes, and
//  left alone when an index is deleted.
//

import AicordKit
import SwiftUI

struct ImageKnowledge: Codable, Sendable, Equatable {
  /// Text Vision found; empty when it found none, nil when not read yet.
  var recognizedText: String?
  var readAt: Date?
  /// The API model's description.
  var modelDescription: String?
  var describedAt: Date?
  var model: String?

  /// For search and the index: the description first, the text after it.
  var searchText: String {
    [modelDescription, recognizedText]
      .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
      .filter { !$0.isEmpty }
      .joined(separator: " — ")
  }
}

@MainActor @Observable
final class ImageKnowledgeStore {
  static let shared = ImageKnowledgeStore()

  /// Longest text kept per image.
  static let maxTextLength = 4_000

  private var records: [String: ImageKnowledge]?

  private var url: URL {
    ChannelIndexFiles.directory.appending(path: "ImageKnowledge.json")
  }

  private var all: [String: ImageKnowledge] {
    if let records { return records }
    let loaded =
      (try? Data(contentsOf: url)).flatMap {
        try? JSONDecoder().decode([String: ImageKnowledge].self, from: $0)
      } ?? [:]
    records = loaded
    return loaded
  }

  func knowledge(for id: AttachmentSnowflake) -> ImageKnowledge? {
    all[id.rawValue]
  }

  func description(for id: AttachmentSnowflake) -> String? {
    knowledge(for: id)?.modelDescription
  }

  func setRecognizedText(_ text: String, for id: AttachmentSnowflake) {
    let text = String(
      text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(Self.maxTextLength))
    update(id) {
      $0.recognizedText = text
      $0.readAt = .now
    }
  }

  func setDescription(_ text: String, model: String?, for id: AttachmentSnowflake) {
    let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return }
    // paid for: written at once, not after a pause
    update(id, saveDelay: .zero) {
      $0.modelDescription = text
      $0.describedAt = .now
      $0.model = model
    }
  }

  /// The image's text from the store, or read now with Vision and kept.
  func recognizedText(for attachment: DiscordChannel.Message.Attachment) async -> String? {
    if let text = knowledge(for: attachment.id)?.recognizedText { return text }
    guard let data = try? await MessageIntelligenceSheet.imageData(attachment) else { return nil }
    let text = await MessageIntelligenceSheet.recognizedText(in: data)
    setRecognizedText(text, for: attachment.id)
    return knowledge(for: attachment.id)?.recognizedText
  }

  var count: Int { all.count }

  func removeAll() {
    records = [:]
    try? FileManager.default.removeItem(at: url)
  }

  private func update(
    _ id: AttachmentSnowflake, saveDelay: Duration = .seconds(1),
    _ change: (inout ImageKnowledge) -> Void
  ) {
    var records = all
    var record = records[id.rawValue] ?? ImageKnowledge()
    change(&record)
    guard records[id.rawValue] != record else { return }
    records[id.rawValue] = record
    self.records = records
    scheduleSave(after: saveDelay)
  }

  @ObservationIgnored private var saveTask: Task<Void, Never>?

  /// Writes what's waiting now, at the end of indexing.
  func flush() {
    saveTask?.cancel()
    write()
  }

  /// Writes a moment after the last change, off the main thread: indexing
  /// changes many images in a row.
  private func scheduleSave(after delay: Duration) {
    saveTask?.cancel()
    guard delay > .zero else {
      write()
      return
    }
    saveTask = Task {
      try? await Task.sleep(for: delay)
      guard !Task.isCancelled else { return }
      write()
    }
  }

  private func write() {
    guard let records else { return }
    let url = url
    Self.diskQueue.async {
      guard let data = try? JSONEncoder().encode(records) else { return }
      try? FileManager.default.createDirectory(
        at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
      #if os(iOS)
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
      #else
        try? data.write(to: url, options: .atomic)
      #endif
    }
  }

  private static let diskQueue = DispatchQueue(label: "Aicord.ImageKnowledge.disk", qos: .utility)
}
