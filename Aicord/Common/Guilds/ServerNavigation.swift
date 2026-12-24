//
//  ServerNavigation.swift
//  Aicord
//

import SwiftUI

#if os(iOS)
  import AicordKit

  /// A place's channel list with the server picker the user chose: the server column
  /// beside it, which swipes away and back, or the server's name above it.
  struct ServerNavigation<Content: View>: View {
    /// Whether this view shows the server's name in top style. On iPad the toolbar does.
    var showsTopHeader: Bool
    @ViewBuilder var content: Content

    @AppStorage(ServerPickerPreferences.styleKey) private var style = ServerPickerStyle.column
    @AppStorage(ServerPickerPreferences.columnHiddenKey) private var columnHidden = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appState) private var appState
    @State private var columnFrame: CGRect?

    private static var columnWidth: CGFloat { 65 }
    /// How far from the left edge a swipe starts to bring the column back.
    private static var edgeWidth: CGFloat { 24 }
    private static var exclusionKey: String { "ServerColumn" }

    var body: some View {
      switch style {
      case .column:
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
      case .top:
        VStack(spacing: 0) {
          if showsTopHeader {
            ServerSwitcherButton()
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(.horizontal, 16)
              .padding(.vertical, 8)
          }
          content
        }
      }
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

  /// The open server's name with a chevron; opens the server grid.
  struct ServerSwitcherButton: View {
    @Environment(\.appState) private var appState
    @Environment(\.gateway) private var gw
    @Environment(\.userInterfaceIdiom) private var idiom
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showsGrid = false

    /// The layout of the phone's tabs, as `RootView` picks it: iPhone, or a narrow iPad window.
    private var isCompact: Bool { idiom == .phone || sizeClass == .compact }

    private var guild: Guild? {
      appState.selectedGuild.flatMap { gw.user.guilds[$0] }
    }

    var body: some View {
      Button {
        ImpactGenerator.impact(style: .light)
        showsGrid = true
      } label: {
        HStack(spacing: 6) {
          VStack(alignment: .leading, spacing: 2) {
            Text(guild?.name ?? String(localized: "Direct Messages"))
              .font(isCompact ? .title3 : .title2)
              .bold()
              .lineLimit(1)
              .minimumScaleFactor(0.8)
            if isCompact, let count = guild?.member_count {
              Text("\(count) members")
                .font(.caption)
                .foregroundStyle(.secondary)
            }
          }
          Image(systemName: "chevron.down")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
        }
        .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .accessibilityHint(Text("Choose a server"))
      .popover(isPresented: $showsGrid) {
        ServerGridSheet(isCompact: isCompact)
          .frame(
            minWidth: isCompact ? nil : 380, idealWidth: 420,
            minHeight: isCompact ? nil : 480, idealHeight: 620
          )
          .presentationDetents([.medium, .large])
          .presentationDragIndicator(.visible)
      }
    }
  }
#endif

#if os(iOS)
  /// Appearance setting: where servers are picked.
  struct ServerPickerSettings: View {
    @AppStorage(ServerPickerPreferences.styleKey) private var style = ServerPickerStyle.column

    var body: some View {
      Section {
        Picker("Server Selection", selection: $style) {
          ForEach(ServerPickerStyle.allCases) { style in
            Text(style.title).tag(style)
          }
        }
      } header: {
        Text("Servers")
      } footer: {
        Text(
          "Column shows your servers in a bar beside the channels; swipe it to the left to hide it and in from the edge to bring it back. Top shows the server's name above the channels and opens a grid of your servers."
        )
      }
    }
  }
#endif

/// The sidebar's title on iPad and Mac: the server's name, or on iPad in top style the button
/// that opens the grid.
struct ServerTitle: View {
  var name: String?
  #if os(iOS)
    @AppStorage(ServerPickerPreferences.styleKey) private var style = ServerPickerStyle.column
  #endif

  var body: some View {
    #if os(iOS)
      if style == .top {
        ServerSwitcherButton()
      } else {
        title
      }
    #else
      title
    #endif
  }

  private var title: some View {
    Text(name ?? String(localized: "Direct Messages"))
      .font(.title2)
      .bold()
  }
}
