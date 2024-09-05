//
//  CanvasCardCompact.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-04.
//

import SwiftUI

struct CanvasCardCompact: View {
  var isActivate: Bool
  var order: Int
  var title: String
  var description: String
  var text: Binding<String>

  @State private var isAnimating = false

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
    .overlay(
      RoundedRectangle(cornerRadius: 6)
        .stroke(.secondary, lineWidth: isActivate ? 2 : 0)
    )
    .overlay(alignment: .topTrailing) {
      Image(systemName: "\(order).circle.fill")
        .foregroundStyle(.tint)
        .font(.title)
        .padding(6)
        .frame(width: .infinity, height: .infinity)
        .scaleEffect(isAnimating ? 1.1 : 0.95)
    }
    .animation(
      Animation.smooth(duration: 1).repeatForever(autoreverses: true), value: isAnimating
    )
    .onChange(of: isActivate) { newValue in
      isAnimating = newValue
    }
    .onAppear {
      isAnimating = isActivate
    }
  }
}

#Preview {
  HStack {
    CanvasCardCompact(
      isActivate: false, order: 2, title: "Problems", description: "List your top 1-3 problems",
      text: .constant("")
    )
    .padding()
    .frame(width: 240, height: 200)

    CanvasCardCompact(
      isActivate: true, order: 1, title: "Problems", description: "List your top 1-3 problems",
      text: .constant("")
    )
    .padding()
    .frame(width: 240, height: 200)
  }
}
