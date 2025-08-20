//
//  ChapterNavigationView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import SwiftUI
import SwiftData

// MARK: - Chapter Navigation View
struct ChapterNavigationView: View {
    @EnvironmentObject var dataSyncManager: DataSyncManager
    @EnvironmentObject var appState: AppState
    @State private var selectedChapter: TutorialChapter?
    @State private var showingChapterDetail = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    ChapterNavigationHeader()
                    
                    // Chapter Grid
                    ChapterGridView(
                        chapters: dataSyncManager.chapters,
                        selectedChapter: $selectedChapter,
                        showingDetail: $showingChapterDetail
                    )
                    
                    // Quick Stats
                    ChapterProgressSummary(chapters: dataSyncManager.chapters)
                }
                .padding()
            }
            .navigationTitle("CoreAudio Tutorial Chapters")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .sheet(item: $selectedChapter) { chapter in
                ChapterDetailView(chapter: chapter)
                    .environmentObject(dataSyncManager)
            }
        }
    }
}

// MARK: - Chapter Navigation Header
struct ChapterNavigationHeader: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.pages")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
                .symbolRenderingMode(.hierarchical)
            
            Text("Learning CoreAudio")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Click any chapter to add content and track your progress")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical)
    }
}

// MARK: - Chapter Grid View
struct ChapterGridView: View {
    let chapters: [TutorialChapter]
    @Binding var selectedChapter: TutorialChapter?
    @Binding var showingDetail: Bool
    
    let columns = [
        GridItem(.adaptive(minimum: 300), spacing: 16)
    ]
    
    var sortedChapters: [TutorialChapter] {
        chapters.sorted { $0.chapterNumber < $1.chapterNumber }
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(sortedChapters) { chapter in
                ChapterCard(chapter: chapter) {
                    selectedChapter = chapter
                    showingDetail = true
                }
            }
            
            // Add New Chapter Card
            AddChapterCard()
        }
    }
}

// MARK: - Chapter Card
struct ChapterCard: View {
    let chapter: TutorialChapter
    let action: () -> Void
    
    var progressColor: Color {
        switch chapter.progress {
        case 0: return .gray
        case 0..<0.3: return .red
        case 0.3..<0.6: return .orange
        case 0.6..<1.0: return .yellow
        default: return .green
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                // Chapter Header
                HStack {
                    Text("Chapter \(chapter.chapterNumber)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if chapter.isCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.title3)
                    }
                }
                
                // Title
                Text(chapter.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                // Language Focus
                if !chapter.languageFocus.isEmpty {
                    Label(chapter.languageFocus, systemImage: "chevron.left.forwardslash.chevron.right")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                // Progress Bar
                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: chapter.progress)
                        .tint(progressColor)
                    
                    HStack {
                        Text("\(chapter.progressPercentage)% Complete")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(chapter.sessionCount) sessions")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Stats Row
                HStack(spacing: 16) {
                    if let sessions = chapter.sessions {
                        let completedSessions = sessions.filter { $0.isCompleted }.count
                        Label("\(completedSessions)/\(sessions.count)", systemImage: "checklist")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Label("\(Int(chapter.estimatedHours))h", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
        .animation(.easeInOut(duration: 0.1), value: chapter.progress)
    }
}

// MARK: - Add Chapter Card
struct AddChapterCard: View {
    @State private var showingNewChapter = false
    @EnvironmentObject var dataSyncManager: DataSyncManager
    
    var body: some View {
        Button(action: { showingNewChapter = true }) {
            VStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.accentColor)
                
                Text("Add New Chapter")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("Create a custom chapter")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                    .foregroundColor(.gray.opacity(0.3))
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingNewChapter) {
            NewChapterView()
                .environmentObject(dataSyncManager)
        }
    }
}

// MARK: - Chapter Progress Summary
struct ChapterProgressSummary: View {
    let chapters: [TutorialChapter]
    
    var completedChapters: Int {
        chapters.filter { $0.isCompleted }.count
    }
    
    var totalProgress: Double {
        guard !chapters.isEmpty else { return 0 }
        return chapters.reduce(0) { $0 + $1.progress } / Double(chapters.count)
    }
    
    var totalSessions: Int {
        chapters.reduce(0) { $0 + ($1.sessions?.count ?? 0) }
    }
    
    var completedSessions: Int {
        chapters.reduce(0) { total, chapter in
            total + (chapter.sessions?.filter { $0.isCompleted }.count ?? 0)
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Overall Progress")
                .font(.headline)
            
            ProgressView(value: totalProgress)
                .tint(.accentColor)
            
            HStack(spacing: 30) {
                VStack {
                    Text("\(completedChapters)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("of \(chapters.count) chapters")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                    .frame(height: 40)
                
                VStack {
                    Text("\(completedSessions)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("of \(totalSessions) sessions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                    .frame(height: 40)
                
                VStack {
                    Text("\(Int(totalProgress * 100))%")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("complete")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}
