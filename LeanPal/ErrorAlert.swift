//
//  ErrorAlert.swift
//  LeanPal
//

import SwiftUI

/// An error to show the user in an alert.
struct ErrorAlert: Equatable {
  var title: String
  var message: String

  init(title: String, message: String) {
    self.title = title
    self.message = message
  }

  init(title: String, error: Error) {
    self.title = title
    message = error.localizedDescription
  }
}

extension View {
  /// Shows `alert` while it is set, with a single OK button that clears it.
  func errorAlert(_ alert: Binding<ErrorAlert?>) -> some View {
    self.alert(
      alert.wrappedValue?.title ?? "",
      isPresented: Binding(
        get: { alert.wrappedValue != nil },
        set: { if !$0 { alert.wrappedValue = nil } }),
      presenting: alert.wrappedValue
    ) { _ in
      Button("OK") {}
    } message: { alert in
      Text(alert.message)
    }
  }
}
