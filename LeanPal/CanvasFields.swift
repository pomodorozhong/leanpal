//
//  CanvasFields.swift
//  LeanPal
//

import Foundation

/// A value copy of one canvas: its title and its 12 section fields.
///
/// `LeanCanvas` edits this value and writes it back to the `Item` when it changes.
struct CanvasFields: Equatable {
  var title = ""
  var problem = ""
  var existingAlternatives = ""
  var solution = ""
  var uniqueValueProposition = ""
  var unfairAdvantage = ""
  var customerSegments = ""
  var earlyAdopters = ""
  var keyMetrics = ""
  var highLevelConcept = ""
  var channels = ""
  var costStructure = ""
  var revenueStreams = ""
}

extension CanvasFields {
  init(item: Item) {
    title = item.title ?? ""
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
  }

  /// Copies these values into `item`, touching only the attributes that differ
  /// (a missing value counts as empty), so an unchanged canvas leaves the
  /// context without changes.
  ///
  /// Does nothing and returns `false` when `item` has been deleted, so a late
  /// edit can never write to a deleted canvas.
  @discardableResult
  func apply(to item: Item) -> Bool {
    guard !item.isDeleted, item.managedObjectContext != nil else { return false }
    func set(_ keyPath: ReferenceWritableKeyPath<Item, String?>, _ value: String) {
      if (item[keyPath: keyPath] ?? "") != value { item[keyPath: keyPath] = value }
    }
    set(\.title, title)
    set(\.problem, problem)
    set(\.existingAlternatives, existingAlternatives)
    set(\.solution, solution)
    set(\.uniqueValueProposition, uniqueValueProposition)
    set(\.unfairAdvantage, unfairAdvantage)
    set(\.customerSegments, customerSegments)
    set(\.earlyAdopters, earlyAdopters)
    set(\.keyMetrics, keyMetrics)
    set(\.highLevelConcept, highLevelConcept)
    set(\.channels, channels)
    set(\.costStructure, costStructure)
    set(\.revenueStreams, revenueStreams)
    return true
  }
}

extension CanvasFields {
  /// The step of the guided workflow to highlight: the first section, in workflow
  /// order, that is still empty, or nil when every section is filled. A section
  /// holding only spaces or new lines counts as empty.
  ///
  /// Steps: 1 Customer Segments and Early Adopters, 2 Problem and Existing
  /// Alternatives, 3 Unique Value Proposition and High Level Concept, 4 Solution,
  /// 5 Channels, 6 Revenue Streams, 7 Cost Structure, 8 Key Metrics, 9 Unfair Advantage.
  var activeStep: Int? {
    let steps: [[String]] = [
      [customerSegments, earlyAdopters],
      [problem, existingAlternatives],
      [uniqueValueProposition, highLevelConcept],
      [solution],
      [channels],
      [revenueStreams],
      [costStructure],
      [keyMetrics],
      [unfairAdvantage],
    ]
    let isBlank = { (text: String) in text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    return steps.firstIndex { $0.contains(where: isBlank) }.map { $0 + 1 }
  }
}

extension Item {
  /// Shown for a canvas whose title is empty.
  static let untitledName = "Untitled Canvas"

  /// The title to show in lists: the trimmed title, or `untitledName` when it is blank.
  var displayTitle: String {
    let trimmed = (title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? Item.untitledName : trimmed
  }
}
