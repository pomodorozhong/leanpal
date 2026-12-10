//
//  LeanCanvas.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-03.
//

import SwiftUI
import UniformTypeIdentifiers
import os

/// The exported JSON file, handed to `fileExporter`.
struct CanvasDocument: FileDocument {
  static var readableContentTypes: [UTType] { [.json] }

  var data: Data

  init(data: Data) {
    self.data = data
  }

  init(configuration: ReadConfiguration) throws {
    guard let data = configuration.file.regularFileContents else {
      throw CocoaError(.fileReadCorruptFile)
    }
    self.data = data
  }

  func fileWrapper(configuration _: WriteConfiguration) throws -> FileWrapper {
    FileWrapper(regularFileWithContents: data)
  }
}

struct LeanCanvas: View {
  @Environment(\.managedObjectContext) private var viewContext
  let item: Item
  /// Deletes this canvas. The parent owns the selection, so it does the deleting.
  let onDelete: () -> Void
  
  @State private var fields: CanvasFields
  @State private var showingExporter = false
  @State private var showingImporter = false
  @State private var document: CanvasDocument?
  /// A file read by Import that would replace sections with content, waiting for confirmation.
  @State private var pendingImport: CanvasJSON.ImportedCanvas?
  @State private var errorAlert: ErrorAlert?
  /// Autosave runs on every keystroke, so only its first failure is shown; later ones are logged.
  @State private var hasReportedSaveFailure = false

  init(item: Item, onDelete: @escaping () -> Void = {}) {
    self.item = item
    self.onDelete = onDelete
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
  let highLevelConceptDescription = "List your X for Y analogy (e.g. YouTube = Flickr for videos)"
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
      
      Button(role: .destructive, action: onDelete) {
        Image(systemName: "trash")
        Text("Delete")
      }
    }
    .fileExporter(
      isPresented: $showingExporter, document: document, contentType: .json,
      defaultFilename: CanvasJSON.suggestedFileName(forTitle: fields.title)
    ) { result in
      if case let .failure(error) = result, !error.isUserCancellation {
        errorAlert = ErrorAlert(title: "Couldn't export the canvas", error: error)
      }
    }
    .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json]) { result in
      switch result {
      case let .success(url):
        importCanvas(url: url)
      case let .failure(error):
        if !error.isUserCancellation {
          errorAlert = ErrorAlert(title: "Couldn't import the file", error: error)
        }
      }
    }
    .confirmationDialog(
      "Replace this canvas with the imported file?",
      isPresented: Binding(
        get: { pendingImport != nil },
        set: { if !$0 { pendingImport = nil } }),
      presenting: pendingImport
    ) { imported in
      Button("Replace", role: .destructive) { fields = imported.applied(to: fields) }
      Button("Cancel", role: .cancel) {}
    } message: { _ in
      Text("Every section is replaced by the file's contents, and sections the file leaves out are cleared.")
    }
    .errorAlert($errorAlert)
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

  private func saveData() {
    guard fields.apply(to: item), viewContext.hasChanges else { return }

    do {
      try viewContext.save()
    } catch {
      // The edits stay in the context and in `fields`, so the next change retries the save.
      Logger.persistence.error("Couldn't save the canvas: \(error)")
      if !hasReportedSaveFailure {
        hasReportedSaveFailure = true
        errorAlert = ErrorAlert(title: "Couldn't save your changes", error: error)
      }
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
    do {
      document = CanvasDocument(data: try CanvasJSON.export(fields))
      showingExporter = true
    } catch {
      errorAlert = ErrorAlert(title: "Couldn't export the canvas", error: error)
    }
  }

  func importCanvas(url: URL) {
    let isScoped = url.startAccessingSecurityScopedResource()
    defer { if isScoped { url.stopAccessingSecurityScopedResource() } }

    do {
      let imported = try CanvasJSON.decode(try Data(contentsOf: url))
      if imported.overwritesContent(of: fields) {
        pendingImport = imported
      } else {
        fields = imported.applied(to: fields)
      }
    } catch {
      errorAlert = ErrorAlert(title: "Couldn't import \(url.lastPathComponent)", error: error)
    }
  }
}

private extension Error {
  var isUserCancellation: Bool {
    (self as? CocoaError)?.code == .userCancelled
  }
}

#Preview {
  LeanCanvas(item: Item())
}
