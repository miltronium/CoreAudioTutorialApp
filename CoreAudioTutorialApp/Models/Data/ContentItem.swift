//
//  ContentItem.swift
//  CoreAudioTutorialApp
//
//  Core content item model for the tutorial application
//

import Foundation
import SwiftUI

// MARK: - Content Item Model

struct ContentItem: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let type: ContentType
    let createdDate: Date
    var modifiedDate: Date  // Changed to var so it can be modified
    var metadata: [String: String]  // Changed to var so it can be modified
    
    // MARK: - Computed Properties
    
    /// Display name for the content item (computed property)
    var displayName: String {
        return title.isEmpty ? "Untitled" : title
    }
    
    /// Default icon for the content item (computed property)
    var defaultIcon: String {
        return type.icon
    }
    
    /// Short description for display
    var shortDescription: String {
        return description.count > 100 ? String(description.prefix(100)) + "..." : description
    }
    
    /// Formatted creation date
    var formattedCreatedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdDate)
    }
    
    /// Age of the content item
    var age: TimeInterval {
        return Date().timeIntervalSince(createdDate)
    }
    
    /// Whether the item was recently created (within last 24 hours)
    var isRecent: Bool {
        return age < 24 * 60 * 60 // 24 hours in seconds
    }
    
    // MARK: - Initializers
    
    init(title: String, description: String, type: ContentType, metadata: [String: String] = [:]) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.type = type
        self.createdDate = Date()
        self.modifiedDate = Date()
        self.metadata = metadata
    }
    
    init(title: String, description: String, type: ContentType, createdDate: Date, metadata: [String: String] = [:]) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.type = type
        self.createdDate = createdDate
        self.modifiedDate = Date()
        self.metadata = metadata
    }
    
    // MARK: - Helper Methods
    
    /// Create a copy with updated modification date
    mutating func updateModificationDate() {
        modifiedDate = Date()
    }
    
    /// Add metadata key-value pair
    mutating func addMetadata(key: String, value: String) {
        metadata[key] = value
        updateModificationDate()
    }
    
    /// Create a copy with new metadata (non-mutating)
    func withMetadata(_ newMetadata: [String: String]) -> ContentItem {
        var copy = self
        copy.metadata = newMetadata
        copy.modifiedDate = Date()
        return copy
    }
    
    /// Add metadata key-value pair (non-mutating)
    func addingMetadata(key: String, value: String) -> ContentItem {
        var copy = self
        copy.metadata[key] = value
        copy.modifiedDate = Date()
        return copy
    }
}

// MARK: - Content Type Enumeration

enum ContentType: String, CaseIterable, Codable {
    case chapter = "Chapter"
    case session = "Session"
    case example = "Example"
    case note = "Note"
    case bookmark = "Bookmark"
    case progress = "Progress"
    case resource = "Resource"
    case code = "Code"
    case audio = "Audio"
    case documentation = "Documentation"
    
    // MARK: - UI Properties
    
    var color: Color {
        switch self {
        case .chapter:
            return .blue
        case .session:
            return .green
        case .example:
            return .orange
        case .note:
            return .yellow
        case .bookmark:
            return .purple
        case .progress:
            return .pink
        case .resource:
            return .cyan
        case .code:
            return .gray
        case .audio:
            return .red
        case .documentation:
            return .indigo
        }
    }
    
    var icon: String {
        switch self {
        case .chapter:
            return "book.fill"
        case .session:
            return "play.circle.fill"
        case .example:
            return "doc.text.fill"
        case .note:
            return "note.text"
        case .bookmark:
            return "bookmark.fill"
        case .progress:
            return "chart.line.uptrend.xyaxis"
        case .resource:
            return "folder.fill"
        case .code:
            return "curlybraces"
        case .audio:
            return "waveform"
        case .documentation:
            return "doc.richtext"
        }
    }
    
    var category: ContentCategory {
        switch self {
        case .chapter, .session:
            return .learning
        case .example, .code:
            return .development
        case .note, .bookmark:
            return .personal
        case .progress:
            return .tracking
        case .resource, .documentation:
            return .reference
        case .audio:
            return .media
        }
    }
}

// MARK: - Content Category

enum ContentCategory: String, CaseIterable {
    case learning = "Learning"
    case development = "Development"
    case personal = "Personal"
    case tracking = "Tracking"
    case reference = "Reference"
    case media = "Media"
    
    var color: Color {
        switch self {
        case .learning:
            return .blue
        case .development:
            return .green
        case .personal:
            return .orange
        case .tracking:
            return .purple
        case .reference:
            return .gray
        case .media:
            return .red
        }
    }
    
    var icon: String {
        switch self {
        case .learning:
            return "graduationcap.fill"
        case .development:
            return "hammer.fill"
        case .personal:
            return "person.fill"
        case .tracking:
            return "chart.bar.fill"
        case .reference:
            return "books.vertical.fill"
        case .media:
            return "play.rectangle.fill"
        }
    }
}

// MARK: - ContentItem Extensions

extension ContentItem {
    
    // MARK: - Filtering and Search
    
    /// Check if content item matches search query
    func matches(searchQuery: String) -> Bool {
        guard !searchQuery.isEmpty else { return true }
        
        let query = searchQuery.lowercased()
        return title.lowercased().contains(query) ||
               description.lowercased().contains(query) ||
               type.rawValue.lowercased().contains(query) ||
               metadata.values.contains { $0.lowercased().contains(query) }
    }
    
    /// Check if content item has specific metadata key
    func hasMetadata(key: String) -> Bool {
        return metadata[key] != nil
    }
    
    /// Get metadata value for key
    func metadataValue(for key: String) -> String? {
        return metadata[key]
    }
    
    // MARK: - Factory Methods
    
    static func createChapter(number: Int, title: String, description: String) -> ContentItem {
        return ContentItem(
            title: "Chapter \(number): \(title)",
            description: description,
            type: .chapter,
            metadata: [
                "chapter_number": "\(number)",
                "content_type": "chapter"
            ]
        )
    }
    
    static func createSession(chapterNumber: Int, sessionNumber: Int, title: String, description: String) -> ContentItem {
        return ContentItem(
            title: "Session \(sessionNumber): \(title)",
            description: description,
            type: .session,
            metadata: [
                "chapter_number": "\(chapterNumber)",
                "session_number": "\(sessionNumber)",
                "content_type": "session"
            ]
        )
    }
    
    static func createNote(title: String, content: String, chapterNumber: Int? = nil) -> ContentItem {
        var metadata: [String: String] = ["content_type": "note"]
        if let chapter = chapterNumber {
            metadata["chapter_number"] = "\(chapter)"
        }
        
        return ContentItem(
            title: title,
            description: content,
            type: .note,
            metadata: metadata
        )
    }
    
    static func createBookmark(title: String, url: String, description: String = "") -> ContentItem {
        return ContentItem(
            title: title,
            description: description.isEmpty ? "Bookmarked resource" : description,
            type: .bookmark,
            metadata: [
                "url": url,
                "content_type": "bookmark"
            ]
        )
    }
}

// MARK: - ContentItem Array Extensions

extension Array where Element == ContentItem {
    
    /// Filter by content type
    func filtered(by type: ContentType) -> [ContentItem] {
        return filter { $0.type == type }
    }
    
    /// Filter by content category
    func filtered(by category: ContentCategory) -> [ContentItem] {
        return filter { $0.type.category == category }
    }
    
    /// Search content items
    func search(query: String) -> [ContentItem] {
        return filter { $0.matches(searchQuery: query) }
    }
    
    /// Sort by creation date (newest first)
    func sortedByDate() -> [ContentItem] {
        return sorted { $0.createdDate > $1.createdDate }
    }
    
    /// Sort by title alphabetically
    func sortedByTitle() -> [ContentItem] {
        return sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
    
    /// Get recent items (created in last 24 hours)
    func recentItems() -> [ContentItem] {
        return filter { $0.isRecent }
    }
    
    /// Group by content type
    func groupedByType() -> [ContentType: [ContentItem]] {
        return Dictionary(grouping: self) { $0.type }
    }
    
    /// Group by category
    func groupedByCategory() -> [ContentCategory: [ContentItem]] {
        return Dictionary(grouping: self) { $0.type.category }
    }
}
