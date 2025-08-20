//
//  DataSyncManager.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import SwiftUI
import SwiftData
import Combine

// MARK: - Real-time Data Synchronization Manager
@MainActor
final class DataSyncManager: ObservableObject {
    // MARK: - Published Properties for Real-time Updates
    @Published var chapters: [TutorialChapter] = []
    @Published var sessions: [LearningSession] = []
    @Published var notes: [DocumentNote] = []
    @Published var codeSnippets: [CodeSnippet] = []
    @Published var repositories: [Repository] = []
    @Published var documents: [TutorialDocument] = []
    
    // MARK: - Change Tracking
    @Published var lastUpdate = Date()
    @Published var pendingChanges = false
    
    // MARK: - ModelContext Reference
    private var modelContext: ModelContext?
    private var updateTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        setupAutoRefresh()
        setupNotificationObservers()
    }
    
    // MARK: - Setup ModelContext
    func configure(with modelContext: ModelContext) {
        self.modelContext = modelContext
        Task {
            await refreshAllData()
        }
    }
    
    // MARK: - Real-time Data Refresh
    func refreshAllData() async {
        guard let modelContext = modelContext else { return }
        
        do {
            // Fetch all chapters
            let chapterDescriptor = FetchDescriptor<TutorialChapter>(
                sortBy: [SortDescriptor(\.chapterNumber)]
            )
            chapters = try modelContext.fetch(chapterDescriptor)
            
            // Fetch all sessions
            let sessionDescriptor = FetchDescriptor<LearningSession>(
                sortBy: [SortDescriptor(\.sessionNumber)]
            )
            sessions = try modelContext.fetch(sessionDescriptor)
            
            // Fetch all notes
            let noteDescriptor = FetchDescriptor<DocumentNote>(
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            notes = try modelContext.fetch(noteDescriptor)
            
            // Fetch all code snippets
            let snippetDescriptor = FetchDescriptor<CodeSnippet>(
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            codeSnippets = try modelContext.fetch(snippetDescriptor)
            
            // Fetch all repositories
            let repoDescriptor = FetchDescriptor<Repository>(
                sortBy: [SortDescriptor(\.name)]
            )
            repositories = try modelContext.fetch(repoDescriptor)
            
            lastUpdate = Date()
            pendingChanges = false
            
        } catch {
            print("❌ Error refreshing data: \(error)")
        }
    }
    
    // MARK: - Auto-refresh Setup
    private func setupAutoRefresh() {
        // Refresh data every 2 seconds if there are pending changes
        updateTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            Task { @MainActor in
                if self.pendingChanges {
                    await self.refreshAllData()
                }
            }
        }
    }
    
    // MARK: - Notification Observers
    private func setupNotificationObservers() {
        // Listen for model context changes
        NotificationCenter.default.publisher(for: .NSManagedObjectContextDidSave)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.pendingChanges = true
                    await self?.refreshAllData()
                }
            }
            .store(in: &cancellables)
        
        // Listen for document saves
        NotificationCenter.default.publisher(for: .documentDidSave)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { @MainActor in
                    await self?.refreshAllData()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Manipulation with Immediate Updates
    func addChapter(_ chapter: TutorialChapter) async {
        guard let modelContext = modelContext else { return }
        
        modelContext.insert(chapter)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error saving chapter: \(error)")
        }
    }
    
    func addSession(_ session: LearningSession, to chapter: TutorialChapter) async {
        guard let modelContext = modelContext else { return }
        
        session.chapter = chapter
        if chapter.sessions == nil {
            chapter.sessions = []
        }
        chapter.sessions?.append(session)
        
        modelContext.insert(session)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error saving session: \(error)")
        }
    }
    
    func addNote(_ note: DocumentNote, to session: LearningSession? = nil) async {
        guard let modelContext = modelContext else { return }
        
        if let session = session {
            note.session = session
            if session.notes == nil {
                session.notes = []
            }
            session.notes?.append(note)
        }
        
        modelContext.insert(note)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error saving note: \(error)")
        }
    }
    
    func addCodeSnippet(_ snippet: CodeSnippet, to session: LearningSession? = nil) async {
        guard let modelContext = modelContext else { return }
        
        if let session = session {
            snippet.session = session
            if session.codeSnippets == nil {
                session.codeSnippets = []
            }
            session.codeSnippets?.append(snippet)
        }
        
        modelContext.insert(snippet)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error saving code snippet: \(error)")
        }
    }
    
    func updateChapterProgress(_ chapter: TutorialChapter, progress: Double) async {
        guard let modelContext = modelContext else { return }
        
        chapter.progress = progress
        chapter.modifiedAt = Date()
        
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error updating chapter progress: \(error)")
        }
    }
    
    func deleteChapter(_ chapter: TutorialChapter) async {
        guard let modelContext = modelContext else { return }
        
        modelContext.delete(chapter)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error deleting chapter: \(error)")
        }
    }
    
    func deleteSession(_ session: LearningSession) async {
        guard let modelContext = modelContext else { return }
        
        modelContext.delete(session)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error deleting session: \(error)")
        }
    }
    
    func deleteNote(_ note: DocumentNote) async {
        guard let modelContext = modelContext else { return }
        
        modelContext.delete(note)
        do {
            try modelContext.save()
            await refreshAllData()
        } catch {
            print("❌ Error deleting note: \(error)")
        }
    }
    
    // MARK: - Filtered Data Access
    func sessions(for chapter: TutorialChapter) -> [LearningSession] {
        sessions.filter { $0.chapter?.id == chapter.id }
    }
    
    func notes(for session: LearningSession) -> [DocumentNote] {
        notes.filter { $0.session?.id == session.id }
    }
    
    func codeSnippets(for session: LearningSession) -> [CodeSnippet] {
        codeSnippets.filter { $0.session?.id == session.id }
    }
    
    // MARK: - Search
    func searchAll(query: String) -> (chapters: [TutorialChapter], sessions: [LearningSession], notes: [DocumentNote]) {
        let lowercaseQuery = query.lowercased()
        
        let matchingChapters = chapters.filter {
            $0.title.lowercased().contains(lowercaseQuery) ||
            $0.bookAlignment.lowercased().contains(lowercaseQuery)
        }
        
        let matchingSessions = sessions.filter {
            $0.title.lowercased().contains(lowercaseQuery) ||
            $0.focus.lowercased().contains(lowercaseQuery)
        }
        
        let matchingNotes = notes.filter {
            $0.title.lowercased().contains(lowercaseQuery) ||
            $0.content.lowercased().contains(lowercaseQuery)
        }
        
        return (matchingChapters, matchingSessions, matchingNotes)
    }
    
    // MARK: - Cleanup
    deinit {
        updateTimer?.invalidate()
        cancellables.removeAll()
    }
}

// MARK: - Custom Notifications
extension Notification.Name {
    static let documentDidSave = Notification.Name("documentDidSave")
    static let dataDidRefresh = Notification.Name("dataDidRefresh")
}

// Note: DataSyncManager should be created and passed through @StateObject in the app,
// not through EnvironmentKey to avoid concurrency issues
