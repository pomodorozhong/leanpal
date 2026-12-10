//
//  CanvasStore.swift
//  LeanPal
//

import CoreData

/// Canvas operations on a managed object context, kept out of the views so they can be unit tested.
enum CanvasStore {
  /// Deletes `items` and saves. If the save fails, the deletion is rolled back and the error is rethrown.
  static func delete(_ items: [Item], in context: NSManagedObjectContext) throws {
    items.forEach(context.delete)
    do {
      try context.save()
    } catch {
      context.rollback()
      throw error
    }
  }

  /// The canvas to select after deleting `deleted` from the list `items` (in display order).
  ///
  /// A selection that is not being deleted stays. Otherwise the selection moves to the
  /// canvas after the deleted one, or the one before it at the end of the list, or to
  /// nothing when the list becomes empty.
  static func selection(
    afterDeleting deleted: [Item], from items: [Item], current: Item?
  ) -> Item? {
    guard let current else { return nil }
    let deletedIDs = Set(deleted.map(\.objectID))
    guard deletedIDs.contains(current.objectID) else { return current }
    guard let index = items.firstIndex(of: current) else { return nil }
    let isKept = { (item: Item) in !deletedIDs.contains(item.objectID) }
    return items[index...].first(where: isKept) ?? items[..<index].last(where: isKept)
  }
}
