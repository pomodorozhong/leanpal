//
//  Persistence.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-03.
//

import CoreData
import os

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        for _ in 0..<10 {
            let newItem = Item(context: viewContext)
            newItem.timestamp = Date()
        }
        do {
            try viewContext.save()
        } catch {
            Logger.persistence.error("Couldn't save the preview canvases: \(error)")
        }
        return result
    }()

    /// Loaded once and shared by every container, so that several containers
    /// (the app's and the unit tests' in-memory ones) don't each register their
    /// own `Item` entity description.
    static let model = NSManagedObjectModel.mergedModel(from: [Bundle(for: Item.self)]) ?? NSManagedObjectModel()

    let container: NSPersistentContainer

    /// Why the saved canvases couldn't be opened, or nil when they opened normally.
    /// When this is set, the container runs on an empty in-memory store instead,
    /// so the app still works but nothing is saved after it quits.
    let loadError: Error?

    /// - Parameters:
    ///   - inMemory: Use a throwaway store, for previews and tests.
    ///   - storeURL: Where the store lives. Nil means Core Data's default location.
    init(inMemory: Bool = false, storeURL: URL? = nil) {
        container = NSPersistentContainer(name: "LeanPal", managedObjectModel: Self.model)
        if inMemory {
            container.persistentStoreDescriptions = [Self.inMemoryStore]
        } else if let storeURL {
            container.persistentStoreDescriptions = [NSPersistentStoreDescription(url: storeURL)]
        }

        var loadError: Error?
        container.loadPersistentStores { description, error in
            if let error {
                Logger.persistence.error(
                    "Couldn't load the store at \(description.url?.path ?? "?", privacy: .public): \(error)")
                loadError = error
            }
        }
        if loadError != nil, !inMemory {
            // Typical reasons: no permission to write the folder, a full disk, or a
            // store that can't be migrated to the current model. Keep the app usable
            // on an empty in-memory store and tell the user, instead of crashing.
            container.persistentStoreDescriptions = [Self.inMemoryStore]
            container.loadPersistentStores { _, error in
                if let error {
                    Logger.persistence.error("Couldn't load the in-memory fallback store either: \(error)")
                }
            }
        }
        self.loadError = loadError
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    private static var inMemoryStore: NSPersistentStoreDescription {
        NSPersistentStoreDescription(url: URL(fileURLWithPath: "/dev/null"))
    }
}

extension Logger {
    static let persistence = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "LeanPal", category: "persistence")
}
