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
            VStack(alignment: .leading) {
              Text(item.title ?? "Untitled Canvas")
                .font(.headline)
              Text(item.timestamp!, formatter: itemFormatter)
                .font(.caption)
                .foregroundColor(.secondary)
            }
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
        LeanCanvas(item: selectedItem)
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
    withAnimation {
      offsets.map { items[$0] }.forEach(viewContext.delete)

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
