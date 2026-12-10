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

  /// Set when the saved canvases couldn't be opened; shown once at launch.
  var storeLoadError: Error?

  @State private var selectedItem: Item?
  @State private var errorAlert: ErrorAlert?

  var body: some View {
    NavigationSplitView {
      List(selection: $selectedItem) {
        ForEach(items) { item in
          NavigationLink(value: item) {
            CanvasRow(item: item)
          }
          .contextMenu {
            Button("Delete", role: .destructive) { deleteCanvases([item]) }
          }
        }
        .onDelete(perform: deleteItems)
      }
      .onDeleteCommand {
        if let selectedItem { deleteCanvases([selectedItem]) }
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
    .errorAlert($errorAlert)
    .onAppear {
      if let storeLoadError {
        errorAlert = ErrorAlert(
          title: "Couldn't open your saved canvases",
          message: "Changes you make now won't be kept after you quit LeanPal. "
            + storeLoadError.localizedDescription)
      }
    }
  }

  private func addItem() {
    withAnimation {
      do {
        selectedItem = try CanvasStore.addCanvas(in: viewContext)
      } catch {
        errorAlert = ErrorAlert(title: "Couldn't add a canvas", error: error)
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
        errorAlert = ErrorAlert(
          title: canvases.count == 1 ? "Couldn't delete the canvas" : "Couldn't delete the canvases",
          error: error)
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
      if let timestamp = item.timestamp {
        Text(timestamp, formatter: itemFormatter)
          .font(.caption)
          .foregroundColor(.secondary)
      }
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
