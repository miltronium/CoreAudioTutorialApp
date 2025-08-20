//
//  ProgressDashboardView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Progress Dashboard View
struct ProgressDashboardView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dataSyncManager: DataSyncManager
    
    var chapters: [TutorialChapter] {
        dataSyncManager.chapters
    }
    
    var sessions: [LearningSession] {
        dataSyncManager.sessions
    }
    
    var overallProgress: Double {
        guard !chapters.isEmpty else { return 0 }
        let totalProgress = chapters.reduce(0) { $0 + $1.progress }
        return totalProgress / Double(chapters.count)
    }
    
    var completedSessions: Int {
        sessions.filter { $0.isCompleted }.count
    }
    
    var totalTimeSpent: TimeInterval {
        sessions.reduce(0) { $0 + $1.timeSpent }
    }
    
    var completedChapters: Int {
        chapters.filter { $0.isCompleted }.count
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Progress Dashboard")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Your CoreAudio Learning Journey")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom)
                
                // Overall Stats Cards
                HStack(spacing: 20) {
                    StatCard(
                        title: "Overall Progress",
                        value: "\(Int(overallProgress * 100))%",
                        icon: "chart.line.uptrend.xyaxis",
                        color: .blue
                    )
                    
                    StatCard(
                        title: "Completed Chapters",
                        value: "\(completedChapters)/\(chapters.count)",
                        icon: "book.closed.fill",
                        color: .green
                    )
                    
                    StatCard(
                        title: "Completed Sessions",
                        value: "\(completedSessions)/\(sessions.count)",
                        icon: "checkmark.circle.fill",
                        color: .orange
                    )
                    
                    StatCard(
                        title: "Time Invested",
                        value: formatTime(totalTimeSpent),
                        icon: "clock.fill",
                        color: .purple
                    )
                }
                
                // Current Streak and Goals
                HStack(spacing: 20) {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Current Streak", systemImage: "flame.fill")
                                .font(.headline)
                                .foregroundColor(.orange)
                            
                            HStack {
                                Text("\(appState.currentStreak)")
                                    .font(.system(size: 48, weight: .bold))
                                Text("days")
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text("Keep up the great work!")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Daily Goal", systemImage: "target")
                                .font(.headline)
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("\(appState.todayLearningMinutes)")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    Text("/ \(appState.dailyGoalMinutes) min")
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                }
                                
                                ProgressView(value: Double(appState.todayLearningMinutes) / Double(appState.dailyGoalMinutes))
                                    .tint(.blue)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                // Chapter Progress Grid
                VStack(alignment: .leading, spacing: 16) {
                    Text("Chapter Progress")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 250))], spacing: 16) {
                        ForEach(chapters.sorted(by: { $0.chapterNumber < $1.chapterNumber })) { chapter in
                            ChapterProgressCard(chapter: chapter)
                        }
                    }
                }
                
                // Recent Activity
                if !sessions.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recent Activity")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        VStack(spacing: 8) {
                            ForEach(recentSessions.prefix(5)) { session in
                                RecentActivityRow(session: session)
                            }
                        }
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(12)
                    }
                }
                
                // Language Proficiency
                if let metrics = dataSyncManager.chapters.first {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Language Proficiency")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        VStack(spacing: 12) {
                            LanguageProficiencyRow(language: "C", proficiency: 0.3)
                            LanguageProficiencyRow(language: "C++", proficiency: 0.2)
                            LanguageProficiencyRow(language: "Objective-C", proficiency: 0.1)
                            LanguageProficiencyRow(language: "Swift", proficiency: 0.4)
                            LanguageProficiencyRow(language: "SwiftUI", proficiency: 0.5)
                        }
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Progress")
    }
    
    private var recentSessions: [LearningSession] {
        sessions.sorted {
            ($0.completionDate ?? Date.distantPast) > ($1.completionDate ?? Date.distantPast)
        }
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Stat Card Component
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        GroupBox {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(color)
                
                VStack(spacing: 4) {
                    Text(value)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Chapter Progress Card
struct ChapterProgressCard: View {
    let chapter: TutorialChapter
    
    var sessionsCompleted: Int {
        chapter.sessions?.filter { $0.isCompleted }.count ?? 0
    }
    
    var totalSessions: Int {
        chapter.sessions?.count ?? 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Chapter \(chapter.chapterNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(chapter.title)
                        .font(.headline)
                        .lineLimit(2)
                }
                
                Spacer()
                
                if chapter.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            ProgressView(value: chapter.progress)
                .progressViewStyle(.linear)
            
            HStack {
                Text("\(chapter.progressPercentage)%")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if totalSessions > 0 {
                    Text("\(sessionsCompleted)/\(totalSessions) sessions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}

// MARK: - Recent Activity Row
struct RecentActivityRow: View {
    let session: LearningSession
    
    var body: some View {
        HStack {
            Image(systemName: session.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(session.isCompleted ? .green : .gray)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Session \(session.sessionNumber): \(session.title)")
                    .font(.subheadline)
                
                if let chapter = session.chapter {
                    Text("Chapter \(chapter.chapterNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if let completionDate = session.completionDate {
                Text(completionDate, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Language Proficiency Row
struct LanguageProficiencyRow: View {
    let language: String
    let proficiency: Double
    
    var proficiencyLevel: String {
        switch proficiency {
        case 0..<0.2: return "Beginner"
        case 0.2..<0.4: return "Elementary"
        case 0.4..<0.6: return "Intermediate"
        case 0.6..<0.8: return "Advanced"
        case 0.8...1.0: return "Expert"
        default: return "Unknown"
        }
    }
    
    var proficiencyColor: Color {
        switch proficiency {
        case 0..<0.2: return .red
        case 0.2..<0.4: return .orange
        case 0.4..<0.6: return .yellow
        case 0.6..<0.8: return .green
        case 0.8...1.0: return .blue
        default: return .gray
        }
    }
    
    var body: some View {
        HStack {
            Text(language)
                .font(.body)
                .fontWeight(.medium)
                .frame(width: 100, alignment: .leading)
            
            ProgressView(value: proficiency)
                .progressViewStyle(.linear)
                .tint(proficiencyColor)
            
            Text(proficiencyLevel)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .trailing)
        }
    }
}
