//
//  LeanCanvas.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-03.
//

import SwiftUI
import UniformTypeIdentifiers

struct CanvasData: Codable {
  var problem: String
  var existingAlternatives: String
  var solution: String
  var uniqueValueProposition: String
  var unfairAdvantage: String
  var customerSegments: String
  var earlyAdopters: String
  var keyMetrics: String
  var highLevelConcept: String
  var channels: String
  var costStructure: String
  var revenueStreams: String
}

struct CanvasDocument: FileDocument {
  static var readableContentTypes: [UTType] { [.json] }

  var text: String

  init(text: String) {
    self.text = text
  }

  init(configuration: ReadConfiguration) throws {
    guard let data = configuration.file.regularFileContents,
          let string = String(data: data, encoding: .utf8)
    else {
      throw CocoaError(.fileReadCorruptFile)
    }
    text = string
  }

  func fileWrapper(configuration _: WriteConfiguration) throws -> FileWrapper {
    let data = text.data(using: .utf8)!
    return FileWrapper(regularFileWithContents: data)
  }
}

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

  @State private var forceUpdate = false
  @State private var showingExporter = false
  @State private var showingImporter = false
  @State private var document: CanvasDocument?

  let problemDescription = "List your top 1-3 problems."
  let existingAlternativesDescription = "List how these problems are solved today."
  let solutionDescription = "Outline a possible solution for each problem."
  let uniqueValuePropositionDescription =
    "Single, clear, compelling message that states why you are different and worth paying attention."
  let unfairAdvantageDescription = "Something that cannot easily be bought or copied."
  let customerSegmentsDescription = "List your target and users."
  let earlyAdoptersDescription = "List the characteristics of your ideal customers."
  let keyMetricsDescription = "List the key numbers that tell you how your business is doing."
  let highLevelConceptDescription = "List your X for Y analagy (e.g. YouTube = Flickr for videos)"
  let channelsDescription = "List your path to customer (inbound or outbound)."
  let costStructureDescription = "List your fixed and variable costs."
  let revenueStreamsDescription = "List your sources of revenue."

  let span = 1
  let count = 5

  var body: some View {
    VStack(spacing: 12) {
      HStack(spacing: 12) {
        comboCard(
          order: 2,
          title1: "Problem", description1: problemDescription, text1: $problem,
          title2: "Existing Alternatives", description2: existingAlternativesDescription, text2: $existingAlternatives
        )

        VStack(spacing: 0) {
          compactCard(order: 4, title: "Solution", description: solutionDescription, text: $solution)
            .padding(.bottom)
          compactCard(order: 8, title: "Key Metrics", description: keyMetricsDescription, text: $keyMetrics)
        }

        comboCard(
          order: 3,
          title1: "Unique Value Proposition", description1: uniqueValuePropositionDescription,
          text1: $uniqueValueProposition,
          title2: "High Level Concept", description2: highLevelConceptDescription,
          text2: $highLevelConcept
        )

        VStack(spacing: 0) {
          compactCard(order: 9, title: "Unfair Advantage", description: unfairAdvantageDescription, text: $unfairAdvantage)
            .padding(.bottom)
          compactCard(order: 5, title: "Channels", description: channelsDescription, text: $channels)
        }

        comboCard(
          order: 1,
          title1: "Customer Segments", description1: customerSegmentsDescription,
          text1: $customerSegments,
          title2: "Early Adopters", description2: earlyAdoptersDescription,
          text2: $earlyAdopters
        )
      }
      .containerRelativeFrame(.vertical, count: 3, span: 2, spacing: 48.0)

      HStack(spacing: 12) {
        compactCard(
          order: 7, title: "Cost Structure", description: costStructureDescription,
          text: $costStructure
        )
        compactCard(
          order: 6, title: "Revenue Streams", description: revenueStreamsDescription,
          text: $revenueStreams
        )
      }
      .containerRelativeFrame(
        .vertical, count: 3, span: 1, spacing: 48.0
      )
    }
    .padding()
    .frame(minHeight: 550)
    .toolbar {
      Button(action: {
        showingImporter.toggle()
      }) {
        Image(systemName: "square.and.arrow.down")
        Text("Import")
      }
      Button(action: {
        exportCanvas()
      }) {
        Image(systemName: "square.and.arrow.up")
        Text("Export")
      }
    }
    .fileExporter(isPresented: $showingExporter, document: document, contentType: .json) {
      result in
      switch result {
      case let .success(url):
        print("Saved to \(url)")
      case let .failure(error):
        print(error.localizedDescription)
      }
    }
    .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json]) {
      result in
      switch result {
      case let .success(url):
        importCanvas(url: url)
      case let .failure(error):
        print(error.localizedDescription)
      }
    }
  }
}

extension LeanCanvas {
  func exportCanvas() {
    let canvasData = [
      "Problem": problem,
      "Existing Alternatives": existingAlternatives,
      "Solution": solution,
      "Unique Value Proposition": uniqueValueProposition,
      "Unfair Advantage": unfairAdvantage,
      "Customer Segments": customerSegments,
      "Early Adopters": earlyAdopters,
      "Key Metrics": keyMetrics,
      "High Level Concept": highLevelConcept,
      "Channels": channels,
      "Cost Structure": costStructure,
      "Revenue Streams": revenueStreams,
    ]

    let jsonData = try? JSONSerialization.data(withJSONObject: canvasData, options: [])
    guard let jsonData = jsonData else {
      print("Failed to serialize canvas data to JSON.")
      return
    }

    let jsonString = String(data: jsonData, encoding: .utf8)
    document = CanvasDocument(text: jsonString ?? "")

    showingExporter = true
  }

  func importCanvas(url: URL) {
    guard let data = try? Data(contentsOf: url) else { return }

    // First, try to decode as CanvasData
    if let canvasData = try? JSONDecoder().decode(CanvasData.self, from: data) {
      // If successful, update the state
      problem = canvasData.problem
      existingAlternatives = canvasData.existingAlternatives
      solution = canvasData.solution
      uniqueValueProposition = canvasData.uniqueValueProposition
      unfairAdvantage = canvasData.unfairAdvantage
      customerSegments = canvasData.customerSegments
      earlyAdopters = canvasData.earlyAdopters
      keyMetrics = canvasData.keyMetrics
      highLevelConcept = canvasData.highLevelConcept
      channels = canvasData.channels
      costStructure = canvasData.costStructure
      revenueStreams = canvasData.revenueStreams
    } else {
      // If CanvasData decoding fails, try decoding as Dictionary
      if let jsonDict = try? JSONDecoder().decode([String: String].self, from: data) {
        problem = jsonDict["Problem"] ?? ""
        existingAlternatives = jsonDict["Existing Alternatives"] ?? ""
        solution = jsonDict["Solution"] ?? ""
        uniqueValueProposition = jsonDict["Unique Value Proposition"] ?? ""
        unfairAdvantage = jsonDict["Unfair Advantage"] ?? ""
        customerSegments = jsonDict["Customer Segments"] ?? ""
        earlyAdopters = jsonDict["Early Adopters"] ?? ""
        keyMetrics = jsonDict["Key Metrics"] ?? ""
        highLevelConcept = jsonDict["High Level Concept"] ?? ""
        channels = jsonDict["Channels"] ?? ""
        costStructure = jsonDict["Cost Structure"] ?? ""
        revenueStreams = jsonDict["Revenue Streams"] ?? ""
      } else {
        print("Failed to decode JSON data")
        return
      }
    }

    forceUpdate.toggle()
  }

  func compactCard(order: Int, title: String, description: String, text: Binding<String>)
    -> some View
  {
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

  func comboCard(
    order: Int,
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
  LeanCanvas()
}
