//
//  CanvasCardCompact.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-04.
//

import SwiftUI

struct CanvasCardCompact: View {
  var order: Int
  var title: String
  var description: String
  var text: Binding<String>

  var body: some View {
    GroupBox {
      VStack(alignment: .leading) {
        Text(title)
          .font(.headline)
        Text(description)
          .foregroundColor(.secondary)
          .lineLimit(nil)
        TextEditor(text: text)
          .scrollDisabled(true)
      }
      .padding(6)
    }
    .frame(minWidth: 200)
    .overlay(alignment: .topTrailing) {
      Image(systemName: "\(order).circle.fill")
        .foregroundStyle(.tint)
        .font(.title)
        .padding(6)
        .frame(width: .infinity, height: .infinity)
    }
  }
}

#Preview {
  CanvasCardCompact(
    order: 1, title: "Problems", description: "List your top 1-3 problems", text: .constant("")
  )
  .padding()
  .frame(width: 240, height: 200)
}
