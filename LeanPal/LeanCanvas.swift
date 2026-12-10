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
  @Environment(\.managedObjectContext) private var viewContext
  @Environment(\.dismiss) private var dismiss
  let item: Item
  
  @State private var fields: CanvasFields
  @State private var forceUpdate = false
  @State private var showingExporter = false
  @State private var showingImporter = false
  @State private var document: CanvasDocument?

  init(item: Item) {
    self.item = item
    _fields = State(initialValue: CanvasFields(item: item))
  }

  let problemDescription = "List your top 1-3 problems."
  let existingAlternativesDescription = "List how these problems are solved today."
  let solutionDescription = "Outline a possible solution for each problem."
  let uniqueValuePropositionDescription =
    "Single, clear, compelling message that states why you are different and worth paying attention."
  let unfairAdvantageDescription = "Something that cannot easily be bought or copied."
  let customerSegmentsDescription = "List your target customers and users."
  let earlyAdoptersDescription = "List the characteristics of your ideal customers."
  let keyMetricsDescription = "List the key numbers that tell you how your business is doing."
  let highLevelConceptDescription = "List your X for Y analagy (e.g. YouTube = Flickr for videos)"
  let channelsDescription = "List your path to customer (inbound or outbound)."
  let costStructureDescription = "List your fixed and variable costs."
  let revenueStreamsDescription = "List your sources of revenue."

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      TextField("Title", text: $fields.title, prompt: Text(Item.untitledName))
        .font(.title)
        .textFieldStyle(.plain)
        .accessibilityLabel("Canvas title")

      // The cards share the height left under the title: two thirds for the
      // top rows, one third for Cost Structure and Revenue Streams.
      GeometryReader { geometry in
        let rowSpacing: CGFloat = 12
        let available = max(geometry.size.height - rowSpacing, 0)
        VStack(spacing: rowSpacing) {
          topRows
            .frame(height: available * 2 / 3)
          bottomRow
            .frame(height: available / 3)
        }
      }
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
      
      Button(role: .destructive, action: deleteItem) {
        Image(systemName: "trash")
        Text("Delete")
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
    .onChange(of: fields) { saveData() }
  }
  
  private var topRows: some View {
    HStack(spacing: 12) {
      CanvasCardCombo(
        isActivate: isActive(order: 2),
        order: 2,
        title1: "Problem", description1: problemDescription, text1: $fields.problem,
        title2: "Existing Alternatives", description2: existingAlternativesDescription,
        text2: $fields.existingAlternatives
      )

      VStack(spacing: 0) {
        CanvasCardCompact(
          isActivate: isActive(order: 4), order: 4, title: "Solution",
          description: solutionDescription, text: $fields.solution
        )
        .padding(.bottom)
        CanvasCardCompact(
          isActivate: isActive(order: 8), order: 8, title: "Key Metrics",
          description: keyMetricsDescription, text: $fields.keyMetrics
        )
      }

      CanvasCardCombo(
        isActivate: isActive(order: 3),
        order: 3,
        title1: "Unique Value Proposition", description1: uniqueValuePropositionDescription,
        text1: $fields.uniqueValueProposition,
        title2: "High Level Concept", description2: highLevelConceptDescription,
        text2: $fields.highLevelConcept
      )

      VStack(spacing: 0) {
        CanvasCardCompact(
          isActivate: isActive(order: 9), order: 9, title: "Unfair Advantage",
          description: unfairAdvantageDescription, text: $fields.unfairAdvantage
        )
        .padding(.bottom)
        CanvasCardCompact(
          isActivate: isActive(order: 5), order: 5, title: "Channels",
          description: channelsDescription, text: $fields.channels
        )
      }

      CanvasCardCombo(
        isActivate: isActive(order: 1),
        order: 1,
        title1: "Customer Segments", description1: customerSegmentsDescription,
        text1: $fields.customerSegments,
        title2: "Early Adopters", description2: earlyAdoptersDescription,
        text2: $fields.earlyAdopters
      )
    }
  }

  private var bottomRow: some View {
    HStack(spacing: 12) {
      CanvasCardCompact(
        isActivate: isActive(order: 7), order: 7, title: "Cost Structure",
        description: costStructureDescription,
        text: $fields.costStructure
      )
      CanvasCardCompact(
        isActivate: isActive(order: 6), order: 6, title: "Revenue Streams",
        description: revenueStreamsDescription,
        text: $fields.revenueStreams
      )
    }
  }

  private func deleteItem() {
    withAnimation {
      viewContext.delete(item)
      
      do {
        try viewContext.save()
        dismiss()
      } catch {
        let nsError = error as NSError
        print("Unresolved error \(nsError), \(nsError.userInfo)")
      }
    }
  }

  private func saveData() {
    fields.apply(to: item)
    guard viewContext.hasChanges else { return }

    do {
      try viewContext.save()
    } catch {
      let nsError = error as NSError
      print("Unresolved error \(nsError), \(nsError.userInfo)")
    }
  }
}

extension LeanCanvas {
  func isActive(order: Int) -> Bool {
    var activate: Int
    if fields.customerSegments == "" || fields.earlyAdopters == "" {
      activate = 1
    } else if fields.problem == "" || fields.existingAlternatives == "" {
      activate = 2
    } else if fields.uniqueValueProposition == "" || fields.highLevelConcept == "" {
      activate = 3
    } else if fields.solution == "" {
      activate = 4
    } else if fields.channels == "" {
      activate = 5
    } else if fields.revenueStreams == "" {
      activate = 6
    } else if fields.costStructure == "" {
      activate = 7
    } else if fields.keyMetrics == "" {
      activate = 8
    } else if fields.unfairAdvantage == "" {
      activate = 9
    } else {
      activate = -1
    }

    return activate == order
  }

  func exportCanvas() {
    let canvasData = [
      "Problem": fields.problem,
      "Existing Alternatives": fields.existingAlternatives,
      "Solution": fields.solution,
      "Unique Value Proposition": fields.uniqueValueProposition,
      "Unfair Advantage": fields.unfairAdvantage,
      "Customer Segments": fields.customerSegments,
      "Early Adopters": fields.earlyAdopters,
      "Key Metrics": fields.keyMetrics,
      "High Level Concept": fields.highLevelConcept,
      "Channels": fields.channels,
      "Cost Structure": fields.costStructure,
      "Revenue Streams": fields.revenueStreams,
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
    if url.startAccessingSecurityScopedResource() {
      guard let data = try? Data(contentsOf: url) else {
        print("Failed to read Data from file")
        print("URL: \(url)")

        url.stopAccessingSecurityScopedResource()
        return
      }

      // First, try to decode as CanvasData
      if let canvasData = try? JSONDecoder().decode(CanvasData.self, from: data) {
        // If successful, update the state
        fields.problem = canvasData.problem
        fields.existingAlternatives = canvasData.existingAlternatives
        fields.solution = canvasData.solution
        fields.uniqueValueProposition = canvasData.uniqueValueProposition
        fields.unfairAdvantage = canvasData.unfairAdvantage
        fields.customerSegments = canvasData.customerSegments
        fields.earlyAdopters = canvasData.earlyAdopters
        fields.keyMetrics = canvasData.keyMetrics
        fields.highLevelConcept = canvasData.highLevelConcept
        fields.channels = canvasData.channels
        fields.costStructure = canvasData.costStructure
        fields.revenueStreams = canvasData.revenueStreams
      } else {
        // If CanvasData decoding fails, try decoding as Dictionary
        if let jsonDict = try? JSONDecoder().decode([String: String].self, from: data) {
          fields.problem = jsonDict["Problem"] ?? ""
          fields.existingAlternatives = jsonDict["Existing Alternatives"] ?? ""
          fields.solution = jsonDict["Solution"] ?? ""
          fields.uniqueValueProposition = jsonDict["Unique Value Proposition"] ?? ""
          fields.unfairAdvantage = jsonDict["Unfair Advantage"] ?? ""
          fields.customerSegments = jsonDict["Customer Segments"] ?? ""
          fields.earlyAdopters = jsonDict["Early Adopters"] ?? ""
          fields.keyMetrics = jsonDict["Key Metrics"] ?? ""
          fields.highLevelConcept = jsonDict["High Level Concept"] ?? ""
          fields.channels = jsonDict["Channels"] ?? ""
          fields.costStructure = jsonDict["Cost Structure"] ?? ""
          fields.revenueStreams = jsonDict["Revenue Streams"] ?? ""
        } else {
          print("Failed to decode JSON data")
          return
        }
      }

      forceUpdate.toggle()
      saveData()
    }
    url.stopAccessingSecurityScopedResource()
  }
}

#Preview {
  LeanCanvas(item: Item())
}
