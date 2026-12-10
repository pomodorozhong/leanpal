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

@MainActor
struct CanvasTitleTests {
  @Test func renamingThroughFieldsIsSavedAndShownInTheList() throws {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    item.title = "New Canvas"
    try context.save()

    var fields = CanvasFields(item: item)
    fields.title = "Coffee cart"
    fields.apply(to: item)
    try context.save()

    let request = Item.fetchRequest()
    let saved = try #require(try context.fetch(request).first)
    #expect(saved.title == "Coffee cart")
    #expect(saved.displayTitle == "Coffee cart")
  }

  @Test(arguments: [nil, "", "   ", "\n"])
  func blankTitlesShowAsUntitled(title: String?) {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    item.title = title
    #expect(item.displayTitle == Item.untitledName)
  }

  @Test func displayTitleTrimsSurroundingWhitespace() {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    item.title = "  Coffee cart \n"
    #expect(item.displayTitle == "Coffee cart")
  }
}

struct GuidedWorkflowTests {
  /// Every section filled, so tests can blank out the ones they need.
  private var complete: CanvasFields {
    var fields = CanvasFields()
    for section in CanvasJSON.sections { fields[keyPath: section.keyPath] = "x" }
    return fields
  }

  @Test func anEmptyCanvasStartsAtCustomerSegments() {
    #expect(CanvasFields().activeStep == 1)
  }

  @Test func aCompleteCanvasHighlightsNothing() {
    #expect(complete.activeStep == nil)
  }

  @Test(arguments: [
    (\CanvasFields.customerSegments, 1), (\.earlyAdopters, 1),
    (\.problem, 2), (\.existingAlternatives, 2),
    (\.uniqueValueProposition, 3), (\.highLevelConcept, 3),
    (\.solution, 4), (\.channels, 5), (\.revenueStreams, 6),
    (\.costStructure, 7), (\.keyMetrics, 8), (\.unfairAdvantage, 9),
  ] as [(WritableKeyPath<CanvasFields, String>, Int)])
  func theFirstEmptySectionIsHighlighted(section: WritableKeyPath<CanvasFields, String>, step: Int) {
    var fields = complete
    fields[keyPath: section] = ""
    #expect(fields.activeStep == step)
  }

  @Test(arguments: [" ", "\n", " \t\n "])
  func whitespaceOnlySectionsCountAsEmpty(blank: String) {
    var fields = complete
    fields.solution = blank
    #expect(fields.activeStep == 4)
  }

  @Test func earlierStepsWinOverLaterOnes() {
    var fields = complete
    fields.unfairAdvantage = ""
    fields.problem = ""
    #expect(fields.activeStep == 2)
  }
}
