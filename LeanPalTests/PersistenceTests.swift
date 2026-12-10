//
//  PersistenceTests.swift
//  LeanPalTests
//

import CoreData
import Foundation
import Testing
@testable import LeanPal

@MainActor
struct PersistenceTests {
  @Test func aHealthyStoreHasNoLoadError() {
    #expect(PersistenceController(inMemory: true).loadError == nil)
  }

  @Test func anUnreadableStoreReportsTheErrorAndFallsBackToMemory() throws {
    let folder = FileManager.default.temporaryDirectory
      .appendingPathComponent("LeanPalTests-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let storeURL = folder.appendingPathComponent("LeanPal.sqlite")
    try Data("this is not a SQLite database".utf8).write(to: storeURL)

    let controller = PersistenceController(storeURL: storeURL)

    #expect(controller.loadError != nil)
    let context = controller.container.viewContext
    #expect(context.persistentStoreCoordinator?.persistentStores.count == 1)
    try CanvasStore.addCanvas(in: context)
    #expect(try context.count(for: Item.fetchRequest()) == 1)
    // The damaged file is left alone for the user to recover.
    #expect(try Data(contentsOf: storeURL) == Data("this is not a SQLite database".utf8))
  }

  @Test func aCanvasWithoutATimestampStillLoads() throws {
    let context = makeInMemoryContext()
    let item = Item(context: context)
    item.title = "Old"
    try context.save()
    #expect(item.timestamp == nil)
    #expect(item.displayTitle == "Old")
  }
}
