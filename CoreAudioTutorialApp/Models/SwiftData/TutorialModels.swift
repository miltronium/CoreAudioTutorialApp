//
//  TutorialModels.swift
//  CoreAudioTutorialApp
//import SwiftData
import SwiftData
import Foundation

// MARK: - Tutorial Chapter Model
@Model
final class TutorialChapter {
    @Attribute(.unique) var id: UUID
    var chapterNumber: Int
    var title: String
    var bookAlignment: String
    var learningObjectivesData: Data?  // Store as Data instead of array
    var languageFocus: String
    var aimlFocus: String
    var duration: String
    var estimatedHours: Double
    @Relationship(deleteRule: .cascade) var sessions: [LearningSession]?
    var progress: Double
    var isCompleted: Bool
    var createdAt: Date
    var modifiedAt: Date
    
    // Computed property for learning objectives
    var learningObjectives: [String] {
        get {
            guard let data = learningObjectivesData,
                  let objectives = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return objectives
        }
        set {
            learningObjectivesData = try? JSONEncoder().encode(newValue)
        }
    }
    
    // Computed properties for progress
    var progressPercentage: Int {
        Int(progress * 100)
    }
    
    var progressPercentageFloat: Float {
        Float(progress * 100)
    }
    
    var progressPercentageDouble: Double {
        progress * 100
    }
    
    var sessionCount: Int {
        sessions?.count ?? 0
    }
    
    init(chapterNumber: Int, title: String, bookAlignment: String = "",
         learningObjectives: [String] = [], languageFocus: String = "",
         aimlFocus: String = "", duration: String = "1 week", estimatedHours: Double = 21.0) {
        self.id = UUID()
        self.chapterNumber = chapterNumber
        self.title = title
        self.bookAlignment = bookAlignment
        self.learningObjectivesData = try? JSONEncoder().encode(learningObjectives)
        self.languageFocus = languageFocus
        self.aimlFocus = aimlFocus
        self.duration = duration
        self.estimatedHours = estimatedHours
        self.progress = 0.0
        self.isCompleted = false
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}

// MARK: - Learning Session Model
@Model
final class LearningSession {
    @Attribute(.unique) var id: UUID
    var sessionNumber: String
    var title: String
    var focus: String
    var implementationStage: ImplementationStage
    var languageLearningData: Data?  // Store as Data
    var deliverablesData: Data?  // Store as Data
    var challengesData: Data?  // Store as Data
    var objectivesData: Data?  // Store as Data
    @Relationship(deleteRule: .cascade) var notes: [DocumentNote]?
    @Relationship(deleteRule: .cascade) var codeSnippets: [CodeSnippet]?
    var isCompleted: Bool
    var completionDate: Date?
    var timeSpent: TimeInterval
    var startTime: Date?
    var endTime: Date?
    @Relationship(inverse: \TutorialChapter.sessions) var chapter: TutorialChapter?
    
    // Computed properties for arrays
    var languageLearning: [String] {
        get {
            guard let data = languageLearningData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            languageLearningData = try? JSONEncoder().encode(newValue)
        }
    }
    
    var deliverables: [String] {
        get {
            guard let data = deliverablesData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            deliverablesData = try? JSONEncoder().encode(newValue)
        }
    }
    
    var challenges: [String] {
        get {
            guard let data = challengesData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            challengesData = try? JSONEncoder().encode(newValue)
        }
    }
    
    var objectives: [String] {
        get {
            guard let data = objectivesData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            objectivesData = try? JSONEncoder().encode(newValue)
        }
    }
    
    init(sessionNumber: String, title: String, focus: String = "",
         implementationStage: ImplementationStage = .analysis) {
        self.id = UUID()
        self.sessionNumber = sessionNumber
        self.title = title
        self.focus = focus
        self.implementationStage = implementationStage
        self.languageLearningData = nil
        self.deliverablesData = nil
        self.challengesData = nil
        self.objectivesData = nil
        self.isCompleted = false
        self.timeSpent = 0
    }
}

// MARK: - Document Note Model
@Model
final class DocumentNote {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var category: NoteCategory
    var noteType: NoteType
    var priority: NotePriority
    var tagsData: Data?  // Store as Data
    var isStarred: Bool
    @Relationship(inverse: \LearningSession.notes) var session: LearningSession?
    var createdAt: Date
    var createdDate: Date // Alias for compatibility
    var modifiedAt: Date
    var lastModifiedDate: Date // Alias for compatibility
    @Relationship(deleteRule: .nullify) var linkedFiles: [TutorialFile]?
    
    // Computed property for tags
    var tags: [String] {
        get {
            guard let data = tagsData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            tagsData = try? JSONEncoder().encode(newValue)
        }
    }
    
    init(title: String, content: String = "", category: NoteCategory = .general) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.category = category
        self.noteType = .general
        self.priority = .normal
        self.tagsData = nil
        self.isStarred = false
        self.createdAt = Date()
        self.createdDate = Date()
        self.modifiedAt = Date()
        self.lastModifiedDate = Date()
    }
}

// MARK: - Code Snippet Model
@Model
final class CodeSnippet {
    @Attribute(.unique) var id: UUID
    var title: String
    var code: String
    var language: ProgrammingLanguage
    var explanation: String
    var isWorking: Bool
    var errorMessagesData: Data?  // Store as Data
    @Relationship(inverse: \LearningSession.codeSnippets) var session: LearningSession?
    var createdAt: Date
    var modifiedAt: Date
    
    // Computed property for error messages
    var errorMessages: [String] {
        get {
            guard let data = errorMessagesData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            errorMessagesData = try? JSONEncoder().encode(newValue)
        }
    }
    
    init(title: String, code: String, language: ProgrammingLanguage = .c, explanation: String = "") {
        self.id = UUID()
        self.title = title
        self.code = code
        self.language = language
        self.explanation = explanation
        self.isWorking = false
        self.errorMessagesData = nil
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}

// MARK: - Progress Metrics Model
@Model
final class ProgressMetrics {
    @Attribute(.unique) var id: UUID
    var totalChapters: Int
    var completedChapters: Int
    var totalSessions: Int
    var completedSessions: Int
    var totalTimeSpent: TimeInterval
    var currentStreak: Int
    var longestStreak: Int
    var lastActivityDate: Date?
    // Changed from dictionary to separate properties for SwiftData compatibility
    var languageProficiencyData: Data?
    var skillLevelsData: Data?
    
    // Computed properties for dictionaries
    var languageProficiency: [String: Double] {
        get {
            guard let data = languageProficiencyData,
                  let dict = try? JSONDecoder().decode([String: Double].self, from: data) else {
                return [:]
            }
            return dict
        }
        set {
            languageProficiencyData = try? JSONEncoder().encode(newValue)
        }
    }
    
    var skillLevels: [String: Int] {
        get {
            guard let data = skillLevelsData,
                  let dict = try? JSONDecoder().decode([String: Int].self, from: data) else {
                return [:]
            }
            return dict
        }
        set {
            skillLevelsData = try? JSONEncoder().encode(newValue)
        }
    }
    
    init() {
        self.id = UUID()
        self.totalChapters = 12
        self.completedChapters = 0
        self.totalSessions = 36
        self.completedSessions = 0
        self.totalTimeSpent = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.languageProficiencyData = nil
        self.skillLevelsData = nil
    }
}

// MARK: - Tutorial File Model
@Model
final class TutorialFile {
    @Attribute(.unique) var id: UUID
    var fileName: String
    var originalFileName: String
    var filePath: String
    var fileType: FileType
    var fileSize: Int64
    @Relationship(inverse: \DocumentNote.linkedFiles) var note: DocumentNote?
    var createdAt: Date
    
    init(fileName: String, filePath: String, fileType: FileType = .other) {
        self.id = UUID()
        self.fileName = fileName
        self.originalFileName = fileName
        self.filePath = filePath
        self.fileType = fileType
        self.fileSize = 0
        self.createdAt = Date()
    }
}

// MARK: - Repository Model
@Model
final class Repository {
    @Attribute(.unique) var id: UUID
    var name: String
    var path: String
    var localPath: String
    var type: RepositoryType
    var lastSync: Date?
    var isActive: Bool
    @Relationship(deleteRule: .cascade) var files: [RepositoryFile]?
    
    init(name: String, path: String, type: RepositoryType = .tutorial) {
        self.id = UUID()
        self.name = name
        self.path = path
        self.localPath = path
        self.type = type
        self.isActive = false
    }
}

// MARK: - Repository File Model
@Model
final class RepositoryFile {
    @Attribute(.unique) var id: UUID
    var fileName: String
    var filePath: String
    var relativePath: String
    var fileExtension: String
    var fileSize: Int64
    var isDirectory: Bool
    var lastModified: Date
    @Relationship(inverse: \Repository.files) var repository: Repository?
    
    init(fileName: String, filePath: String) {
        self.id = UUID()
        self.fileName = fileName
        self.filePath = filePath
        self.relativePath = filePath
        self.fileExtension = (fileName as NSString).pathExtension
        self.fileSize = 0
        self.isDirectory = false
        self.lastModified = Date()
    }
}

// MARK: - Media Resource Model
@Model
final class MediaResource {
    @Attribute(.unique) var id: UUID
    var title: String
    var resourceDescription: String
    var url: String
    var resourceType: MediaType
    var relatedChapter: TutorialChapter?
    var tagsData: Data?  // Store as Data
    var duration: TimeInterval?
    var createdAt: Date
    
    // Computed property for tags
    var tags: [String] {
        get {
            guard let data = tagsData,
                  let array = try? JSONDecoder().decode([String].self, from: data) else {
                return []
            }
            return array
        }
        set {
            tagsData = try? JSONEncoder().encode(newValue)
        }
    }
    
    init(title: String, url: String, resourceType: MediaType = .other) {
        self.id = UUID()
        self.title = title
        self.resourceDescription = ""
        self.url = url
        self.resourceType = resourceType
        self.tagsData = nil
        self.createdAt = Date()
    }
}

// MARK: - Enums
enum ImplementationStage: String, CaseIterable, Codable {
    case analysis = "Analysis"
    case complete = "Complete"
    case enhanced = "Enhanced"
    
    var icon: String {
        switch self {
        case .analysis: return "magnifyingglass"
        case .complete: return "checkmark.circle"
        case .enhanced: return "star.circle"
        }
    }
    
    var color: String {
        switch self {
        case .analysis: return "blue"
        case .complete: return "green"
        case .enhanced: return "purple"
        }
    }
}

enum NoteCategory: String, CaseIterable, Codable {
    case general = "General"
    case concept = "Concept"
    case implementation = "Implementation"
    case debugging = "Debugging"
    case optimization = "Optimization"
    case aiml = "AI/ML"
    case architecture = "Architecture"
    
    var icon: String {
        switch self {
        case .general: return "note.text"
        case .concept: return "lightbulb"
        case .implementation: return "hammer"
        case .debugging: return "ladybug"
        case .optimization: return "speedometer"
        case .aiml: return "brain"
        case .architecture: return "building.2"
        }
    }
}

enum NoteType: String, CaseIterable, Codable {
    case general = "General"
    case technical = "Technical"
    case reference = "Reference"
    case todo = "TODO"
    case idea = "Idea"
    
    var icon: String {
        switch self {
        case .general: return "note"
        case .technical: return "gearshape"
        case .reference: return "book"
        case .todo: return "checklist"
        case .idea: return "lightbulb"
        }
    }
}

enum NotePriority: String, CaseIterable, Codable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    case critical = "Critical"
    
    var color: String {
        switch self {
        case .low: return "gray"
        case .normal: return "blue"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
}

enum ProgrammingLanguage: String, CaseIterable, Codable {
    case c = "C"
    case cpp = "C++"
    case objectiveC = "Objective-C"
    case swift = "Swift"
    case swiftUI = "SwiftUI"
    case python = "Python"
    case shell = "Shell"
    
    var icon: String {
        switch self {
        case .c: return "c.circle"
        case .cpp: return "plus.circle"
        case .objectiveC: return "o.circle"
        case .swift: return "swift"
        case .swiftUI: return "uiwindow.split.2x1"
        case .python: return "terminal"
        case .shell: return "terminal.fill"
        }
    }
    
    var fileExtension: String {
        switch self {
        case .c: return "c"
        case .cpp: return "cpp"
        case .objectiveC: return "m"
        case .swift: return "swift"
        case .swiftUI: return "swift"
        case .python: return "py"
        case .shell: return "sh"
        }
    }
}

enum FileType: String, CaseIterable, Codable {
    case audio = "Audio"
    case code = "Code"
    case document = "Document"
    case image = "Image"
    case video = "Video"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .audio: return "waveform"
        case .code: return "chevron.left.forwardslash.chevron.right"
        case .document: return "doc.text"
        case .image: return "photo"
        case .video: return "video"
        case .other: return "doc"
        }
    }
    
    static func from(extension ext: String) -> FileType {
        switch ext.lowercased() {
        case "mp3", "wav", "aiff", "m4a", "flac":
            return .audio
        case "swift", "c", "cpp", "m", "h", "py", "js":
            return .code
        case "pdf", "doc", "docx", "txt", "md":
            return .document
        case "jpg", "jpeg", "png", "gif", "bmp":
            return .image
        case "mp4", "mov", "avi", "mkv":
            return .video
        default:
            return .other
        }
    }
}

enum RepositoryType: String, CaseIterable, Codable {
    case tutorial = "Tutorial"
    case mastery = "Mastery"
    case personal = "Personal"
    
    var icon: String {
        switch self {
        case .tutorial: return "book"
        case .mastery: return "star"
        case .personal: return "person"
        }
    }
}

enum MediaType: String, CaseIterable, Codable {
    case book = "Book"
    case video = "Video"
    case podcast = "Podcast"
    case article = "Article"
    case documentation = "Documentation"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .book: return "book.fill"
        case .video: return "play.rectangle.fill"
        case .podcast: return "mic.fill"
        case .article: return "newspaper.fill"
        case .documentation: return "doc.text.fill"
        case .other: return "folder.fill"
        }
    }
}
