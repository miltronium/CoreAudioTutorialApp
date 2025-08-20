//
//  ContentView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
//
//
//  ContentView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
//
//
//  ContentView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var dataSyncManager: DataSyncManager
    @EnvironmentObject var appState: AppState
    
    @State private var showingNewChapterSheet = false
    
    var body: some View {
        NavigationSplitView {
            // Sidebar - Chapter List (using real-time data)
            ChapterSidebarView(
                chapters: dataSyncManager.chapters,
                selectedChapter: $appState.selectedChapter,
                showingNewChapterSheet: $showingNewChapterSheet
            )
            .refreshable {
                await dataSyncManager.refreshAllData()
            }
        } content: {
            // Middle Panel - Session List
            if let chapter = appState.selectedChapter {
                SessionListView(
                    chapter: chapter,
                    selectedSession: $appState.selectedSession
                )
                .id(chapter.id) // Force refresh when chapter changes
            } else {
                ContentUnavailableView(
                    "Select a Chapter",
                    systemImage: "book.closed",
                    description: Text("Choose a chapter from the sidebar to view sessions")
                )
            }
        } detail: {
            // Detail Panel - Session Content
            if let session = appState.selectedSession {
                SessionDetailView(session: session)
                    .id(session.id) // Force refresh when session changes
            } else {
                WelcomeView()
            }
        }
        .sheet(isPresented: $showingNewChapterSheet) {
            NewChapterView()
                .environmentObject(dataSyncManager)
        }
        .task {
            await setupInitialDataIfNeeded()
        }
        // Observe data changes
        .onReceive(dataSyncManager.$lastUpdate) { _ in
            // Force UI refresh when data updates
            appState.triggerRefresh()
        }
    }
    
    @MainActor
    private func setupInitialDataIfNeeded() async {
        if dataSyncManager.chapters.isEmpty {
            await createInitialChapters()
        }
    }
    
    @MainActor
    private func createInitialChapters() async {
        let chapterData = [
            (1, "Introduction to Core Audio", 8.0),
            (2, "Audio Data Formats", 10.0),
            (3, "Audio Files and Streams", 12.0),
            (4, "Audio Units", 16.0),
            (5, "Audio Processing Graphs", 14.0),
            (6, "Audio Conversion", 10.0),
            (7, "Audio Recording", 12.0),
            (8, "Audio Playback", 10.0),
            (9, "Audio Units Development", 20.0),
            (10, "Performance Optimization", 8.0),
            (11, "Advanced Topics", 15.0),
            (12, "AI/ML Integration", 20.0)
        ]
        
        for (number, title, hours) in chapterData {
            let chapter = TutorialChapter(
                chapterNumber: number,
                title: title,
                estimatedHours: hours
            )
            await dataSyncManager.addChapter(chapter)
        }
    }
}

// MARK: - Chapter Sidebar
struct ChapterSidebarView: View {
    let chapters: [TutorialChapter]
    @Binding var selectedChapter: TutorialChapter?
    @Binding var showingNewChapterSheet: Bool
    
    var body: some View {
        List(chapters.sorted { $0.chapterNumber < $1.chapterNumber }, selection: $selectedChapter) { chapter in
            NavigationLink(value: chapter) {
                ChapterRowView(chapter: chapter)
            }
        }
        .navigationTitle("Chapters")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Chapter", systemImage: "plus") {
                    showingNewChapterSheet = true
                }
            }
        }
    }
}

// MARK: - Chapter Row
struct ChapterRowView: View {
    let chapter: TutorialChapter
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Chapter \(chapter.chapterNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if chapter.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            Text(chapter.title)
                .font(.headline)
                .lineLimit(2)
            
            // Fixed: Using progress directly (0.0 to 1.0 range)
            ProgressView(value: chapter.progress)
                .progressViewStyle(LinearProgressViewStyle())
            
            HStack {
                Text("\(chapter.progressPercentage)% complete")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(Int(chapter.estimatedHours))h")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "waveform.and.mic")
                .font(.system(size: 80))
                .foregroundColor(.accentColor)
                .symbolRenderingMode(.hierarchical)
            
            Text("CoreAudio + AI/ML Tutorial")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Full-Stack Language Mastery")
                .font(.title2)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 12) {
                FeatureRow(
                    icon: "c.circle.fill",
                    title: "C Programming",
                    description: "System-level audio processing",
                    color: .blue
                )
                FeatureRow(
                    icon: "plus.circle.fill",
                    title: "C++ Development",
                    description: "High-performance audio engines",
                    color: .purple
                )
                FeatureRow(
                    icon: "apple.logo",
                    title: "Objective-C",
                    description: "Apple framework integration",
                    color: .gray
                )
                FeatureRow(
                    icon: "swift",
                    title: "Swift",
                    description: "Modern app development",
                    color: .orange
                )
                FeatureRow(
                    icon: "uiwindow.split.2x1",
                    title: "SwiftUI",
                    description: "Declarative user interfaces",
                    color: .pink
                )
                FeatureRow(
                    icon: "brain",
                    title: "AI/ML Integration",
                    description: "CoreML and TensorFlow",
                    color: .green
                )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(NSColor.controlBackgroundColor))
            )
            
            Text("Select a chapter to begin your journey!")
                .foregroundColor(.secondary)
                .font(.callout)
        }
        .padding()
        .frame(maxWidth: 600)
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: 32)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.semibold)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - New Chapter View
struct NewChapterView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataSyncManager: DataSyncManager
    
    @State private var chapterNumber: String = ""
    @State private var title: String = ""
    @State private var estimatedHours: String = "8"
    @State private var bookAlignment: String = ""
    @State private var languageFocus: String = ""
    @State private var aimlFocus: String = ""
    
    // For number formatting
    private let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 1
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Chapter Information") {
                    HStack {
                        Text("Chapter Number")
                        Spacer()
                        TextField("Number", text: $chapterNumber)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                            #if os(iOS)
                            .keyboardType(.numberPad)
                            #endif
                    }
                    
                    TextField("Chapter Title", text: $title)
                    
                    HStack {
                        Text("Estimated Hours")
                        Spacer()
                        TextField("Hours", text: $estimatedHours)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                            #if os(iOS)
                            .keyboardType(.decimalPad)
                            #endif
                    }
                }
                
                Section("Additional Details") {
                    TextField("Book Alignment", text: $bookAlignment)
                        .help("Reference to 'Learning CoreAudio' book chapter")
                    
                    TextField("Language Focus", text: $languageFocus)
                        .help("Primary programming language for this chapter")
                    
                    TextField("AI/ML Focus", text: $aimlFocus)
                        .help("Machine learning concepts covered")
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
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task {
                            await createChapter()
                        }
                    }
                    .disabled(chapterNumber.isEmpty || title.isEmpty)
                }
            }
        }
        .frame(minWidth: 400, minHeight: 300)
    }
    
    private func createChapter() async {
        guard let number = Int(chapterNumber),
              let hours = Double(estimatedHours) else { return }
        
        let chapter = TutorialChapter(
            chapterNumber: number,
            title: title,
            bookAlignment: bookAlignment,
            languageFocus: languageFocus,
            aimlFocus: aimlFocus,
            estimatedHours: hours
        )
        
        await dataSyncManager.addChapter(chapter)
        dismiss()
    }
}

// MARK: - Preview
#Preview("Content View") {
    ContentView()
        .modelContainer(for: [
            TutorialChapter.self,
            LearningSession.self,
            DocumentNote.self,
            CodeSnippet.self
        ], inMemory: true)
}
