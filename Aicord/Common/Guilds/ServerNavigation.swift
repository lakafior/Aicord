//
//  ServerNavigation.swift
//  Aicord
//

import SwiftUI

#if os(iOS)
  import AicordKit

  /// A place's channel list with the server column beside it. A swipe to the left hides
  /// the column and one in from the left edge brings it back.
  struct ServerNavigation<Content: View>: View {
    @ViewBuilder var content: Content

    @AppStorage(ServerPickerPreferences.columnHiddenKey) private var columnHidden = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appState) private var appState
    @State private var columnFrame: CGRect?

    private static var columnWidth: CGFloat { 65 }
    /// How far from the left edge a swipe starts to bring the column back.
    private static var edgeWidth: CGFloat { 24 }
    private static var exclusionKey: String { "ServerColumn" }

    var body: some View {
      HStack(spacing: 0) {
        if !columnHidden {
          GuildScrollBar()
            .scrollIndicators(.hidden)
            .frame(width: Self.columnWidth)
            .simultaneousGesture(hideGesture)
            .onGeometryChange(for: CGRect.self) {
              $0.frame(in: .global)
            } action: {
              columnFrame = $0
              updateExclusion()
            }
            .onDisappear {
              columnFrame = nil
              updateExclusion()
            }
            .accessibilityAction(named: Text("Hide Servers")) { setHidden(true) }
            .transition(.move(edge: .leading))
        }
        content
          .simultaneousGesture(showGesture)
          .overlay(alignment: .leading) {
            if columnHidden { showHandle }
          }
      }
      .animation(reduceMotion ? nil : .smooth(duration: 0.3), value: columnHidden)
      // with the chat open the edge swipe belongs to the chat's way back
      .onChange(of: appState.chatOpen) { updateExclusion() }
    }

    private func updateExclusion() {
      SlideoverExclusion.set(appState.chatOpen ? nil : columnFrame, for: Self.exclusionKey)
    }

    private func setHidden(_ hidden: Bool) {
      columnHidden = hidden
      ImpactGenerator.impact(style: .light)
    }

    /// A swipe to the left on the column hides it.
    private var hideGesture: some Gesture {
      DragGesture(minimumDistance: 24)
        .onEnded { drag in
          let across = abs(drag.translation.height)
          if drag.translation.width < -50, abs(drag.translation.width) > across * 1.5 {
            setHidden(true)
          }
        }
    }

    /// A swipe to the right that starts at the left edge brings it back.
    private var showGesture: some Gesture {
      DragGesture(minimumDistance: 24)
        .onEnded { drag in
          guard columnHidden, drag.startLocation.x < Self.edgeWidth else { return }
          let across = abs(drag.translation.height)
          if drag.translation.width > 50, drag.translation.width > across * 1.5 {
            setHidden(false)
          }
        }
    }

    /// A small tab at the edge: it shows there is a column to bring back, and it taps.
    private var showHandle: some View {
      Button {
        setHidden(false)
      } label: {
        Capsule()
          .fill(.secondary.opacity(0.6))
          .frame(width: 4, height: 36)
          .padding(.leading, 3)
          .frame(width: 22, height: 64, alignment: .leading)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(Text("Show Servers"))
      .transition(.opacity)
    }
  }
#endif
