//
//  CanvasCardCombo.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-04.
//

import SwiftUI

struct CanvasCardCombo: View {
  var order: Int

  var title1: String
  var description1: String
  var text1: Binding<String>

  var title2: String
  var description2: String
  var text2: Binding<String>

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
  CanvasCardCombo(
    order: 1,
    title1: "Customer Segments", description1: "List your target and users.", text1: .constant(""),
    title2: "Early Adopters", description2: "List the characteristics of your ideal customers.",
    text2: .constant("")
  )
  .padding()
  .frame(width: 240, height: 400)
}
