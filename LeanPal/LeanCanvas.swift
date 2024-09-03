//
//  LeanCanvas.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-03.
//

import SwiftUI

struct LeanCanvas: View {
  @State private var problem = ""
  @State private var existingAlternatives = ""
  @State private var solution = ""
  @State private var uniqueValueProposition = ""
  @State private var unfairAdvantage = ""
  @State private var customerSegments = ""
  @State private var earlyAdopters = ""
  @State private var keyMetrics = ""
  @State private var highLevelConcept = ""
  @State private var channels = ""
  @State private var costStructure = ""
  @State private var revenueStreams = ""

  @State private var problemDescription = "List your top 1-3 problems."
  @State private var existingAlternativesDescription = "List how these problems are solved today."
  @State private var solutionDescription = "Outline a possible solution for each problem."
  @State private var uniqueValuePropositionDescription =
    "Single, clear, compelling message that states why you are different and worth paying attention."
  @State private var unfairAdvantageDescription =
    "Something that cannot easily be bought or copied."
  @State private var customerSegmentsDescription = "List your target and users."
  @State private var earlyAdoptersDescription = "List the characteristics of your ideal customers."
  @State private var keyMetricsDescription =
    "List the key numbers that tell you how your business is doing."
  @State private var highLevelConceptDescription =
    "List your X for Y analagy (e.g. YouTube = Flickr for videos)"
  @State private var channelsDescription = "List your path to customer (inbound or outbound)."
  @State private var costStructureDescription = "List your fixed and variable costs."
  @State private var revenueStreamsDescription = "List your sources of revenue."

  let span = 1
  let count = 5
  var body: some View {
    VStack(spacing: 12) {
      HStack(spacing: 12) {
        comboCard(
          title1: "Problem", description1: problemDescription, text1: $problem,
          title2: "Existing Alternatives", description2: existingAlternativesDescription,
          text2: $existingAlternatives
        )

        VStack(spacing: 0) {
          compactCard(title: "Solution", description: solutionDescription, text: $solution)

            .padding(.bottom)
          compactCard(title: "Key Metrics", description: keyMetricsDescription, text: $keyMetrics)
        }

        comboCard(
          title1: "Unique Value Proposition", description1: uniqueValuePropositionDescription,
          text1: $uniqueValueProposition,
          title2: "High Level Concept", description2: highLevelConceptDescription,
          text2: $highLevelConcept
        )

        VStack(spacing: 0) {
          compactCard(
            title: "Unfair Advantage", description: unfairAdvantageDescription,
            text: $unfairAdvantage
          )
          .padding(.bottom)
          compactCard(title: "Channels", description: channelsDescription, text: $channels)
        }

        comboCard(
          title1: "Customer Segments", description1: customerSegmentsDescription,
          text1: $customerSegments,
          title2: "Early Adopters", description2: earlyAdoptersDescription,
          text2: $earlyAdopters
        )

      }
      .containerRelativeFrame(
        .vertical, count: 3, span: 2, spacing: 48.0)

      HStack(spacing: 12) {
        compactCard(
          title: "Cost Structure", description: costStructureDescription, text: $costStructure
        )
        compactCard(
          title: "Revenue Streams", description: revenueStreamsDescription, text: $revenueStreams
        )
      }
      .containerRelativeFrame(
        .vertical, count: 3, span: 1, spacing: 48.0)
    }
    .padding()
        .frame(minHeight: 550)
  }
}

extension LeanCanvas {
  func compactCard(title: String, description: String, text: Binding<String>) -> some View {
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
  }

  func comboCard(
    title1: String, description1: String, text1: Binding<String>,
    title2: String, description2: String, text2: Binding<String>
  ) -> some View {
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
  }
}

#Preview {
  LeanCanvas()
}
