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
  
  @State private var title: String = ""
  @State private var problem: String = ""
  @State private var existingAlternatives: String = ""
  @State private var solution: String = ""
  @State private var uniqueValueProposition: String = ""
  @State private var unfairAdvantage: String = ""
  @State private var customerSegments: String = ""
  @State private var earlyAdopters: String = ""
  @State private var keyMetrics: String = ""
  @State private var highLevelConcept: String = ""
  @State private var channels: String = ""
  @State private var costStructure: String = ""
  @State private var revenueStreams: String = ""

  @State private var forceUpdate = false
  @State private var showingExporter = false
  @State private var showingImporter = false
  @State private var document: CanvasDocument?
  @State private var isLoading = false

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
    VStack(spacing: 12) {
//      TextEditor(text: $title)
//        .font(.title)
//        .frame(height: 40)  // Limit height to approximate single line
//        .onChange(of: title) { saveData() }
//        .scrollDisabled(true)  // Prevent scrolling
//        .lineLimit(1)  // Limit to single line
//        .padding(.horizontal)
//        .padding(.top)  // Add top padding to maintain spacing
      
      HStack(spacing: 12) {
        CanvasCardCombo(
          isActivate: isActive(order: 2),
          order: 2,
          title1: "Problem", description1: problemDescription, text1: $problem,
          title2: "Existing Alternatives", description2: existingAlternativesDescription,
          text2: $existingAlternatives
        )

        VStack(spacing: 0) {
          CanvasCardCompact(
            isActivate: isActive(order: 4), order: 4, title: "Solution",
            description: solutionDescription, text: $solution
          )
          .padding(.bottom)
          CanvasCardCompact(
            isActivate: isActive(order: 8), order: 8, title: "Key Metrics",
            description: keyMetricsDescription, text: $keyMetrics
          )
        }

        CanvasCardCombo(
          isActivate: isActive(order: 3),
          order: 3,
          title1: "Unique Value Proposition", description1: uniqueValuePropositionDescription,
          text1: $uniqueValueProposition,
          title2: "High Level Concept", description2: highLevelConceptDescription,
          text2: $highLevelConcept
        )

        VStack(spacing: 0) {
          CanvasCardCompact(
            isActivate: isActive(order: 9), order: 9, title: "Unfair Advantage",
            description: unfairAdvantageDescription, text: $unfairAdvantage
          )
          .padding(.bottom)
          CanvasCardCompact(
            isActivate: isActive(order: 5), order: 5, title: "Channels",
            description: channelsDescription, text: $channels
          )
        }

        CanvasCardCombo(
          isActivate: isActive(order: 1),
          order: 1,
          title1: "Customer Segments", description1: customerSegmentsDescription,
          text1: $customerSegments,
          title2: "Early Adopters", description2: earlyAdoptersDescription,
          text2: $earlyAdopters
        )
      }
      .containerRelativeFrame(.vertical, count: 3, span: 2, spacing: 36.0)

      HStack(spacing: 12) {
        CanvasCardCompact(
          isActivate: isActive(order: 7), order: 7, title: "Cost Structure",
          description: costStructureDescription,
          text: $costStructure
        )
        CanvasCardCompact(
          isActivate: isActive(order: 6), order: 6, title: "Revenue Streams",
          description: revenueStreamsDescription,
          text: $revenueStreams
        )
      }
      .containerRelativeFrame(
        .vertical, count: 3, span: 1, spacing: 36.0
      )
    }
    .padding()
    .frame(minHeight: 550)
    .id(item.objectID) // Force SwiftUI to create a new view instance for each item
    .onAppear {
      loadData()
    }
    .onChange(of: item.objectID) { _ in
      loadData()
    }
    .onChange(of: title) { _ in if !isLoading { saveData() } }
    .onChange(of: problem) { _ in if !isLoading { saveData() } }
    .onChange(of: existingAlternatives) { _ in if !isLoading { saveData() } }
    .onChange(of: solution) { _ in if !isLoading { saveData() } }
    .onChange(of: uniqueValueProposition) { _ in if !isLoading { saveData() } }
    .onChange(of: unfairAdvantage) { _ in if !isLoading { saveData() } }
    .onChange(of: customerSegments) { _ in if !isLoading { saveData() } }
    .onChange(of: earlyAdopters) { _ in if !isLoading { saveData() } }
    .onChange(of: keyMetrics) { _ in if !isLoading { saveData() } }
    .onChange(of: highLevelConcept) { _ in if !isLoading { saveData() } }
    .onChange(of: channels) { _ in if !isLoading { saveData() } }
    .onChange(of: costStructure) { _ in if !isLoading { saveData() } }
    .onChange(of: revenueStreams) { _ in if !isLoading { saveData() } }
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

  private func loadData() {
    isLoading = true
    // Load data from CoreData
    title = item.title ?? "Untitled Canvas"
    problem = item.problem ?? ""
    existingAlternatives = item.existingAlternatives ?? ""
    solution = item.solution ?? ""
    uniqueValueProposition = item.uniqueValueProposition ?? ""
    unfairAdvantage = item.unfairAdvantage ?? ""
    customerSegments = item.customerSegments ?? ""
    earlyAdopters = item.earlyAdopters ?? ""
    keyMetrics = item.keyMetrics ?? ""
    highLevelConcept = item.highLevelConcept ?? ""
    channels = item.channels ?? ""
    costStructure = item.costStructure ?? ""
    revenueStreams = item.revenueStreams ?? ""
    // Reset loading flag after state updates are processed
    Task { @MainActor in
      isLoading = false
    }
  }
  
  private func saveData() {
    item.title = title
    item.problem = problem
    item.existingAlternatives = existingAlternatives
    item.solution = solution
    item.uniqueValueProposition = uniqueValueProposition
    item.unfairAdvantage = unfairAdvantage
    item.customerSegments = customerSegments
    item.earlyAdopters = earlyAdopters
    item.keyMetrics = keyMetrics
    item.highLevelConcept = highLevelConcept
    item.channels = channels
    item.costStructure = costStructure
    item.revenueStreams = revenueStreams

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
    if customerSegments == "" || earlyAdopters == "" {
      activate = 1
    } else if problem == "" || existingAlternatives == "" {
      activate = 2
    } else if uniqueValueProposition == "" || highLevelConcept == "" {
      activate = 3
    } else if solution == "" {
      activate = 4
    } else if channels == "" {
      activate = 5
    } else if revenueStreams == "" {
      activate = 6
    } else if costStructure == "" {
      activate = 7
    } else if keyMetrics == "" {
      activate = 8
    } else if unfairAdvantage == "" {
      activate = 9
    } else {
      activate = -1
    }

    return activate == order
  }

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
      saveData() // Save imported data to Core Data
    }
    url.stopAccessingSecurityScopedResource()
  }
}

#Preview {
  LeanCanvas(item: Item())
}
