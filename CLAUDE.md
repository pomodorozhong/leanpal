# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

LeanPal is a SwiftUI macOS application for creating and managing Lean Canvas business models. The app provides a guided workflow for filling out the 9 components of a Lean Canvas with numbered, animated cards that activate in sequence as sections are completed.

## Development Commands

### Building
```bash
# Build the project
xcodebuild -project LeanPal.xcodeproj -scheme LeanPal -configuration Debug build

# Build for release
xcodebuild -project LeanPal.xcodeproj -scheme LeanPal -configuration Release build
```

### Testing
```bash
# Run all tests
xcodebuild test -project LeanPal.xcodeproj -scheme LeanPal

# Run specific test target
xcodebuild test -project LeanPal.xcodeproj -scheme LeanPal -only-testing:LeanPalTests
xcodebuild test -project LeanPal.xcodeproj -scheme LeanPal -only-testing:LeanPalUITests
```

If `xcode-select` points at the Command Line Tools, prefix these with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` (or your Xcode's path). UI tests may wait on the macOS automation permission prompt.

### Running
Open [LeanPal.xcodeproj](LeanPal.xcodeproj) in Xcode and use Cmd+R to build and run.

## Architecture

### Core Data Flow
- **App Entry**: [LeanPalApp.swift](LeanPal/LeanPalApp.swift) creates `PersistenceController.shared`, injects its managed object context, and passes any store load error to `ContentView`
- **Data Layer**: [Persistence.swift](LeanPal/Persistence.swift) manages the Core Data stack with `NSPersistentContainer`. The model is loaded once (`PersistenceController.model`) so several containers, such as the tests' in-memory ones, can coexist. If the store can't be opened, the error is logged, the container falls back to an empty in-memory store, and `loadError` is set so the UI can warn the user. Never use `fatalError` for recoverable Core Data errors.
- **Model**: Core Data model defined in [LeanPal.xcdatamodeld](LeanPal/LeanPal.xcdatamodeld) with a single `Item` entity containing all canvas fields

### View Hierarchy
```
LeanPalApp
└── ContentView (NavigationSplitView)
    ├── sidebar: List(selection: $selectedItem) of CanvasRow
    └── detail: LeanCanvas(item: selectedItem).id(objectID)
        ├── CanvasCardCombo (Two-section cards)
        └── CanvasCardCompact (Single-section cards)
```

### Key Components

**[ContentView.swift](LeanPal/ContentView.swift)**
- The sidebar is selection-driven: `List(selection: $selectedItem)` with `NavigationLink(value:)` rows, and the detail column shows `LeanCanvas` for `selectedItem`. `.id(selectedItem.objectID)` gives each canvas a fresh view, so its state is rebuilt from the `Item` when the selection changes.
- `ContentView` owns the selection, so it owns deletion too. Every delete path (the canvas toolbar via `onDelete`, the row context menu, the Delete key via `onDeleteCommand`, swipe via `onDelete`) goes through `deleteCanvases(_:)`, which first moves the selection with `CanvasStore.selection(afterDeleting:from:current:)` and then deletes. Don't delete an `Item` from inside `LeanCanvas`, and don't rely on `dismiss()` in the split view.
- Adding a canvas (`CanvasStore.addCanvas(in:)`) selects it.
- `CanvasRow` observes its `Item`, so renames show in the sidebar as you type. Rows show `displayTitle` (blank titles show as "Untitled Canvas").
- Errors are shown with `ErrorAlert` / `.errorAlert(_:)` ([ErrorAlert.swift](LeanPal/ErrorAlert.swift)).

**[LeanCanvas.swift](LeanPal/LeanCanvas.swift)**
- Detail view for editing a single canvas: an editable title field above the 9 Lean Canvas cards
- Save on change: the view holds one `@State var fields: CanvasFields`, initialised from the `Item` in `init`. A single `.onChange(of: fields)` calls `saveData()`, which writes back with `CanvasFields.apply(to:)` and saves the context only if something changed. `apply(to:)` touches only attributes that differ and does nothing for a deleted `Item`.
- An autosave failure is logged and shown once per view
- Guided workflow: `isActive(order:)` compares against `CanvasFields.activeStep`, the first step (Customer Segments → Problem → UVP → Solution → Channels → Revenue → Cost → Key Metrics → Unfair Advantage) with an empty section. Whitespace-only text counts as empty.
- Toolbar: Import, Export, Delete

**[CanvasFields.swift](LeanPal/CanvasFields.swift)**: the value copy of a canvas, `activeStep`, and `Item.displayTitle`

**[CanvasStore.swift](LeanPal/CanvasStore.swift)**: add and delete canvases (rolling back on a failed save) and pick the selection after a delete

**Card Components**
- [CanvasCardCompact.swift](LeanPal/CanvasCardCompact.swift): Single-section card with title, description, and text editor
- [CanvasCardCombo.swift](LeanPal/CanvasCardCombo.swift): Two-section card stacked vertically
- Both cards show animated numbered badges that pulse when active

### Data Persistence

The `Item` entity (CoreData) stores:
- `timestamp`: Creation date (optional; rows without one show no date)
- `title`: Canvas title
- 12 canvas fields: `problem`, `existingAlternatives`, `solution`, `uniqueValueProposition`, `unfairAdvantage`, `customerSegments`, `earlyAdopters`, `keyMetrics`, `highLevelConcept`, `channels`, `costStructure`, `revenueStreams`

### Import/Export System

The format lives in [CanvasJSON.swift](LeanPal/CanvasJSON.swift).

- **Export**: one JSON object with `"Title"` and the 12 sections under human-readable keys (e.g. `"Problem"`, `"Customer Segments"`), sorted and indented. The save panel suggests `<title>.json`.
- **Import**: accepts the human-readable keys or the older camel-case keys (`"problem"`, `"customerSegments"`, …), in any subset. Files that aren't a JSON object, have none of the 12 section keys, or have a non-text section value are rejected with an alert.
- Import replaces the open canvas: every section takes the file's value (missing sections are cleared), and the title is replaced only if the file has a non-blank one. If that would replace or clear a section with content, the user is asked to confirm first.

## Testing

`LeanPalTests` uses Swift Testing. Tests that need Core Data use `makeInMemoryContext()` ([TestSupport.swift](LeanPalTests/TestSupport.swift)); keep the context in a local variable for the whole test, because managed objects don't retain their context. Put logic in `CanvasFields`, `CanvasStore`, or `CanvasJSON` rather than in views, so it can be tested.

## Layout Structure

Under the title, the LeanCanvas view splits the remaining height (measured with a `GeometryReader`) into:
- **Row 1-2** (2/3 height): Five columns with cards arranged to match traditional Lean Canvas layout
- **Row 3** (1/3 height): Two cards spanning full width (Cost Structure, Revenue Streams)

Card positions follow the Lean Canvas methodology order, not sequential order.
