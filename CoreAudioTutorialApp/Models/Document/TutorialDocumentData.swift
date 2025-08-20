//
//  TutorialDocumentData.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import Foundation

// MARK: - Nonisolated Document Data Types
// These types are in a separate file to ensure no MainActor isolation

public struct TutorialDocumentData: Codable, Sendable {
    public let text: String
    public let metadata: DocumentMetadata
    public let chapters: [ChapterData]
    public let notes: [NoteData]
    public let codeSnippets: [SnippetData]
    
    public init(text: String = "# CoreAudio Tutorial\n\nWelcome to your CoreAudio learning journey!",
                metadata: DocumentMetadata = DocumentMetadata(),
                chapters: [ChapterData] = [],
                notes: [NoteData] = [],
                codeSnippets: [SnippetData] = []) {
        self.text = text
        self.metadata = metadata
        self.chapters = chapters
        self.notes = notes
        self.codeSnippets = codeSnippets
    }
}

public struct DocumentMetadata: Codable, Sendable, Equatable {
    public let title: String
    public let author: String
    public let createdDate: Date
    public let lastModified: Date
    public let version: String
    public let tags: [String]
    
    public init(title: String = "CoreAudio Tutorial Document",
                author: String = "",
                createdDate: Date = Date(),
                lastModified: Date = Date(),
                version: String = "1.0",
                tags: [String] = []) {
        self.title = title
        self.author = author
        self.createdDate = createdDate
        self.lastModified = lastModified
        self.version = version
        self.tags = tags
    }
}

public struct ChapterData: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let chapterNumber: Int
    public let title: String
    public let bookAlignment: String
    public let progress: Double
    public let notes: String
    
    public init(id: UUID = UUID(),
                chapterNumber: Int,
                title: String,
                bookAlignment: String = "",
                progress: Double = 0.0,
                notes: String = "") {
        self.id = id
        self.chapterNumber = chapterNumber
        self.title = title
        self.bookAlignment = bookAlignment
        self.progress = progress
        self.notes = notes
    }
}

public struct NoteData: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let title: String
    public let content: String
    public let category: String
    public let tags: [String]
    public let createdAt: Date
    public let modifiedAt: Date
    
    public init(id: UUID = UUID(),
                title: String,
                content: String = "",
                category: String = "General",
                tags: [String] = [],
                createdAt: Date = Date(),
                modifiedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.content = content
        self.category = category
        self.tags = tags
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }
}

public struct SnippetData: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let title: String
    public let code: String
    public let language: String
    public let explanation: String
    public let chapterReference: Int?
    
    public init(id: UUID = UUID(),
                title: String,
                code: String,
                language: String = "C",
                explanation: String = "",
                chapterReference: Int? = nil) {
        self.id = id
        self.title = title
        self.code = code
        self.language = language
        self.explanation = explanation
        self.chapterReference = chapterReference
    }
}

// MARK: - JSON Coding Helpers (Explicitly Nonisolated)
public enum DocumentCoding {
    public static func decode(from data: Data) throws -> TutorialDocumentData {
        let decoder = JSONDecoder()
        
        // Try JSON first
        if let decodedData = try? decoder.decode(TutorialDocumentData.self, from: data) {
            return decodedData
        }
        
        // Fall back to plain text
        let text = String(data: data, encoding: .utf8) ?? ""
        return TutorialDocumentData(text: text)
    }
    
    public static func encode(_ documentData: TutorialDocumentData) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(documentData)
    }
}
