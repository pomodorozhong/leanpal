//
//  CanvasStoreTests.swift
//  LeanPalTests
//

import CoreData
import Testing
@testable import LeanPal

@MainActor
struct CanvasDeletionTests {
  /// Three saved canvases, in list order.
  private func makeCanvases(_ context: NSManagedObjectContext) throws -> [Item] {
    let items = (0..<3).map { index in
      let item = Item(context: context)
      item.title = "Canvas \(index)"
      item.timestamp = Date(timeIntervalSince1970: Double(index))
      return item
    }
    try context.save()
    return items
  }

  @Test func deletingTheSelectedCanvasSelectsTheNextOne() throws {
    let context = makeInMemoryContext()
    let items = try makeCanvases(context)
    let next = CanvasStore.selection(afterDeleting: [items[1]], from: items, current: items[1])
    #expect(next == items[2])
  }

  @Test func deletingTheLastCanvasSelectsThePreviousOne() throws {
    let context = makeInMemoryContext()
    let items = try makeCanvases(context)
    let next = CanvasStore.selection(afterDeleting: [items[2]], from: items, current: items[2])
    #expect(next == items[1])
  }

  @Test func deletingTheOnlyCanvasClearsTheSelection() throws {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    try context.save()
    #expect(CanvasStore.selection(afterDeleting: [item], from: [item], current: item) == nil)
  }

  @Test func deletingAnotherCanvasKeepsTheSelection() throws {
    let context = makeInMemoryContext()
    let items = try makeCanvases(context)
    let next = CanvasStore.selection(afterDeleting: [items[0]], from: items, current: items[2])
    #expect(next == items[2])
  }

  @Test func deletingSeveralCanvasesSkipsAllOfThem() throws {
    let context = makeInMemoryContext()
    let items = try makeCanvases(context)
    let next = CanvasStore.selection(
      afterDeleting: [items[0], items[1]], from: items, current: items[0])
    #expect(next == items[2])
  }

  @Test func deleteRemovesTheCanvasFromTheStore() throws {
    let context = makeInMemoryContext()
    let items = try makeCanvases(context)

    try CanvasStore.delete([items[1]], in: context)

    let remaining = try context.fetch(Item.fetchRequest()).compactMap(\.title).sorted()
    #expect(remaining == ["Canvas 0", "Canvas 2"])
  }

  @Test func editsAfterDeletionAreNotWritten() throws {
    let context = makeInMemoryContext()
    let item = try makeCanvases(context)[0]
    var fields = CanvasFields(item: item)

    try CanvasStore.delete([item], in: context)
    fields.problem = "typed after the delete"

    #expect(fields.apply(to: item) == false)
    #expect(!context.hasChanges)
  }

  @Test func editsToAPendingDeletionAreNotWritten() throws {
    let context = makeInMemoryContext()
    let item = try makeCanvases(context)[0]
    context.delete(item)
    var fields = CanvasFields(item: item)
    fields.problem = "typed while deleting"

    #expect(fields.apply(to: item) == false)
  }
}

@MainActor
struct CanvasCreationTests {
  @Test func addCanvasSavesAnEmptyCanvasNamedNewCanvas() throws {
    let context = makeInMemoryContext()
    let now = Date(timeIntervalSince1970: 1_000)

    let item = try CanvasStore.addCanvas(in: context, now: now)

    #expect(!context.hasChanges)
    #expect(item.timestamp == now)
    var expected = CanvasFields()
    expected.title = CanvasStore.newCanvasTitle
    #expect(CanvasFields(item: item) == expected)
    #expect(try context.count(for: Item.fetchRequest()) == 1)
  }
}
