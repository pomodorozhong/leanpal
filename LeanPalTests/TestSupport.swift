//
//  TestSupport.swift
//  LeanPalTests
//

import CoreData
@testable import LeanPal

/// A fresh in-memory store for one test.
@MainActor
func makeInMemoryContext() -> NSManagedObjectContext {
  PersistenceController(inMemory: true).container.viewContext
}
