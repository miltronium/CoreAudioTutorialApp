//
//  ChapterDetailView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import SwiftUI
import SwiftData

// MARK: - Chapter Detail View
struct ChapterDetailView: View {
    let chapter: TutorialChapter
    @EnvironmentObject var dataSyncManager: DataSyncManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTab = 0
    @State private var showingAddContent = false
    @State private var contentType: ContentType = .session
    
    enum ContentType: String, CaseIterable {
        case session = "Session"
        case note = "Note"
        case resource = "Resource"
        case objective = "Objective"
        
        var icon: String {
            switch self {
            case .session: return "book"
            case .note: return "note.text"
            case .resource: return "link"
            case .objective: return "target"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Chapter Header
                ChapterDetailHeader(chapter: chapter)
                
                // Tab Selection
                Picker("Content", selection: $selectedTab) {
                    Text("Sessions").tag(0)
                    Text("Overview").tag(1)
                    Text("Resources").tag(2)
                    Text("Progress").tag(3)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Tab Content
                TabView(selection: $selectedTab) {
                    ChapterSessionsTab(chapter: chapter)
                        .tag(0)
                    
                    ChapterOverviewTab(chapter: chapter)
                        .tag(1)
                    
                    ChapterResourcesTab(chapter: chapter)
                        .tag(2)
                    
                    ChapterProgressTab(chapter: chapter)
                        .tag(3)
                }
                .tabViewStyle(.automatic)
            }
            .navigationTitle("Chapter \(chapter.chapterNumber): \(chapter.title)")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        ForEach(ContentType.allCases, id: \.self) { type in
                            Button(action: {
                                contentType = type
                                showingAddContent = true
                            }) {
                                Label("Add \(type.rawValue)", systemImage: type.icon)
                            }
                        }
                    } label: {
                        Label("Add Content", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddContent) {
                AddContentSheet(chapter: chapter, contentType: contentType)
                    .environmentObject(dataSyncManager)
            }
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}

// MARK: - Chapter Detail Header
struct ChapterDetailHeader: View {
    let chapter: TutorialChapter
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Chapter \(chapter.chapterNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(chapter.title)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if chapter.isCompleted {
                        Label("Completed", systemImage: "checkmark.seal.fill")
                            .foregroundColor(.green)
                    }
                    
                    Text("\(chapter.progressPercentage)% Complete")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Metadata
            HStack(spacing: 20) {
                if !chapter.bookAlignment.isEmpty {
                    Label(chapter.bookAlignment, systemImage: "book.closed")
                        .font(.caption)
                }
                
                if !chapter.languageFocus.isEmpty {
                    Label(chapter.languageFocus, systemImage: "chevron.left.forwardslash.chevron.right")
                        .font(.caption)
                }
                
                if !chapter.aimlFocus.isEmpty {
                    Label(chapter.aimlFocus, systemImage: "brain")
                        .font(.caption)
                }
                
                Label("\(Int(chapter.estimatedHours))h estimated", systemImage: "clock")
                    .font(.caption)
            }
            .foregroundColor(.secondary)
            
            ProgressView(value: chapter.progress)
                .tint(.accentColor)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
    }
}

// MARK: - Chapter Sessions Tab
struct ChapterSessionsTab: View {
    let chapter: TutorialChapter
    @EnvironmentObject var dataSyncManager: DataSyncManager
    @State private var showingNewSession = false
    @State private var selectedSession: LearningSession?
    
    var sessions: [LearningSession] {
        dataSyncManager.sessions(for: chapter).sorted { $0.sessionNumber < $1.sessionNumber }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Add Session Button
                Button(action: { showingNewSession = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add New Session")
                        Spacer()
                    }
                    .padding()
                    .background(Color.accentColor.opacity(0.1))
                    .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Sessions List
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "No Sessions Yet",
                        systemImage: "book",
                        description: Text("Add sessions to track your progress through this chapter")
                    )
                    .frame(height: 300)
                } else {
                    ForEach(sessions) { session in
                        SessionCard(session: session) {
                            selectedSession = session
                        }
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $showingNewSession) {
            NewSessionView(chapter: chapter)
                .environmentObject(dataSyncManager)
        }
        .sheet(item: $selectedSession) { session in
            SessionDetailView(session: session)
                .environmentObject(dataSyncManager)
        }
    }
}

// MARK: - Session Card
struct SessionCard: View {
    let session: LearningSession
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                // Stage Indicator
                VStack {
                    Image(systemName: session.implementationStage.icon)
                        .font(.title2)
                        .foregroundColor(Color(session.implementationStage.color))
                    Text(session.implementationStage.rawValue)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(width: 60)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Session \(session.sessionNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(session.title)
                        .font(.headline)
                    
                    if !session.focus.isEmpty {
                        Text(session.focus)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if session.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                    
                    if session.timeSpent > 0 {
                        Text(formatTime(session.timeSpent))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

// MARK: - Chapter Overview Tab
struct ChapterOverviewTab: View {
    let chapter: TutorialChapter
    @State private var editingObjectives = false
    @State private var newObjective = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Book Alignment
                GroupBox(label: Label("Book Alignment", systemImage: "book.closed")) {
                    Text(chapter.bookAlignment.isEmpty ? "Not specified" : chapter.bookAlignment)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // Learning Objectives
                GroupBox(label: Label("Learning Objectives", systemImage: "target")) {
                    VStack(alignment: .leading, spacing: 8) {
                        if chapter.learningObjectives.isEmpty {
                            Text("No objectives added yet")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(chapter.learningObjectives, id: \.self) { objective in
                                HStack(alignment: .top) {
                                    Image(systemName: "checkmark.circle")
                                        .foregroundColor(.blue)
                                    Text(objective)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // Technical Focus
                HStack(spacing: 20) {
                    GroupBox(label: Label("Language Focus", systemImage: "chevron.left.forwardslash.chevron.right")) {
                        Text(chapter.languageFocus.isEmpty ? "Not specified" : chapter.languageFocus)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    GroupBox(label: Label("AI/ML Focus", systemImage: "brain")) {
                        Text(chapter.aimlFocus.isEmpty ? "Not specified" : chapter.aimlFocus)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Chapter Resources Tab
struct ChapterResourcesTab: View {
    let chapter: TutorialChapter
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Resources")
                    .font(.headline)
                
                ContentUnavailableView(
                    "Resources Coming Soon",
                    systemImage: "folder",
                    description: Text("Add links, files, and references for this chapter")
                )
                .frame(height: 300)
            }
            .padding()
        }
    }
}

// MARK: - Chapter Progress Tab
struct ChapterProgressTab: View {
    let chapter: TutorialChapter
    @EnvironmentObject var dataSyncManager: DataSyncManager
    
    var sessions: [LearningSession] {
        dataSyncManager.sessions(for: chapter)
    }
    
    var completedSessions: Int {
        sessions.filter { $0.isCompleted }.count
    }
    
    var totalTimeSpent: TimeInterval {
        sessions.reduce(0) { $0 + $1.timeSpent }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Progress Overview
                GroupBox {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Overall Progress")
                                .font(.headline)
                            Spacer()
                            Text("\(chapter.progressPercentage)%")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        ProgressView(value: chapter.progress)
                            .tint(.accentColor)
                        
                        HStack {
                            Label("\(completedSessions)/\(sessions.count) sessions", systemImage: "checkmark.circle")
                            Spacer()
                            Label(formatTime(totalTimeSpent), systemImage: "clock")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                }
                
                // Session Breakdown
                if !sessions.isEmpty {
                    GroupBox(label: Text("Session Progress")) {
                        VStack(spacing: 8) {
                            ForEach(sessions.sorted { $0.sessionNumber < $1.sessionNumber }) { session in
                                HStack {
                                    Image(systemName: session.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(session.isCompleted ? .green : .gray)
                                    
                                    Text("Session \(session.sessionNumber): \(session.title)")
                                        .font(.caption)
                                    
                                    Spacer()
                                    
                                    Text(session.implementationStage.rawValue)
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color(session.implementationStage.color).opacity(0.2))
                                        .cornerRadius(4)
                                }
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m total"
        }
        return "\(minutes)m total"
    }
}

// MARK: - Add Content Sheet
struct AddContentSheet: View {
    let chapter: TutorialChapter
    let contentType: ChapterDetailView.ContentType
    @EnvironmentObject var dataSyncManager: DataSyncManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Group {
                switch contentType {
                case .session:
                    NewSessionView(chapter: chapter)
                case .note:
                    Text("Add Note - Coming Soon")
                case .resource:
                    Text("Add Resource - Coming Soon")
                case .objective:
                    Text("Add Objective - Coming Soon")
                }
            }
            .environmentObject(dataSyncManager)
        }
    }
}
