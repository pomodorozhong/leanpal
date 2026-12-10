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

### Running
Open [LeanPal.xcodeproj](LeanPal.xcodeproj) in Xcode and use Cmd+R to build and run.

## Architecture

### Core Data Flow
- **App Entry**: [LeanPalApp.swift](LeanPal/LeanPalApp.swift) initializes `PersistenceController.shared` and injects the managed object context
- **Data Layer**: [Persistence.swift](LeanPal/Persistence.swift) manages CoreData stack with `NSPersistentContainer`
- **Model**: CoreData model defined in [LeanPal.xcdatamodeld](LeanPal/LeanPal.xcdatamodeld) with a single `Item` entity containing all canvas fields

### View Hierarchy
```
LeanPalApp
└── ContentView (List of canvases)
    └── NavigationLink → LeanCanvas (Detail view for each canvas)
        ├── CanvasCardCombo (Two-section cards)
        └── CanvasCardCompact (Single-section cards)
```

### Key Components

**[ContentView.swift](LeanPal/ContentView.swift)**
- Master list view showing all saved canvases
- Uses `@FetchRequest` to fetch `Item` entities sorted by timestamp
- Provides add/delete functionality for canvas items
- Displays canvas title and creation timestamp

**[LeanCanvas.swift](LeanPal/LeanCanvas.swift)**
- Detail view for editing a single canvas
- Contains all 9 Lean Canvas sections arranged in specific layout
- Implements guided workflow via `isActive(order:)` which determines which card to highlight based on completion order (Customer Segments → Problem → UVP → Solution → Channels → Revenue → Cost → Key Metrics → Unfair Advantage)
- Provides import/export functionality for JSON files
- Auto-saves to CoreData when fields change (via implicit bindings)
- **Important**: The `saveData()` function exists but is currently not called automatically - changes persist through CoreData bindings

**Card Components**
- [CanvasCardCompact.swift](LeanPal/CanvasCardCompact.swift): Single-section card with title, description, and text editor
- [CanvasCardCombo.swift](LeanPal/CanvasCardCombo.swift): Two-section card stacked vertically
- Both cards show animated numbered badges that pulse when active

### Data Persistence

The `Item` entity (CoreData) stores:
- `timestamp`: Creation date
- `title`: Canvas title
- 12 canvas fields: `problem`, `existingAlternatives`, `solution`, `uniqueValueProposition`, `unfairAdvantage`, `customerSegments`, `earlyAdopters`, `keyMetrics`, `highLevelConcept`, `channels`, `costStructure`, `revenueStreams`

### Import/Export System

- **Export**: Serializes all canvas fields to JSON dictionary with human-readable keys (e.g., "Problem", "Customer Segments")
- **Import**: Supports two JSON formats:
  1. Dictionary format: `{"Problem": "...", "Customer Segments": "...", ...}`
  2. CanvasData struct format: `{"problem": "...", "customerSegments": "...", ...}`

## Layout Structure

The LeanCanvas view uses a specific 3-row layout:
- **Row 1-2** (2/3 height): Five columns with cards arranged to match traditional Lean Canvas layout
- **Row 3** (1/3 height): Two cards spanning full width (Cost Structure, Revenue Streams)

Card positions follow the Lean Canvas methodology order, not sequential order.
