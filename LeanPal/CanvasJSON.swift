//
//  CanvasJSON.swift
//  LeanPal
//

import Foundation

/// Reading and writing a canvas as a JSON file.
///
/// Exported files are one JSON object with human-readable keys ("Title", "Problem",
/// "Customer Segments", …), sorted and indented. Import also accepts the older
/// camel-case keys ("problem", "customerSegments", …).
enum CanvasJSON {
  struct Section {
    let label: String
    let legacyKey: String
    let keyPath: WritableKeyPath<CanvasFields, String>
  }

  static let titleKey = "Title"
  static let legacyTitleKey = "title"

  /// The 12 canvas sections, in the order the guided workflow fills them.
  static let sections: [Section] = [
    Section(label: "Customer Segments", legacyKey: "customerSegments", keyPath: \.customerSegments),
    Section(label: "Early Adopters", legacyKey: "earlyAdopters", keyPath: \.earlyAdopters),
    Section(label: "Problem", legacyKey: "problem", keyPath: \.problem),
    Section(label: "Existing Alternatives", legacyKey: "existingAlternatives", keyPath: \.existingAlternatives),
    Section(label: "Unique Value Proposition", legacyKey: "uniqueValueProposition", keyPath: \.uniqueValueProposition),
    Section(label: "High Level Concept", legacyKey: "highLevelConcept", keyPath: \.highLevelConcept),
    Section(label: "Solution", legacyKey: "solution", keyPath: \.solution),
    Section(label: "Channels", legacyKey: "channels", keyPath: \.channels),
    Section(label: "Revenue Streams", legacyKey: "revenueStreams", keyPath: \.revenueStreams),
    Section(label: "Cost Structure", legacyKey: "costStructure", keyPath: \.costStructure),
    Section(label: "Key Metrics", legacyKey: "keyMetrics", keyPath: \.keyMetrics),
    Section(label: "Unfair Advantage", legacyKey: "unfairAdvantage", keyPath: \.unfairAdvantage),
  ]

  enum ImportError: LocalizedError, Equatable {
    case notJSON
    case notAnObject
    case noCanvasKeys
    case notText(key: String)

    var errorDescription: String? {
      switch self {
      case .notJSON: "The file isn't valid JSON."
      case .notAnObject: "The file doesn't contain a canvas: its JSON isn't an object."
      case .noCanvasKeys: "The file doesn't contain a canvas: it has none of the canvas sections, such as \"Problem\" or \"Customer Segments\"."
      case let .notText(key): "The value for \"\(key)\" isn't text."
      }
    }
  }

  /// A canvas read from a file.
  struct ImportedCanvas: Equatable {
    /// The file's title, if it has a non-blank one.
    var title: String?
    /// The file's sections. A section missing from the file is empty.
    var sections: CanvasFields

    /// `current` with every section replaced by the file's, and the title replaced
    /// when the file has one.
    func applied(to current: CanvasFields) -> CanvasFields {
      var result = sections
      result.title = title ?? current.title
      return result
    }

    /// Whether importing would replace or clear a section of `current` that has content.
    func overwritesContent(of current: CanvasFields) -> Bool {
      CanvasJSON.sections.contains { section in
        let existing = current[keyPath: section.keyPath]
        return !existing.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
          && existing != sections[keyPath: section.keyPath]
      }
    }
  }

  static func export(_ fields: CanvasFields) throws -> Data {
    var object = [titleKey: fields.title]
    for section in sections {
      object[section.label] = fields[keyPath: section.keyPath]
    }
    return try JSONSerialization.data(
      withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
  }

  static func decode(_ data: Data) throws -> ImportedCanvas {
    let json: Any
    do {
      json = try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    } catch {
      throw ImportError.notJSON
    }
    guard let object = json as? [String: Any] else { throw ImportError.notAnObject }

    func text(_ keys: String...) throws -> String? {
      for key in keys {
        guard let value = object[key] else { continue }
        guard let string = value as? String else { throw ImportError.notText(key: key) }
        return string
      }
      return nil
    }

    var imported = ImportedCanvas(sections: CanvasFields())
    var foundSection = false
    for section in sections {
      if let value = try text(section.label, section.legacyKey) {
        imported.sections[keyPath: section.keyPath] = value
        foundSection = true
      }
    }
    guard foundSection else { throw ImportError.noCanvasKeys }

    if let title = try text(titleKey, legacyTitleKey),
       !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      imported.title = title
    }
    return imported
  }

  /// "<title>.json", with characters that can't appear in a file name replaced.
  static func suggestedFileName(forTitle title: String) -> String {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    let name = trimmed.isEmpty ? Item.untitledName : trimmed
    let safe = name.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")
    return safe + ".json"
  }
}
