//
//  LiveText.swift
//  Aicord
//
//  Live Text on an image open in the attachment viewer: selecting and copying
//  its text, Look Up, and links, dates and codes in it, through VisionKit on
//  this device. An image is analyzed only while it's open, never in the
//  background; the text it finds goes to ImageKnowledgeStore, so indexing the
//  channel later doesn't read it again. Also the description an API model
//  wrote earlier, shown over the image.
//

import AicordKit
import SwiftUI
import VisionKit

@MainActor
final class LiveTextController: NSObject {
  #if os(iOS)
    let interaction = ImageAnalysisInteraction()
  #else
    let overlay = ImageAnalysisOverlayView()
  #endif

  private weak var view: AnimatedImagePlayerView?
  private var task: Task<Void, Never>?

  private static let analyzer = ImageAnalyzer()

  override init() {
    super.init()
    #if os(iOS)
      interaction.delegate = self
      interaction.preferredInteractionTypes = .automatic
      interaction.isSupplementaryInterfaceHidden = false
    #else
      overlay.delegate = self
      overlay.preferredInteractionTypes = .automatic
      overlay.autoresizingMask = [.width, .height]
    #endif
  }

  func attach(to view: AnimatedImagePlayerView) {
    self.view = view
    #if os(iOS)
      view.addInteraction(interaction)
    #else
      overlay.frame = view.bounds
      view.addSubview(overlay)
    #endif
  }

  /// Whether a click or touch at `point` (in the image view) lands on text
  /// or another item Live Text handles, so the viewer's own gestures stay out.
  func handles(_ point: CGPoint) -> Bool {
    #if os(iOS)
      interaction.analysis != nil && interaction.hasInteractiveItem(at: point)
    #else
      overlay.analysis != nil
        && (overlay.hasInteractiveItem(at: overlay.convert(point, from: view))
          || overlay.hasActiveTextSelection)
    #endif
  }

  /// Analyzes what the view shows now. Call once the image is on screen.
  func analyze(_ media: DiscordMedia) {
    reset()
    guard ImageAnalyzer.isSupported, let image = view?.stillImage else { return }
    let attachmentId = (media as? DiscordChannel.Message.Attachment)?.id
    task = Task { [weak self] in
      let configuration = ImageAnalyzer.Configuration([.text, .machineReadableCode, .visualLookUp])
      guard
        let analysis = try? await Self.analyzer.analyze(
          image, orientation: .up, configuration: configuration),
        !Task.isCancelled, let self, self.view?.stillImage === image
      else { return }
      self.show(analysis)
      // the text is there anyway: kept so indexing doesn't read it again
      if let attachmentId,
        ImageKnowledgeStore.shared.knowledge(for: attachmentId)?.recognizedText == nil
      {
        ImageKnowledgeStore.shared.setRecognizedText(analysis.transcript, for: attachmentId)
      }
    }
  }

  func reset() {
    task?.cancel()
    task = nil
    show(nil)
  }

  private func show(_ analysis: ImageAnalysis?) {
    #if os(iOS)
      interaction.analysis = analysis
    #else
      overlay.analysis = analysis
    #endif
  }
}

// the image fills its view: the viewer sizes the view to the picture
#if os(iOS)
  extension LiveTextController: ImageAnalysisInteractionDelegate {
    func contentsRect(for interaction: ImageAnalysisInteraction) -> CGRect {
      CGRect(x: 0, y: 0, width: 1, height: 1)
    }
  }
#else
  extension LiveTextController: ImageAnalysisOverlayViewDelegate {
    func contentsRect(for overlayView: ImageAnalysisOverlayView) -> CGRect {
      CGRect(x: 0, y: 0, width: 1, height: 1)
    }
  }
#endif

/// The description an API model wrote for the image, when there is one,
/// over the bottom of the viewer. Two lines; the whole text on a click.
struct SavedImageDescription: View {
  let media: DiscordMedia
  @State private var expanded = false

  var body: some View {
    if let attachment = media as? DiscordChannel.Message.Attachment,
      let knowledge = ImageKnowledgeStore.shared.knowledge(for: attachment.id),
      let description = knowledge.modelDescription
    {
      Button {
        withAnimation(.snappy) { expanded.toggle() }
      } label: {
        Label {
          Text(description)
            .lineLimit(expanded ? nil : 2)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        } icon: {
          Image(systemName: "text.below.photo")
        }
        .font(.callout)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .glassEffect(.regular, in: .rect(cornerRadius: 16))
      .frame(maxWidth: 520, alignment: .leading)
      .help(
        knowledge.model.map { String(localized: "Description by \($0), kept on this device") }
          ?? String(localized: "Description kept on this device"))
      .accessibilityLabel(Text("Image description: \(description)"))
    }
  }
}
