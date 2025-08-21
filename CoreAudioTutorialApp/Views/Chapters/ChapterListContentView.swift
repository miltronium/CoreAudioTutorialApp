//
//  ChapterListContentView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import SwiftUI

struct ChapterListContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingNewChapterSheet = false
    @State private var selectedChapter: ChapterInfo?
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            List {
                // Search and filter section
                if !filteredChapters.isEmpty {
                    Section("Available Chapters") {
                        ForEach(filteredChapters) { chapter in
                            ChapterListRow(chapter: chapter)
                                .onTapGesture {
                                    selectedChapter = chapter
                                    appState.selectChapter(chapter.number)
                                }
                        }
                    }
                } else {
                    Section {
                        EmptyChapterListView(onAddChapter: {
                            showingNewChapterSheet = true
                        })
                    }
                }
                
                // Quick stats section
                if !appState.chapters.isEmpty {
                    Section("Statistics") {
                        ChapterStatsView()
                            .environmentObject(appState)
                    }
                }
                
                // Recent activity
                if !appState.recentItems.isEmpty {
                    Section("Recent Activity") {
                        ForEach(appState.recentItems.prefix(3)) { item in
                            RecentActivityRow(item: item)
                                .onTapGesture {
                                    appState.addToRecent(item)
                                }
                        }
                    }
                }
            }
            .navigationTitle("Chapters")
            .searchable(text: $searchText, prompt: "Search chapters...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Chapter") {
                        showingNewChapterSheet = true
                    }
                }
                
                ToolbarItem(placement: .secondaryAction) {
                    Menu("Options") {
                        Button("Sort by Difficulty") {
                            // TODO: Implement sorting
                        }
                        
                        Button("Sort by Progress") {
                            // TODO: Implement sorting
                        }
                        
                        Divider()
                        
                        Button("Export Progress") {
                            // TODO: Implement export
                        }
                    }
                }
            }
            .sheet(isPresented: $showingNewChapterSheet) {
                CreateNewChapterView()
                    .environmentObject(appState)
            }
            .sheet(item: $selectedChapter) { chapter in
                ChapterDetailSheet(chapter: chapter)
                    .environmentObject(appState)
            }
        }
    }
    
    private var filteredChapters: [ChapterInfo] {
        if searchText.isEmpty {
            return appState.chapters
        } else {
            return appState.chapters.filter { chapter in
                chapter.title.localizedCaseInsensitiveContains(searchText) ||
                chapter.description.localizedCaseInsensitiveContains(searchText) ||
                chapter.difficulty.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

// MARK: - Chapter List Row

struct ChapterListRow: View {
    let chapter: ChapterInfo
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        HStack {
            // Chapter number badge
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(chapter.difficulty.color.gradient)
                    .frame(width: 40, height: 40)
                
                Text("\(chapter.number)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(chapter.title)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(chapter.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    // Progress indicator
                    ProgressView(value: progressForChapter)
                        .progressViewStyle(LinearProgressViewStyle(tint: chapter.difficulty.color))
                        .frame(maxWidth: 100)
                    
                    Spacer()
                    
                    // Session count
                    HStack(spacing: 4) {
                        Image(systemName: "play.circle.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                        Text("\(chapter.sessionCount)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Duration
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                        Text(chapter.estimatedDuration)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                DifficultyBadge(difficulty: chapter.difficulty)
                
                Text("\(Int(progressForChapter * 100))%")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(chapter.difficulty.color)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
    
    private var progressForChapter: Double {
        // Calculate progress based on completed sessions
        let sessionKey = "\(chapter.number)."
        let completedSessions = appState.userProgress.completedSessions.filter {
            $0.hasPrefix(sessionKey)
        }.count
        return Double(completedSessions) / Double(chapter.sessionCount)
    }
}

struct DifficultyBadge: View {
    let difficulty: Difficulty
    
    var body: some View {
        Text(difficulty.rawValue)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(difficulty.color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(difficulty.color.opacity(0.15))
            .cornerRadius(6)
    }
}

// MARK: - Recent Activity Row

struct RecentActivityRow: View {
    let item: ContentItem
    
    var body: some View {
        HStack {
            Image(systemName: item.defaultIcon)
                .foregroundColor(item.type.color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.subheadline)
                    .lineLimit(1)
                
                if let chapter = item.metadata["chapter"] {
                    Text("Chapter \(chapter)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Chapter Statistics View

struct ChapterStatsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                StatCard(
                    title: "Total Chapters",
                    value: "\(appState.chapters.count)",
                    color: .blue,
                    icon: "book.fill"
                )
                
                StatCard(
                    title: "Completed",
                    value: "\(completedChapters)",
                    color: .green,
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "In Progress",
                    value: "\(inProgressChapters)",
                    color: .orange,
                    icon: "clock.fill"
                )
            }
            
            HStack {
                Text("Overall Progress")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(Int(overallProgress * 100))%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            ProgressView(value: overallProgress)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
        }
        .padding()
        .background(cardBackgroundColor)
        .cornerRadius(12)
    }
    
    private var completedChapters: Int {
        return appState.userProgress.completedChapters.count
    }
    
    private var inProgressChapters: Int {
        // Calculate chapters with partial completion
        var inProgress = 0
        for chapter in appState.chapters {
            let sessionKey = "\(chapter.number)."
            let completedSessions = appState.userProgress.completedSessions.filter {
                $0.hasPrefix(sessionKey)
            }.count
            
            if completedSessions > 0 && completedSessions < chapter.sessionCount {
                inProgress += 1
            }
        }
        return inProgress
    }
    
    private var overallProgress: Double {
        guard !appState.chapters.isEmpty else { return 0.0 }
        return Double(completedChapters) / Double(appState.chapters.count)
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Empty State View

struct EmptyChapterListView: View {
    let onAddChapter: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No Chapters Available")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Start your CoreAudio learning journey by adding your first chapter.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Add First Chapter") {
                onAddChapter()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

// MARK: - Create New Chapter View

struct CreateNewChapterView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState
    
    @State private var title = ""
    @State private var description = ""
    @State private var difficulty: Difficulty = .beginner
    @State private var estimatedDuration = ""
    @State private var sessionCount = 4
    @State private var primaryLanguage: ProgrammingLanguage = .c
    @State private var aiMLFocus = ""
    @State private var isCreating = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Chapter Information") {
                    TextField("Chapter Title", text: $title)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Description", text: $description, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)
                }
                
                Section("Configuration") {
                    Picker("Difficulty Level", selection: $difficulty) {
                        ForEach(Difficulty.allCases, id: \.self) { level in
                            HStack {
                                Circle()
                                    .fill(level.color)
                                    .frame(width: 12, height: 12)
                                Text(level.rawValue)
                            }
                            .tag(level)
                        }
                    }
                    
                    Picker("Primary Language", selection: $primaryLanguage) {
                        ForEach(ProgrammingLanguage.allCases, id: \.self) { language in
                            HStack {
                                Image(systemName: language.icon)
                                    .foregroundColor(language.color)
                                Text(language.rawValue)
                            }
                            .tag(language)
                        }
                    }
                    
                    Stepper("Sessions: \(sessionCount)", value: $sessionCount, in: 1...20)
                    
                    TextField("Estimated Duration", text: $estimatedDuration)
                        .textFieldStyle(.roundedBorder)
                        .placeholder(when: estimatedDuration.isEmpty) {
                            Text("e.g., 2.5 hours")
                        }
                    
                    TextField("AI/ML Focus (Optional)", text: $aiMLFocus)
                        .textFieldStyle(.roundedBorder)
                        .placeholder(when: aiMLFocus.isEmpty) {
                            Text("e.g., Audio Feature Extraction")
                        }
                }
                
                Section("Preview") {
                    if !title.isEmpty {
                        ChapterPreviewCard(
                            title: title,
                            description: description.isEmpty ? "No description provided" : description,
                            difficulty: difficulty,
                            sessionCount: sessionCount,
                            estimatedDuration: estimatedDuration.isEmpty ? "Not specified" : estimatedDuration,
                            primaryLanguage: primaryLanguage,
                            aiMLFocus: aiMLFocus.isEmpty ? nil : aiMLFocus
                        )
                    } else {
                        Text("Enter a title to see preview")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                    }
                }
                
                Section {
                    Button("Create Chapter") {
                        createChapter()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(title.isEmpty || description.isEmpty || isCreating)
                    .buttonStyle(.borderedProminent)
                    
                    if isCreating {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Creating chapter...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("New Chapter")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func createChapter() {
        isCreating = true
        
        // Simulate chapter creation process
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            
            await MainActor.run {
                let nextChapterNumber = (appState.chapters.map { $0.number }.max() ?? 0) + 1
                
                let newChapter = ChapterInfo(
                    number: nextChapterNumber,
                    title: title,
                    description: description,
                    difficulty: difficulty,
                    sessionCount: sessionCount,
                    estimatedDuration: estimatedDuration.isEmpty ? "TBD" : estimatedDuration,
                    topics: [], // Would be filled in a real implementation
                    prerequisites: [],
                    primaryLanguage: primaryLanguage,
                    secondaryLanguages: [],
                    aiMLFocus: aiMLFocus.isEmpty ? nil : aiMLFocus,
                    mlTechniques: [],
                    coreAudioObjectives: [],
                    languageObjectives: [],
                    practicalSkills: []
                )
                
                appState.chapters.append(newChapter)
                
                isCreating = false
                dismiss()
            }
        }
    }
}

struct ChapterPreviewCard: View {
    let title: String
    let description: String
    let difficulty: Difficulty
    let sessionCount: Int
    let estimatedDuration: String
    let primaryLanguage: ProgrammingLanguage
    let aiMLFocus: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                DifficultyBadge(difficulty: difficulty)
            }
            
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)
            
            HStack {
                Label("\(sessionCount) sessions", systemImage: "play.circle")
                    .font(.caption)
                
                Spacer()
                
                Label(estimatedDuration, systemImage: "clock")
                    .font(.caption)
                
                Spacer()
                
                HStack(spacing: 2) {
                    Image(systemName: primaryLanguage.icon)
                        .foregroundColor(primaryLanguage.color)
                    Text(primaryLanguage.rawValue)
                }
                .font(.caption)
            }
            .foregroundColor(.secondary)
            
            if let aiML = aiMLFocus, !aiML.isEmpty {
                Text("AI/ML: \(aiML)")
                    .font(.caption2)
                    .foregroundColor(.purple)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding()
        .background(difficulty.color.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Chapter Detail Sheet

struct ChapterDetailSheet: View {
    let chapter: ChapterInfo
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Chapter header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(chapter.difficulty.color.gradient)
                                    .frame(width: 60, height: 60)
                                
                                Text("\(chapter.number)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(chapter.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                HStack {
                                    DifficultyBadge(difficulty: chapter.difficulty)
                                    Text("•")
                                        .foregroundColor(.secondary)
                                    Text("\(chapter.sessionCount) sessions")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Text("•")
                                        .foregroundColor(.secondary)
                                    Text(chapter.estimatedDuration)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                        }
                        
                        Text(chapter.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        // Language focus
                        HStack {
                            Text("Primary Language:")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            HStack(spacing: 4) {
                                Image(systemName: chapter.primaryLanguage.icon)
                                    .foregroundColor(chapter.primaryLanguage.color)
                                Text(chapter.primaryLanguage.rawValue)
                                    .fontWeight(.medium)
                                    .foregroundColor(chapter.primaryLanguage.color)
                            }
                        }
                        
                        // AI/ML focus
                        if let aiMLFocus = chapter.aiMLFocus {
                            HStack {
                                Text("AI/ML Focus:")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Text(aiMLFocus)
                                    .font(.subheadline)
                                    .foregroundColor(.purple)
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Session breakdown
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sessions")
                            .font(.headline)
                        
                        ForEach(1...chapter.sessionCount, id: \.self) { sessionNumber in
                            SessionPreviewRow(
                                chapterNumber: chapter.number,
                                sessionNumber: sessionNumber,
                                isCompleted: appState.userProgress.completedSessions.contains("\(chapter.number).\(sessionNumber)")
                            )
                        }
                    }
                    
                    // Actions
                    VStack(spacing: 12) {
                        Button("Start Chapter") {
                            appState.selectChapter(chapter.number)
                            dismiss()
                        }
                        .frame(maxWidth: .infinity)
                        .buttonStyle(.borderedProminent)
                        
                        Button("View Chapter Content") {
                            appState.selectChapter(chapter.number)
                            dismiss()
                        }
                        .frame(maxWidth: .infinity)
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
            }
            .navigationTitle("Chapter Details")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SessionPreviewRow: View {
    let chapterNumber: Int
    let sessionNumber: Int
    let isCompleted: Bool
    
    var body: some View {
        HStack {
            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isCompleted ? .green : .secondary)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Session \(sessionNumber)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(sessionTitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isCompleted {
                Text("Complete")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(.green)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.green.opacity(0.15))
                    .cornerRadius(4)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(cardBackgroundColor)
        .cornerRadius(8)
    }
    
    private var sessionTitle: String {
        // Generate appropriate session titles based on chapter content
        switch (chapterNumber, sessionNumber) {
        case (1, 1): return "Introduction to Core Audio"
        case (1, 2): return "Audio File Metadata"
        case (1, 3): return "Error Handling Best Practices"
        case (1, 4): return "AudioStreamBasicDescription"
        case (2, 1): return "Audio File Services Overview"
        case (2, 2): return "Reading Audio Files"
        case (2, 3): return "Writing Audio Files"
        case (2, 4): return "Format Conversion"
        case (3, 1): return "DSP Fundamentals"
        case (3, 2): return "Audio Processing Graphs"
        case (3, 3): return "Real-time Processing"
        case (3, 4): return "Effects and Filters"
        case (3, 5): return "Advanced Processing"
        default: return "Session Content"
        }
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.tertiarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

// MARK: - Preview

#Preview {
    ChapterListContentView()
        .environmentObject(AppState())
}
