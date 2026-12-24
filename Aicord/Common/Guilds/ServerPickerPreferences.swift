//
//  ServerPickerPreferences.swift
//  Aicord
//

import SwiftUI

enum ServerPickerPreferences {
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
