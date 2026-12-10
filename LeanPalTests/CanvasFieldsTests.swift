//
//  CanvasFieldsTests.swift
//  LeanPalTests
//

import CoreData
import Testing
@testable import LeanPal

@MainActor
struct CanvasFieldsTests {
  @Test func readsAnItemAndTreatsMissingValuesAsEmpty() {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    item.title = "Coffee cart"
    item.problem = "No coffee on campus"

    let fields = CanvasFields(item: item)

    #expect(fields.title == "Coffee cart")
    #expect(fields.problem == "No coffee on campus")
    #expect(fields.solution == "")
  }

  @Test func applyWritesEveryFieldAndSurvivesASave() throws {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    var fields = CanvasFields()
    fields.title = "T"
    fields.problem = "P"
    fields.existingAlternatives = "EA"
    fields.solution = "S"
    fields.uniqueValueProposition = "UVP"
    fields.unfairAdvantage = "UA"
    fields.customerSegments = "CS"
    fields.earlyAdopters = "EAd"
    fields.keyMetrics = "KM"
    fields.highLevelConcept = "HLC"
    fields.channels = "C"
    fields.costStructure = "CoS"
    fields.revenueStreams = "RS"

    fields.apply(to: item)
    try context.save()
    context.refreshAllObjects()

    #expect(CanvasFields(item: item) == fields)
  }

  @Test func applyingUnchangedValuesLeavesTheContextClean() throws {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    item.title = "Saved"
    try context.save()

    CanvasFields(item: item).apply(to: item)

    #expect(!context.hasChanges)
  }
}
