//
//  CanvasCardCombo.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-04.
//

import SwiftUI

struct CanvasCardCombo: View {
  var isActivate: Bool

  var order: Int

  var title1: String
  var description1: String
  var text1: Binding<String>

  var title2: String
  var description2: String
  var text2: Binding<String>

  @State private var isAnimating = false

  var body: some View {
    GroupBox {
      VStack(alignment: .leading) {
        Text(title1)
          .font(.headline)
        Text(description1)
          .foregroundColor(.secondary)
          .lineLimit(nil)
        TextEditor(text: text1)
          .scrollDisabled(true)
      }
      .padding(6)
      .padding(.bottom)

      Spacer()

      VStack(alignment: .leading) {
        Text(title2)
          .font(.headline)
        Text(description2)
          .foregroundColor(.secondary)
          .lineLimit(nil)
        TextEditor(text: text2)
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
    CanvasCardCombo(
      isActivate: false,
      order: 2,
      title1: "Customer Segments", description1: "List your target and users.",
      text1: .constant(""),
      title2: "Early Adopters", description2: "List the characteristics of your ideal customers.",
      text2: .constant("")
    )
    .padding()
    .frame(width: 240, height: 400)

    CanvasCardCombo(
      isActivate: true,
      order: 1,
      title1: "Customer Segments", description1: "List your target and users.",
      text1: .constant(""),
      title2: "Early Adopters", description2: "List the characteristics of your ideal customers.",
      text2: .constant("")
    )
    .padding()
    .frame(width: 240, height: 400)
  }
}
