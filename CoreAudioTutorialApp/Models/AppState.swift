//
//  AppState.swift
//  CoreAudioTutorialApp
//
//  Data models and state management for the CoreAudio Tutorial Application
//
//
//  AppState.swift
//  CoreAudioTutorialApp
//
//  Data models and state management for the CoreAudio Tutorial Application
//

import Foundation
import SwiftUI
import Combine

// MARK: - Core Data Models

/// Difficulty levels for chapters and content
enum Difficulty: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    case expert = "Expert"
    
    var color: Color {
        switch self {
        case .beginner:
            return .green
        case .intermediate:
            return .blue
        case .advanced:
            return .orange
        case .expert:
            return .red
        }
    }
    
    var systemImage: String {
        switch self {
        case .beginner:
            return "1.circle.fill"
        case .intermediate:
            return "2.circle.fill"
        case .advanced:
            return "3.circle.fill"
        case .expert:
            return "4.circle.fill"
        }
    }
}

/// Chapter information model
struct ChapterInfo: Identifiable, Codable {
    let id: UUID
    let number: Int
    let title: String
    let description: String
    let difficulty: Difficulty
    let sessionCount: Int
    let estimatedDuration: String
    let topics: [String]
    let prerequisites: [String]
    
    /// Language focus for this chapter
    let primaryLanguage: ProgrammingLanguage
    let secondaryLanguages: [ProgrammingLanguage]
    
    /// AI/ML integration focus
    let aiMLFocus: String?
    let mlTechniques: [String]
    
    /// Learning objectives
    let coreAudioObjectives: [String]
    let languageObjectives: [String]
    let practicalSkills: [String]
    
    init(number: Int, title: String, description: String, difficulty: Difficulty, sessionCount: Int, estimatedDuration: String, topics: [String], prerequisites: [String], primaryLanguage: ProgrammingLanguage, secondaryLanguages: [ProgrammingLanguage], aiMLFocus: String?, mlTechniques: [String], coreAudioObjectives: [String], languageObjectives: [String], practicalSkills: [String]) {
        self.id = UUID()
        self.number = number
        self.title = title
        self.description = description
        self.difficulty = difficulty
        self.sessionCount = sessionCount
        self.estimatedDuration = estimatedDuration
        self.topics = topics
        self.prerequisites = prerequisites
        self.primaryLanguage = primaryLanguage
        self.secondaryLanguages = secondaryLanguages
        self.aiMLFocus = aiMLFocus
        self.mlTechniques = mlTechniques
        self.coreAudioObjectives = coreAudioObjectives
        self.languageObjectives = languageObjectives
        self.practicalSkills = practicalSkills
    }
}

/// Programming language progression
enum ProgrammingLanguage: String, CaseIterable, Codable {
    case c = "C"
    case cpp = "C++"
    case objectiveC = "Objective-C"
    case swift = "Swift"
    case swiftUI = "SwiftUI"
    case python = "Python"
    
    var color: Color {
        switch self {
        case .c:
            return .gray
        case .cpp:
            return .blue
        case .objectiveC:
            return .purple
        case .swift:
            return .orange
        case .swiftUI:
            return .pink
        case .python:
            return .green
        }
    }
    
    var icon: String {
        switch self {
        case .c:
            return "c.circle.fill"
        case .cpp:
            return "plus.circle.fill"
        case .objectiveC:
            return "at.circle.fill"
        case .swift:
            return "s.circle.fill"
        case .swiftUI:
            return "u.circle.fill"
        case .python:
            return "p.circle.fill"
        }
    }
}

/// Generic content item for various UI contexts
// Using ContentItem from ContentItem.swift instead of duplicate TutorialContentItem

/// Session information within a chapter
struct SessionInfo: Identifiable, Codable {
    let id: UUID
    let number: Int
    let chapterNumber: Int
    let title: String
    let description: String
    let estimatedDuration: String
    let stage: SessionStage
    let objectives: [String]
    let codeExamples: [String]
    let completed: Bool
    
    init(number: Int, chapterNumber: Int, title: String, description: String, estimatedDuration: String, stage: SessionStage, objectives: [String], codeExamples: [String], completed: Bool) {
        self.id = UUID()
        self.number = number
        self.chapterNumber = chapterNumber
        self.title = title
        self.description = description
        self.estimatedDuration = estimatedDuration
        self.stage = stage
        self.objectives = objectives
        self.codeExamples = codeExamples
        self.completed = completed
    }
    
    enum SessionStage: String, CaseIterable, Codable {
        case analysis = "Analysis"
        case implementation = "Implementation"
        case enhancement = "Enhancement"
        
        var color: Color {
            switch self {
            case .analysis:
                return .blue
            case .implementation:
                return .green
            case .enhancement:
                return .purple
            }
        }
    }
}

/// User progress tracking
struct UserProgress: Codable {
    let userId: String
    var completedChapters: Set<Int>
    var completedSessions: Set<String> // "chapter.session" format
    var currentChapter: Int
    var currentSession: Int
    var totalStudyTime: TimeInterval
    var streakDays: Int
    var lastStudyDate: Date?
    var achievements: [Achievement]
    
    init(userId: String = "default") {
        self.userId = userId
        self.completedChapters = []
        self.completedSessions = []
        self.currentChapter = 1
        self.currentSession = 1
        self.totalStudyTime = 0
        self.streakDays = 0
        self.lastStudyDate = nil
        self.achievements = []
    }
}

/// Achievement system
struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let color: String // Color name as string for persistence
    let unlockedDate: Date?
    let requirement: AchievementRequirement
    
    var isUnlocked: Bool {
        return unlockedDate != nil
    }
    
    init(title: String, description: String, icon: String, color: String, unlockedDate: Date?, requirement: AchievementRequirement) {
        self.id = UUID()
        self.title = title
        self.description = description
        self.icon = icon
        self.color = color
        self.unlockedDate = unlockedDate
        self.requirement = requirement
    }
    
    enum AchievementRequirement: Codable {
        case completedChapters(Int)
        case studyStreak(Int)
        case totalStudyTime(TimeInterval)
        case completedLanguage(ProgrammingLanguage)
        case createdNotes(Int)
    }
}

// MARK: - Application State Management

/// Main application state manager
@MainActor
class AppState: ObservableObject {
    // MARK: - Published Properties
    
    @Published var chapters: [ChapterInfo] = []
    @Published var currentChapter: Int = 1
    @Published var currentSession: Int = 1
    @Published var userProgress: UserProgress
    @Published var recentItems: [ContentItem] = []
    @Published var favoriteItems: [ContentItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    
    private let userDefaults = UserDefaults.standard
    private let progressKey = "userProgress"
    private let favoritesKey = "favoriteItems"
    private let recentsKey = "recentItems"
    
    // MARK: - Initialization
    
    init() {
        self.userProgress = UserProgress()
        loadData()
        generateSampleData()
    }
    
    // MARK: - Chapter Management
    
    func selectChapter(_ chapterNumber: Int) {
        Task { @MainActor in
            currentChapter = chapterNumber
            currentSession = 1
            userProgress.currentChapter = chapterNumber
            userProgress.currentSession = 1
            saveProgress()
        }
    }
    
    func selectSession(_ sessionNumber: Int) {
        Task { @MainActor in
            currentSession = sessionNumber
            userProgress.currentSession = sessionNumber
            saveProgress()
        }
    }
    
    func markChapterCompleted(_ chapterNumber: Int) {
        Task { @MainActor in
            userProgress.completedChapters.insert(chapterNumber)
            checkForAchievements()
            saveProgress()
        }
    }
    
    func markSessionCompleted(_ chapterNumber: Int, _ sessionNumber: Int) {
        Task { @MainActor in
            let sessionKey = "\(chapterNumber).\(sessionNumber)"
            userProgress.completedSessions.insert(sessionKey)
            
            // Add study time (mock - in real app this would be tracked)
            userProgress.totalStudyTime += TimeInterval.random(in: 1800...3600) // 30-60 minutes
            
            updateStudyStreak()
            checkForAchievements()
            saveProgress()
        }
    }
    
    // MARK: - Content Management
    
    func addToRecent(_ item: ContentItem) {
        Task { @MainActor in
            // Remove if already exists
            recentItems.removeAll { $0.id == item.id }
            
            // Add to beginning
            recentItems.insert(item, at: 0)
            
            // Keep only last 20 items
            if recentItems.count > 20 {
                recentItems.removeLast()
            }
            
            saveRecentItems()
        }
    }
    
    func addToFavorites(_ item: ContentItem) {
        Task { @MainActor in
            if !favoriteItems.contains(where: { $0.id == item.id }) {
                favoriteItems.append(item)
                saveFavoriteItems()
            }
        }
    }
    
    func removeFromFavorites(_ item: ContentItem) {
        Task { @MainActor in
            favoriteItems.removeAll { $0.id == item.id }
            saveFavoriteItems()
        }
    }
    
    func isFavorite(_ item: ContentItem) -> Bool {
        return favoriteItems.contains { $0.id == item.id }
    }
    
    // MARK: - Progress Tracking
    
    private func updateStudyStreak() {
        let calendar = Calendar.current
        let today = Date()
        
        if let lastDate = userProgress.lastStudyDate {
            if calendar.isDate(lastDate, inSameDayAs: today) {
                // Already studied today, no change
                return
            } else if calendar.isDate(lastDate, equalTo: calendar.date(byAdding: .day, value: -1, to: today)!, toGranularity: .day) {
                // Studied yesterday, continue streak
                userProgress.streakDays += 1
            } else {
                // Streak broken, reset
                userProgress.streakDays = 1
            }
        } else {
            // First study session
            userProgress.streakDays = 1
        }
        
        userProgress.lastStudyDate = today
    }
    
    private func checkForAchievements() {
        var newAchievements: [Achievement] = []
        
        // Check chapter completion achievements
        if userProgress.completedChapters.count >= 1 && !hasAchievement("first_chapter") {
            newAchievements.append(Achievement(
                title: "First Steps",
                description: "Complete your first chapter",
                icon: "star.fill",
                color: "yellow",
                unlockedDate: Date(),
                requirement: .completedChapters(1)
            ))
        }
        
        if userProgress.completedChapters.count >= 5 && !hasAchievement("five_chapters") {
            newAchievements.append(Achievement(
                title: "Audio Expert",
                description: "Complete 5 chapters",
                icon: "crown.fill",
                color: "orange",
                unlockedDate: Date(),
                requirement: .completedChapters(5)
            ))
        }
        
        // Check study streak achievements
        if userProgress.streakDays >= 7 && !hasAchievement("week_streak") {
            newAchievements.append(Achievement(
                title: "Consistent Learner",
                description: "Study for 7 days in a row",
                icon: "flame.fill",
                color: "red",
                unlockedDate: Date(),
                requirement: .studyStreak(7)
            ))
        }
        
        // Check note-taking achievements
        if favoriteItems.count >= 10 && !hasAchievement("note_taker") {
            newAchievements.append(Achievement(
                title: "Note Taker",
                description: "Create 10 bookmarks or notes",
                icon: "pencil.circle.fill",
                color: "blue",
                unlockedDate: Date(),
                requirement: .createdNotes(10)
            ))
        }
        
        userProgress.achievements.append(contentsOf: newAchievements)
    }
    
    private func hasAchievement(_ identifier: String) -> Bool {
        return userProgress.achievements.contains { $0.title.lowercased().replacingOccurrences(of: " ", with: "_") == identifier }
    }
    
    // MARK: - Data Persistence
    
    private func saveProgress() {
        if let encoded = try? JSONEncoder().encode(userProgress) {
            userDefaults.set(encoded, forKey: progressKey)
        }
    }
    
    private func loadProgress() {
        if let data = userDefaults.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode(UserProgress.self, from: data) {
            userProgress = decoded
        }
    }
    
    private func saveFavoriteItems() {
        if let encoded = try? JSONEncoder().encode(favoriteItems) {
            userDefaults.set(encoded, forKey: favoritesKey)
        }
    }
    
    private func saveRecentItems() {
        if let encoded = try? JSONEncoder().encode(recentItems) {
            userDefaults.set(encoded, forKey: recentsKey)
        }
    }
    
    private func loadData() {
        loadProgress()
        
        // Load favorites
        if let data = userDefaults.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([ContentItem].self, from: data) {
            favoriteItems = decoded
        }
        
        // Load recents
        if let data = userDefaults.data(forKey: recentsKey),
           let decoded = try? JSONDecoder().decode([ContentItem].self, from: data) {
            recentItems = decoded
        }
    }
    
    // MARK: - Sample Data Generation
    
    private func generateSampleData() {
        guard chapters.isEmpty else { return }
        
        chapters = [
            ChapterInfo(
                number: 1,
                title: "Core Audio Fundamentals",
                description: "Introduction to Core Audio architecture, basic concepts, and essential APIs",
                difficulty: .beginner,
                sessionCount: 4,
                estimatedDuration: "3.5 hours",
                topics: ["AudioStreamBasicDescription", "Property System", "Error Handling"],
                prerequisites: [],
                primaryLanguage: .c,
                secondaryLanguages: [.objectiveC],
                aiMLFocus: "Audio Feature Extraction",
                mlTechniques: ["MFCC", "Spectral Analysis"],
                coreAudioObjectives: ["Master ASBD", "Understand property system"],
                languageObjectives: ["C fundamentals", "Memory management"],
                practicalSkills: ["Audio file reading", "Format conversion"]
            ),
            ChapterInfo(
                number: 2,
                title: "Audio File Services",
                description: "Working with audio files, metadata, and format conversion",
                difficulty: .beginner,
                sessionCount: 4,
                estimatedDuration: "4 hours",
                topics: ["File I/O", "Metadata", "Format Conversion"],
                prerequisites: ["Chapter 1"],
                primaryLanguage: .c,
                secondaryLanguages: [.cpp],
                aiMLFocus: "Audio Data Analysis",
                mlTechniques: ["Feature Extraction", "Audio Classification"],
                coreAudioObjectives: ["File manipulation", "Format handling"],
                languageObjectives: ["Advanced C patterns", "Error handling"],
                practicalSkills: ["File conversion", "Metadata editing"]
            ),
            ChapterInfo(
                number: 3,
                title: "Audio Processing",
                description: "Digital signal processing fundamentals and Core Audio processing",
                difficulty: .intermediate,
                sessionCount: 5,
                estimatedDuration: "5.5 hours",
                topics: ["DSP Basics", "Audio Graphs", "Real-time Processing"],
                prerequisites: ["Chapter 1", "Chapter 2"],
                primaryLanguage: .cpp,
                secondaryLanguages: [.c, .objectiveC],
                aiMLFocus: "Real-time Audio Enhancement",
                mlTechniques: ["Neural Audio Effects", "Noise Reduction"],
                coreAudioObjectives: ["Audio graphs", "Real-time processing"],
                languageObjectives: ["C++ patterns", "Performance optimization"],
                practicalSkills: ["Effect processing", "Audio routing"]
            ),
            ChapterInfo(
                number: 4,
                title: "Audio Units",
                description: "Building and hosting Audio Unit plugins",
                difficulty: .intermediate,
                sessionCount: 5,
                estimatedDuration: "6 hours",
                topics: ["AU Architecture", "Plugin Development", "Hosting"],
                prerequisites: ["Chapter 3"],
                primaryLanguage: .objectiveC,
                secondaryLanguages: [.cpp, .swift],
                aiMLFocus: "Intelligent Audio Plugins",
                mlTechniques: ["Adaptive Processing", "User Behavior Learning"],
                coreAudioObjectives: ["AU development", "Plugin hosting"],
                languageObjectives: ["Objective-C mastery", "Framework integration"],
                practicalSkills: ["Plugin creation", "Host application"]
            ),
            ChapterInfo(
                number: 5,
                title: "Modern Core Audio with Swift",
                description: "Leveraging Swift for modern audio applications",
                difficulty: .intermediate,
                sessionCount: 4,
                estimatedDuration: "4.5 hours",
                topics: ["AVAudioEngine", "Swift Interop", "Modern Patterns"],
                prerequisites: ["Chapter 4"],
                primaryLanguage: .swift,
                secondaryLanguages: [.objectiveC],
                aiMLFocus: "CoreML Audio Integration",
                mlTechniques: ["On-device ML", "Real-time Inference"],
                coreAudioObjectives: ["Modern APIs", "Swift integration"],
                languageObjectives: ["Swift mastery", "Type safety"],
                practicalSkills: ["Modern audio apps", "Swift patterns"]
            ),
            ChapterInfo(
                number: 6,
                title: "SwiftUI Audio Interfaces",
                description: "Building modern audio interfaces with SwiftUI",
                difficulty: .advanced,
                sessionCount: 4,
                estimatedDuration: "4 hours",
                topics: ["SwiftUI Audio", "Visualization", "User Experience"],
                prerequisites: ["Chapter 5"],
                primaryLanguage: .swiftUI,
                secondaryLanguages: [.swift],
                aiMLFocus: "Intelligent User Interfaces",
                mlTechniques: ["Predictive UI", "Adaptive Interfaces"],
                coreAudioObjectives: ["UI integration", "Real-time visualization"],
                languageObjectives: ["SwiftUI mastery", "Reactive programming"],
                practicalSkills: ["Audio visualizers", "Interactive controls"]
            )
        ]
        
        // Generate some sample recent items
        recentItems = [
            ContentItem(
                title: "Chapter 1 Session 1",
                description: "Completed AudioStreamBasicDescription tutorial",
                type: .session,
                metadata: ["chapter": "1", "session": "1"]
            ),
            ContentItem(
                title: "Error Handling Notes",
                description: "Personal notes on Core Audio error handling patterns",
                type: .note,
                metadata: ["chapter": "1", "topic": "error_handling"]
            ),
            ContentItem(
                title: "ASBD Example",
                description: "Working example of AudioStreamBasicDescription setup",
                type: .example,
                metadata: ["chapter": "1", "language": "C"]
            )
        ]
        
        // Mark some initial progress
        userProgress.completedChapters.insert(1)
        userProgress.completedSessions.insert("1.1")
        userProgress.completedSessions.insert("1.2")
        userProgress.currentChapter = 2
        userProgress.currentSession = 1
        
        saveProgress()
    }
}
