//
//  CanvasJSONTests.swift
//  LeanPalTests
//

import CoreData
import Foundation
import Testing
@testable import LeanPal

struct CanvasJSONTests {
  private var filled: CanvasFields {
    var fields = CanvasFields()
    fields.title = "Coffee cart"
    for section in CanvasJSON.sections {
      fields[keyPath: section.keyPath] = "\(section.label) text, with \"quotes\" / slashes\nand lines"
    }
    return fields
  }

  private func json(_ string: String) -> Data { Data(string.utf8) }

  @Test func exportThenImportRoundTrips() throws {
    let data = try CanvasJSON.export(filled)
    let imported = try CanvasJSON.decode(data)

    #expect(imported.title == "Coffee cart")
    #expect(imported.applied(to: CanvasFields()) == filled)
  }

  @Test @MainActor func roundTripsThroughTheStore() throws {
    let context = makeInMemoryContext()
    let source = Item(context: context)
    filled.apply(to: source)
    let target = Item(context: context)
    try context.save()

    let data = try CanvasJSON.export(CanvasFields(item: source))
    try CanvasJSON.decode(data).applied(to: CanvasFields(item: target)).apply(to: target)
    try context.save()

    #expect(CanvasFields(item: target) == CanvasFields(item: source))
  }

  @Test func exportIncludesTheTitleAndEverySectionSortedAndIndented() throws {
    var fields = CanvasFields()
    fields.title = "T"
    fields.problem = "a/b"
    let text = String(decoding: try CanvasJSON.export(fields), as: UTF8.self)
    let lines = text.split(separator: "\n").map(String.init)

    #expect(lines.first == "{")
    #expect(lines.last == "}")
    #expect(lines.contains("  \"Title\" : \"T\","))
    #expect(lines.contains("  \"Problem\" : \"a/b\","))
    let keys = lines.dropFirst().dropLast().map { $0.split(separator: "\"")[1] }
    #expect(keys == keys.sorted())
    #expect(keys.count == 13)
  }

  @Test func importsTheLegacyCamelCaseFormat() throws {
    let imported = try CanvasJSON.decode(json(#"{"problem": "P", "customerSegments": "CS"}"#))
    #expect(imported.title == nil)
    #expect(imported.sections.problem == "P")
    #expect(imported.sections.customerSegments == "CS")
    #expect(imported.sections.solution == "")
  }

  @Test func sectionsMissingFromTheFileAreCleared() throws {
    var current = filled
    current.title = "Kept"
    let imported = try CanvasJSON.decode(json(#"{"Problem": "New problem"}"#))
    let result = imported.applied(to: current)

    #expect(result.title == "Kept")
    #expect(result.problem == "New problem")
    #expect(result.solution == "")
  }

  @Test(arguments: [
    (#"{"name": "not a canvas"}"#, CanvasJSON.ImportError.noCanvasKeys),
    (#"{"Title": "Only a title"}"#, .noCanvasKeys),
    (#"{}"#, .noCanvasKeys),
    (#"["Problem"]"#, .notAnObject),
    (#""Problem""#, .notAnObject),
    (#"{"Problem": 3}"#, .notText(key: "Problem")),
    ("not json", .notJSON),
    ("", .notJSON),
  ])
  func rejectsFilesThatAreNotCanvases(text: String, expected: CanvasJSON.ImportError) {
    #expect(throws: expected) { try CanvasJSON.decode(json(text)) }
  }

  @Test func blankImportedTitleKeepsTheCurrentTitle() throws {
    let imported = try CanvasJSON.decode(json(#"{"Title": "  ", "Problem": "P"}"#))
    #expect(imported.title == nil)
  }

  @Test func importIntoAnEmptyCanvasNeedsNoConfirmation() throws {
    var current = CanvasFields()
    current.title = "New Canvas"
    current.problem = "   "
    let imported = try CanvasJSON.decode(json(#"{"Problem": "P", "Title": "Other"}"#))
    #expect(!imported.overwritesContent(of: current))
  }

  @Test func importOverAFilledSectionNeedsConfirmation() throws {
    var current = CanvasFields()
    current.solution = "Mine"
    #expect(try CanvasJSON.decode(json(#"{"Problem": "P"}"#)).overwritesContent(of: current))
    #expect(!(try CanvasJSON.decode(json(#"{"Solution": "Mine"}"#)).overwritesContent(of: current)))
  }

  @Test(arguments: [
    ("Coffee cart", "Coffee cart.json"),
    ("  ", "Untitled Canvas.json"),
    ("a/b: c", "a-b- c.json"),
    (" v1.2 ", "v1.2.json"),
  ])
  func suggestsAFileNameFromTheTitle(title: String, expected: String) {
    #expect(CanvasJSON.suggestedFileName(forTitle: title) == expected)
  }
}
