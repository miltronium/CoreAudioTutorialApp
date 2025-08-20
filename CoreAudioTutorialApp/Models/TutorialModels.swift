//
//  TutorialModels.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
import SwiftData
import Foundation

// MARK: - Main Document Model
@Model
final class TutorialDocument {
    @Attribute(.unique) var id: UUID
    var title: String
    var createdDate: Date
    var lastModifiedDate: Date
    
    @Relationship(deleteRule: .cascade, inverse: \TutorialChapter.document)
    var chapters: [TutorialChapter] = []
    
    @Relationship(deleteRule: .cascade, inverse: \DocumentNote.document)
    var notes: [DocumentNote] = []
    
    @Relationship(deleteRule: .cascade, inverse: \CodeSnippet.document)
    var codeSnippets: [CodeSnippet] = []
    
    init(title: String) {
        self.id = UUID()
        self.title = title
        self.createdDate = Date()
        self.lastModifiedDate = Date()
    }
}

// MARK: - Chapter Progress Tracking
@Model
final class TutorialChapter {
    @Attribute(.unique) var id: UUID
    var chapterNumber: Int
    var title: String
    var isCompleted: Bool = false
    var progressPercentage: Double = 0.0
    var startDate: Date?
    var completionDate: Date?
    var estimatedHours: Double = 0.0
    var actualHours: Double = 0.0
    
    // Relationships
    var document: TutorialDocument?
    
    @Relationship(deleteRule: .cascade, inverse: \LearningSession.chapter)
    var sessions: [LearningSession] = []
    
    @Relationship(deleteRule: .cascade, inverse: \DocumentNote.chapter)
    var notes: [DocumentNote] = []
    
    @Relationship(deleteRule: .cascade, inverse: \TutorialFile.chapter)
    var files: [TutorialFile] = []
    
    init(chapterNumber: Int, title: String, estimatedHours: Double = 8.0) {
        self.id = UUID()
        self.chapterNumber = chapterNumber
        self.title = title
        self.estimatedHours = estimatedHours
    }
}

// MARK: - Learning Session Tracking
@Model
final class LearningSession {
    @Attribute(.unique) var id: UUID
    var sessionNumber: Int
    var title: String
    var startTime: Date?
    var endTime: Date?
    var isCompleted: Bool = false
    var objectives: [String] = []
    var achievements: [String] = []
    var languagesFocused: [String] = []
    
    // Relationships
    var chapter: TutorialChapter?
    
    @Relationship(deleteRule: .cascade, inverse: \DocumentNote.session)
    var notes: [DocumentNote] = []
    
    @Relationship(deleteRule: .cascade, inverse: \CodeSnippet.session)
    var codeSnippets: [CodeSnippet] = []
    
    @Relationship(deleteRule: .cascade, inverse: \TutorialFile.session)
    var files: [TutorialFile] = []
    
    init(sessionNumber: Int, title: String) {
        self.id = UUID()
        self.sessionNumber = sessionNumber
        self.title = title
    }
    
    var duration: TimeInterval {
        guard let start = startTime, let end = endTime else { return 0 }
        return end.timeIntervalSince(start)
    }
}

// MARK: - Note Taking System
@Model
final class DocumentNote {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var tags: [String] = []
    var createdDate: Date
    var lastModifiedDate: Date
    var priority: Int = 0
    var noteType: String = "general"
    var attachedFiles: [String] = []
    
    // Relationships
    var document: TutorialDocument?
    var chapter: TutorialChapter?
    var session: LearningSession?
    
    init(title: String, content: String, noteType: String = "general") {
        self.id = UUID()
        self.title = title
        self.content = content
        self.noteType = noteType
        self.createdDate = Date()
        self.lastModifiedDate = Date()
    }
    
    func updateLastModified() {
        self.lastModifiedDate = Date()
    }
}

// MARK: - Code Snippet Management
@Model
final class CodeSnippet {
    @Attribute(.unique) var id: UUID
    var title: String
    var code: String
    var language: String
    var codeDescription: String
    var tags: [String] = []
    var isWorking: Bool = false
    var performance: String = ""
    var createdDate: Date
    var lastModifiedDate: Date
    
    // Relationships
    var document: TutorialDocument?
    var session: LearningSession?
    
    init(title: String, code: String, language: String, codeDescription: String = "") {
        self.id = UUID()
        self.title = title
        self.code = code
        self.language = language
        self.codeDescription = codeDescription
        self.createdDate = Date()
        self.lastModifiedDate = Date()
    }
}

// MARK: - File Management System
@Model
final class TutorialFile {
    @Attribute(.unique) var id: UUID
    var fileName: String
    var originalFileName: String
    var fileType: String // "audio", "code", "pdf", "image", "text"
    var filePath: String // Relative path in Documents folder
    var fileSize: Int64
    var createdDate: Date
    var tags: [String] = []
    var fileDescription: String = ""
    
    // Relationships
    var session: LearningSession?
    var chapter: TutorialChapter?
    
    init(fileName: String, originalFileName: String, fileType: String, filePath: String, fileSize: Int64) {
        self.id = UUID()
        self.fileName = fileName
        self.originalFileName = originalFileName
        self.fileType = fileType
        self.filePath = filePath
        self.fileSize = fileSize
        self.createdDate = Date()
    }
}

// MARK: - Progress Analytics
@Model
final class ProgressMetrics {
    @Attribute(.unique) var id: UUID
    var date: Date
    var totalHoursStudied: Double = 0.0
    var chaptersCompleted: Int = 0
    var sessionsCompleted: Int = 0
    var codeSnippetsCreated: Int = 0
    var languageProficiency: [String: Double] = [:]
    
    init() {
        self.id = UUID()
        self.date = Date()
    }
}
