//
//  ServerPickerPreferences.swift
//  Aicord
//

import SwiftUI

/// Where the server picker lives on iPhone and iPad.
enum ServerPickerStyle: String, CaseIterable, Identifiable {
  /// A bar of server icons beside the channel list.
  case column
  /// The server's name above the channel list, opening a grid of servers.
  case top

  var id: String { rawValue }

  var title: LocalizedStringKey {
    switch self {
    case .column: "Column"
    case .top: "Top"
    }
  }
}

enum ServerPickerPreferences {
  static let styleKey = "Aicord.ServerPicker.Style"
  static let columnHiddenKey = "Aicord.ServerPicker.ColumnHidden"
}

#if os(iOS)
  /// Screen areas where a horizontal swipe belongs to a control and must not
  /// slide the chat over (see `SlideoverDoubleView`).
  @MainActor
  enum SlideoverExclusion {
    private static var zones: [String: CGRect] = [:]

    static func set(_ rect: CGRect?, for key: String) {
      zones[key] = rect
    }

    static func contains(_ point: CGPoint) -> Bool {
      zones.values.contains { $0.contains(point) }
    }
  }
#endif
