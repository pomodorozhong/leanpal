//
//  ContentView.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-03.
//

import SwiftUI
import CoreData

struct ContentView: View {
  @Environment(\.managedObjectContext) private var viewContext

  @FetchRequest(
    sortDescriptors: [NSSortDescriptor(keyPath: \Item.timestamp, ascending: true)],
    animation: .default)
  private var items: FetchedResults<Item>

  @State private var selectedItem: Item?

  var body: some View {
    NavigationSplitView {
      List(selection: $selectedItem) {
        ForEach(items) { item in
          NavigationLink(value: item) {
            CanvasRow(item: item)
          }
        }
        .onDelete(perform: deleteItems)
      }
      .toolbar {
        ToolbarItem {
          Button(action: addItem) {
            Label("Add Item", systemImage: "plus")
          }
        }

      }
    } detail: {
      if let selectedItem = selectedItem {
        LeanCanvas(item: selectedItem, onDelete: { deleteCanvases([selectedItem]) })
          .id(selectedItem.objectID)
      } else {
        Text("Select an item")
      }
    }
  }

  private func addItem() {
    withAnimation {
      let newItem = Item(context: viewContext)
      newItem.timestamp = Date()
      newItem.title = "New Canvas"
      // Initialize empty canvas data
      newItem.problem = ""
      newItem.existingAlternatives = ""
      newItem.solution = ""
      newItem.uniqueValueProposition = ""
      newItem.unfairAdvantage = ""
      newItem.customerSegments = ""
      newItem.earlyAdopters = ""
      newItem.keyMetrics = ""
      newItem.highLevelConcept = ""
      newItem.channels = ""
      newItem.costStructure = ""
      newItem.revenueStreams = ""

      do {
        try viewContext.save()
      } catch {
        // Replace this implementation with code to handle the error appropriately.
        // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
        let nsError = error as NSError
        fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
      }
    }
  }

  private func deleteItems(offsets: IndexSet) {
    deleteCanvases(offsets.map { items[$0] })
  }

  /// Moves the selection off the canvases first, so no canvas view is left
  /// showing (and saving to) a deleted object, then deletes them.
  private func deleteCanvases(_ canvases: [Item]) {
    withAnimation {
      let previousSelection = selectedItem
      selectedItem = CanvasStore.selection(
        afterDeleting: canvases, from: Array(items), current: selectedItem)

      do {
        try CanvasStore.delete(canvases, in: viewContext)
      } catch {
        // The deletion was rolled back, so the canvases are still there.
        selectedItem = previousSelection
        let nsError = error as NSError
        print("Unresolved error \(nsError), \(nsError.userInfo)")
      }
    }
  }
}

/// One sidebar row. It observes its `Item`, so a rename in the canvas shows up here as you type.
private struct CanvasRow: View {
  @ObservedObject var item: Item

  var body: some View {
    VStack(alignment: .leading) {
      Text(item.displayTitle)
        .font(.headline)
      Text(item.timestamp!, formatter: itemFormatter)
        .font(.caption)
        .foregroundColor(.secondary)
    }
  }
}

private let itemFormatter: DateFormatter = {
  let formatter = DateFormatter()
  formatter.dateStyle = .short
  formatter.timeStyle = .medium
  return formatter
}()

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
