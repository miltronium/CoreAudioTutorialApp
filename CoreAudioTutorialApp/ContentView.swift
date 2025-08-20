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
    @Query private var chapters: [TutorialChapter]
    
    @State private var selectedChapter: TutorialChapter?
    @State private var selectedSession: LearningSession?
    @State private var showingNewChapterSheet = false
    
    var body: some View {
        NavigationSplitView {
            // Sidebar - Chapter List
            ChapterSidebarView(
                chapters: chapters,
                selectedChapter: $selectedChapter,
                showingNewChapterSheet: $showingNewChapterSheet
            )
        } content: {
            // Middle Panel - Session List
            if let chapter = selectedChapter {
                SessionListView(
                    chapter: chapter,
                    selectedSession: $selectedSession
                )
            } else {
                ContentUnavailableView(
                    "Select a Chapter",
                    systemImage: "book.closed",
                    description: Text("Choose a chapter from the sidebar to view sessions")
                )
            }
        } detail: {
            // Detail Panel - Session Content
            if let session = selectedSession {
                SessionDetailView(session: session)
            } else {
                WelcomeView()
            }
        }
        .sheet(isPresented: $showingNewChapterSheet) {
            NewChapterView()
        }
        .onAppear {
            setupInitialData()
        }
    }
    
    private func setupInitialData() {
        if chapters.isEmpty {
            createInitialChapters()
        }
    }
    
    private func createInitialChapters() {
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
            modelContext.insert(chapter)
        }
        
        try? modelContext.save()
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
            
            ProgressView(value: chapter.progressPercentage / 100)
                .progressViewStyle(LinearProgressViewStyle())
            
            HStack {
                Text("\(Int(chapter.progressPercentage))% complete")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(chapter.estimatedHours, specifier: "%.0f")h")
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
                .foregroundColor(.blue)
            
            Text("CoreAudio + AI/ML Tutorial")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Full-Stack Language Mastery")
                .font(.title2)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 10) {
                FeatureRow(icon: "c.circle", title: "C Programming", description: "System-level audio processing")
                FeatureRow(icon: "plus.circle", title: "C++ Development", description: "High-performance audio engines")
                FeatureRow(icon: "apple.logo", title: "Objective-C", description: "Apple framework integration")
                FeatureRow(icon: "swift", title: "Swift", description: "Modern app development")
                FeatureRow(icon: "paintbrush", title: "SwiftUI", description: "Declarative user interfaces")
                FeatureRow(icon: "brain", title: "AI/ML Integration", description: "CoreML and TensorFlow")
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            Text("Select a chapter to begin your journey!")
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 30)
                .foregroundColor(.blue)
            
            VStack(alignment: .leading) {
                Text(title)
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
    
    @State private var chapterNumber: String = ""
    @State private var title: String = ""
    @State private var estimatedHours: String = "8"
    
    var body: some View {
        NavigationView {
            Form {
                Section("Chapter Information") {
                    TextField("Chapter Number", text: $chapterNumber)
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                    
                    TextField("Chapter Title", text: $title)
                    
                    TextField("Estimated Hours", text: $estimatedHours)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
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
                        createChapter()
                    }
                    .disabled(chapterNumber.isEmpty || title.isEmpty)
                }
            }
        }
    }
    
    private func createChapter() {
        guard let number = Int(chapterNumber),
              let hours = Double(estimatedHours) else { return }
        
        let chapter = TutorialChapter(
            chapterNumber: number,
            title: title,
            estimatedHours: hours
        )
        
        modelContext.insert(chapter)
        try? modelContext.save()
        dismiss()
    }
}
