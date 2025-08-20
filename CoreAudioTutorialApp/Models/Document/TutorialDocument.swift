//
//  TutorialDocument.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Tutorial Document Type Definition
extension UTType {
    static var coreAudioTutorial: UTType {
        UTType(importedAs: "com.coreaudio.tutorial.document")
    }
}

// MARK: - Tutorial Document Model
struct TutorialDocument: FileDocument, Sendable {
    // MARK: - Properties
    var data: TutorialDocumentData
    
    // Convenience accessors
    var text: String { data.text }
    var metadata: DocumentMetadata { data.metadata }
    var chapters: [ChapterData] { data.chapters }
    var notes: [NoteData] { data.notes }
    var codeSnippets: [SnippetData] { data.codeSnippets }
    
    // MARK: - File Document Requirements
    static var readableContentTypes: [UTType] { [.coreAudioTutorial, .json, .plainText] }
    static var writableContentTypes: [UTType] { [.coreAudioTutorial, .json] }
    
    // MARK: - Initialization
    init(text: String = "# CoreAudio Tutorial\n\nWelcome to your CoreAudio learning journey!") {
        self.data = TutorialDocumentData(text: text)
    }
    
    init(data: TutorialDocumentData) {
        self.data = data
    }
    
    init(configuration: ReadConfiguration) throws {
        guard let fileData = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        
        // Use the nonisolated helper from DocumentCoding
        self.data = try DocumentCoding.decode(from: fileData)
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        // Use the nonisolated helper from DocumentCoding
        let encoded = try DocumentCoding.encode(data)
        return FileWrapper(regularFileWithContents: encoded)
    }
}

// MARK: - Document Mutation Methods
extension TutorialDocument {
    // MARK: - Chapter Management
    mutating func addChapter(_ chapter: ChapterData) {
        var newChapters = data.chapters
        newChapters.append(chapter)
        updateData(chapters: newChapters)
    }
    
    mutating func updateChapterProgress(chapterId: UUID, progress: Double) {
        var newChapters = data.chapters
        if let index = newChapters.firstIndex(where: { $0.id == chapterId }) {
            let oldChapter = newChapters[index]
            newChapters[index] = ChapterData(
                id: oldChapter.id,
                chapterNumber: oldChapter.chapterNumber,
                title: oldChapter.title,
                bookAlignment: oldChapter.bookAlignment,
                progress: progress,
                notes: oldChapter.notes
            )
            updateData(chapters: newChapters)
        }
    }
    
    mutating func removeChapter(chapterId: UUID) {
        var newChapters = data.chapters
        newChapters.removeAll { $0.id == chapterId }
        updateData(chapters: newChapters)
    }
    
    // MARK: - Note Management
    mutating func addNote(_ note: NoteData) {
        var newNotes = data.notes
        newNotes.append(note)
        updateData(notes: newNotes)
    }
    
    mutating func updateNote(noteId: UUID, content: String) {
        var newNotes = data.notes
        if let index = newNotes.firstIndex(where: { $0.id == noteId }) {
            let oldNote = newNotes[index]
            newNotes[index] = NoteData(
                id: oldNote.id,
                title: oldNote.title,
                content: content,
                category: oldNote.category,
                tags: oldNote.tags,
                createdAt: oldNote.createdAt,
                modifiedAt: Date()
            )
            updateData(notes: newNotes)
        }
    }
    
    mutating func deleteNote(noteId: UUID) {
        var newNotes = data.notes
        newNotes.removeAll { $0.id == noteId }
        updateData(notes: newNotes)
    }
    
    // MARK: - Code Snippet Management
    mutating func addCodeSnippet(_ snippet: SnippetData) {
        var newSnippets = data.codeSnippets
        newSnippets.append(snippet)
        updateData(codeSnippets: newSnippets)
    }
    
    mutating func updateCodeSnippet(snippetId: UUID, code: String, explanation: String) {
        var newSnippets = data.codeSnippets
        if let index = newSnippets.firstIndex(where: { $0.id == snippetId }) {
            let oldSnippet = newSnippets[index]
            newSnippets[index] = SnippetData(
                id: oldSnippet.id,
                title: oldSnippet.title,
                code: code,
                language: oldSnippet.language,
                explanation: explanation,
                chapterReference: oldSnippet.chapterReference
            )
            updateData(codeSnippets: newSnippets)
        }
    }
    
    mutating func deleteCodeSnippet(snippetId: UUID) {
        var newSnippets = data.codeSnippets
        newSnippets.removeAll { $0.id == snippetId }
        updateData(codeSnippets: newSnippets)
    }
    
    // MARK: - Helper Methods
    private mutating func updateData(
        text: String? = nil,
        chapters: [ChapterData]? = nil,
        notes: [NoteData]? = nil,
        codeSnippets: [SnippetData]? = nil
    ) {
        let newMetadata = DocumentMetadata(
            title: data.metadata.title,
            author: data.metadata.author,
            createdDate: data.metadata.createdDate,
            lastModified: Date(),
            version: data.metadata.version,
            tags: data.metadata.tags
        )
        
        self.data = TutorialDocumentData(
            text: text ?? data.text,
            metadata: newMetadata,
            chapters: chapters ?? data.chapters,
            notes: notes ?? data.notes,
            codeSnippets: codeSnippets ?? data.codeSnippets
        )
    }
    
    mutating func updateText(_ newText: String) {
        updateData(text: newText)
    }
    
    mutating func updateMetadata(title: String? = nil, author: String? = nil, tags: [String]? = nil) {
        let newMetadata = DocumentMetadata(
            title: title ?? data.metadata.title,
            author: author ?? data.metadata.author,
            createdDate: data.metadata.createdDate,
            lastModified: Date(),
            version: data.metadata.version,
            tags: tags ?? data.metadata.tags
        )
        
        self.data = TutorialDocumentData(
            text: data.text,
            metadata: newMetadata,
            chapters: data.chapters,
            notes: data.notes,
            codeSnippets: data.codeSnippets
        )
    }
}

// MARK: - Document Query Methods
extension TutorialDocument {
    var overallProgress: Double {
        guard !chapters.isEmpty else { return 0.0 }
        let totalProgress = chapters.reduce(0.0) { $0 + $1.progress }
        return totalProgress / Double(chapters.count)
    }
    
    var completedChapters: Int {
        chapters.filter { $0.progress >= 1.0 }.count
    }
    
    var totalNotes: Int {
        notes.count
    }
    
    var totalCodeSnippets: Int {
        codeSnippets.count
    }
    
    func chapter(withId id: UUID) -> ChapterData? {
        chapters.first { $0.id == id }
    }
    
    func note(withId id: UUID) -> NoteData? {
        notes.first { $0.id == id }
    }
    
    func snippet(withId id: UUID) -> SnippetData? {
        codeSnippets.first { $0.id == id }
    }
    
    func exportAsMarkdown() -> String {
        var markdown = "# \(metadata.title)\n\n"
        
        if !metadata.author.isEmpty {
            markdown += "**Author:** \(metadata.author)\n"
        }
        markdown += "**Last Modified:** \(metadata.lastModified.formatted())\n"
        markdown += "**Progress:** \(Int(overallProgress * 100))%\n\n"
        
        // Main content
        if !text.isEmpty && text != "# CoreAudio Tutorial\n\nWelcome to your CoreAudio learning journey!" {
            markdown += "## Content\n\n"
            markdown += "\(text)\n\n"
        }
        
        // Chapters
        if !chapters.isEmpty {
            markdown += "## Chapters\n\n"
            for chapter in chapters.sorted(by: { $0.chapterNumber < $1.chapterNumber }) {
                markdown += "### Chapter \(chapter.chapterNumber): \(chapter.title)\n"
                markdown += "- **Progress:** \(Int(chapter.progress * 100))%\n"
                if !chapter.bookAlignment.isEmpty {
                    markdown += "- **Book Alignment:** \(chapter.bookAlignment)\n"
                }
                if !chapter.notes.isEmpty {
                    markdown += "- **Notes:** \(chapter.notes)\n"
                }
                markdown += "\n"
            }
        }
        
        // Notes
        if !notes.isEmpty {
            markdown += "## Notes\n\n"
            for note in notes.sorted(by: { $0.createdAt < $1.createdAt }) {
                markdown += "### \(note.title)\n"
                if !note.category.isEmpty && note.category != "General" {
                    markdown += "**Category:** \(note.category)\n\n"
                }
                markdown += "\(note.content)\n\n"
                if !note.tags.isEmpty {
                    markdown += "**Tags:** \(note.tags.joined(separator: ", "))\n\n"
                }
            }
        }
        
        // Code Snippets
        if !codeSnippets.isEmpty {
            markdown += "## Code Snippets\n\n"
            for snippet in codeSnippets {
                markdown += "### \(snippet.title)\n"
                markdown += "**Language:** \(snippet.language)\n\n"
                markdown += "```\(snippet.language.lowercased())\n"
                markdown += "\(snippet.code)\n"
                markdown += "```\n\n"
                if !snippet.explanation.isEmpty {
                    markdown += "**Explanation:** \(snippet.explanation)\n\n"
                }
            }
        }
        
        return markdown
    }
    
    func searchContent(query: String) -> [(type: String, title: String, content: String)] {
        guard !query.isEmpty else { return [] }
        
        var results: [(type: String, title: String, content: String)] = []
        let lowercaseQuery = query.lowercased()
        
        // Search in main text
        if text.lowercased().contains(lowercaseQuery) {
            results.append((type: "Document", title: metadata.title, content: text))
        }
        
        // Search in chapters
        for chapter in chapters {
            if chapter.title.lowercased().contains(lowercaseQuery) ||
               chapter.notes.lowercased().contains(lowercaseQuery) {
                results.append((type: "Chapter", title: chapter.title, content: chapter.notes))
            }
        }
        
        // Search in notes
        for note in notes {
            if note.title.lowercased().contains(lowercaseQuery) ||
               note.content.lowercased().contains(lowercaseQuery) ||
               note.tags.joined().lowercased().contains(lowercaseQuery) {
                results.append((type: "Note", title: note.title, content: note.content))
            }
        }
        
        // Search in code snippets
        for snippet in codeSnippets {
            if snippet.title.lowercased().contains(lowercaseQuery) ||
               snippet.code.lowercased().contains(lowercaseQuery) ||
               snippet.explanation.lowercased().contains(lowercaseQuery) ||
               snippet.language.lowercased().contains(lowercaseQuery) {
                results.append((type: "Code", title: snippet.title, content: snippet.code))
            }
        }
        
        return results
    }
}
