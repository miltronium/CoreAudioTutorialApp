//
//  ChapterListContentView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Chapter List Content View
struct ChapterListContentView: View {
    let chapters: [TutorialChapter]
    @Binding var selectedChapter: TutorialChapter?
    @State private var showingNewChapter = false
    
    var sortedChapters: [TutorialChapter] {
        chapters.sorted { $0.chapterNumber < $1.chapterNumber }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("All Chapters")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Select a chapter to view its sessions and content")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: { showingNewChapter = true }) {
                        Label("New Chapter", systemImage: "plus")
                    }
                }
                .padding(.horizontal)
                
                // Chapter List
                LazyVStack(spacing: 12) {
                    ForEach(sortedChapters) { chapter in
                        ChapterListItem(
                            chapter: chapter,
                            isSelected: selectedChapter?.id == chapter.id
                        ) {
                            selectedChapter = chapter
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Chapters")
        .sheet(isPresented: $showingNewChapter) {
            NewChapterView()
        }
    }
}

// MARK: - Chapter List Item
struct ChapterListItem: View {
    let chapter: TutorialChapter
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Chapter Number Badge
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.accentColor : Color.gray.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Text("\(chapter.chapterNumber)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isSelected ? .white : .primary)
                }
                
                // Chapter Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(chapter.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack(spacing: 12) {
                        if !chapter.languageFocus.isEmpty {
                            Label(chapter.languageFocus, systemImage: "chevron.left.forwardslash.chevron.right")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                        
                        if !chapter.aimlFocus.isEmpty {
                            Label(chapter.aimlFocus, systemImage: "brain")
                                .font(.caption)
                                .foregroundColor(.purple)
                        }
                        
                        Label("\(Int(chapter.estimatedHours))h", systemImage: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Progress Bar
                    ProgressView(value: chapter.progress)
                        .tint(progressColor(for: chapter.progress))
                    
                    HStack {
                        Text("\(chapter.progressPercentage)% Complete")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        if let sessions = chapter.sessions {
                            Text("\(sessions.count) sessions")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Status Indicators
                VStack(alignment: .trailing, spacing: 8) {
                    if chapter.isCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                            .font(.title3)
                    }
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .opacity(0.5)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.accentColor.opacity(0.1) : Color(NSColor.controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func progressColor(for progress: Double) -> Color {
        switch progress {
        case 0: return .gray
        case 0..<0.3: return .red
        case 0.3..<0.6: return .orange
        case 0.6..<1.0: return .yellow
        default: return .green
        }
    }
}

// MARK: - Resources View Placeholder
struct ResourcesView: View {
    var body: some View {
        ContentUnavailableView(
            "Resources",
            systemImage: "folder",
            description: Text("Resource management coming soon")
        )
    }
}
