//
//  ProgressDashboardView.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//
import SwiftUI
import Charts

// MARK: - Achievements Section (DEFINED FIRST)

struct AchievementsSection: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Achievements")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(sampleAchievements) { achievement in
                    AchievementBadge(achievement: achievement)
                }
            }
        }
    }
    
    private var sampleAchievements: [Achievement] {
        [
            Achievement(
                title: "First Steps",
                description: "Complete Chapter 1",
                icon: "star.fill",
                color: "yellow",
                unlockedDate: appState.userProgress.completedChapters.contains(1) ? Date() : nil,
                requirement: .completedChapters(1)
            ),
            Achievement(
                title: "Audio Expert",
                description: "Complete 5 chapters",
                icon: "crown.fill",
                color: "orange",
                unlockedDate: appState.userProgress.completedChapters.count >= 5 ? Date() : nil,
                requirement: .completedChapters(5)
            ),
            Achievement(
                title: "Note Taker",
                description: "Create 10 notes",
                icon: "pencil.circle.fill",
                color: "blue",
                unlockedDate: (appState.favoriteItems.count + appState.recentItems.count) >= 10 ? Date() : nil,
                requirement: .createdNotes(10)
            )
        ]
    }
}

struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(achievement.isUnlocked ? colorFromString(achievement.color) : .secondary)
            
            Text(achievement.title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(achievement.isUnlocked ? .primary : .secondary)
            
            Text(achievement.description)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(cardBackgroundColor)
        .cornerRadius(8)
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
    
    private func colorFromString(_ colorName: String) -> Color {
        switch colorName.lowercased() {
        case "yellow": return .yellow
        case "orange": return .orange
        case "blue": return .blue
        case "green": return .green
        case "red": return .red
        case "purple": return .purple
        default: return .blue
        }
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

// MARK: - Study Streak Section (DEFINED SECOND)

struct StudyStreakSection: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Study Streak")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Current Streak")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("\(appState.userProgress.streakDays) days")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Best Streak")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("14 days")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
            }
            .padding()
            .background(cardBackgroundColor)
            .cornerRadius(8)
        }
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

// MARK: - Main Progress Dashboard View (DEFINED THIRD - USES SECTIONS ABOVE)

struct ProgressDashboardView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTimeRange: TimeRange = .week
    @State private var showingDetailSheet = false
    @State private var selectedChapter: ChapterInfo?
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                // Header Section
                HeaderSection()
                
                // Progress Overview Cards
                ProgressOverviewSection()
                
                // Time Range Selector
                TimeRangeSelector(selectedRange: $selectedTimeRange)
                
                // Progress Chart
                ProgressChartSection(timeRange: selectedTimeRange)
                
                // Chapter Progress
                ChapterProgressSection(selectedChapter: $selectedChapter)
                
                // Achievements Section
                AchievementsSection()
                
                // Study Streak Section
                StudyStreakSection()
            }
            .padding()
        }
        .navigationTitle("Progress")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Export") {
                    exportProgress()
                }
            }
        }
        .sheet(item: $selectedChapter) { chapter in
            ChapterDetailSheet(chapter: chapter)
                .environmentObject(appState)
        }
    }
    
    private func exportProgress() {
        // TODO: Implement progress export functionality
        print("Exporting progress data...")
    }
}

// MARK: - Header Section

struct HeaderSection: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Learning Journey")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Track your progress through the CoreAudio tutorial")
                .font(.body)
                .foregroundColor(.secondary)
            
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.blue)
                Text("Last activity: \(lastActivityText)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Image(systemName: "clock")
                    .foregroundColor(.green)
                Text(totalStudyTime)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(cardBackgroundColor)
        .cornerRadius(12)
    }
    
    private var lastActivityText: String {
        if let lastDate = appState.userProgress.lastStudyDate {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .abbreviated
            return formatter.localizedString(for: lastDate, relativeTo: Date())
        } else {
            return "Never"
        }
    }
    
    private var totalStudyTime: String {
        let totalSeconds = Int(appState.userProgress.totalStudyTime)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m studied"
        } else {
            return "\(minutes)m studied"
        }
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

// MARK: - Progress Overview Section

struct ProgressOverviewSection: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overview")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ProgressCard(
                    title: "Chapters",
                    value: "\(completedChapters)",
                    total: "\(appState.chapters.count)",
                    progress: Double(completedChapters) / Double(max(appState.chapters.count, 1)),
                    color: .blue,
                    icon: "book.fill"
                )
                
                ProgressCard(
                    title: "Sessions",
                    value: "\(completedSessions)",
                    total: "\(totalSessions)",
                    progress: Double(completedSessions) / Double(max(totalSessions, 1)),
                    color: .green,
                    icon: "play.circle.fill"
                )
                
                ProgressCard(
                    title: "Items",
                    value: "\(createdItems)",
                    total: "∞",
                    progress: min(Double(createdItems) / 10.0, 1.0),
                    color: .orange,
                    icon: "note.text"
                )
            }
        }
    }
    
    private var completedChapters: Int {
        return appState.userProgress.completedChapters.count
    }
    
    private var completedSessions: Int {
        return appState.userProgress.completedSessions.count
    }
    
    private var totalSessions: Int {
        return appState.chapters.reduce(0) { $0 + $1.sessionCount }
    }
    
    private var createdItems: Int {
        return appState.favoriteItems.count + appState.recentItems.count
    }
}

struct ProgressCard: View {
    let title: String
    let value: String
    let total: String
    let progress: Double
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                Spacer()
                
                Text("\(value)/\(total)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: color))
                
                Text("\(Int(progress * 100))% complete")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(cardBackgroundColor)
        .cornerRadius(8)
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

// MARK: - Time Range Selector

enum TimeRange: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case quarter = "Quarter"
    case year = "Year"
}

struct TimeRangeSelector: View {
    @Binding var selectedRange: TimeRange
    
    var body: some View {
        Picker("Time Range", selection: $selectedRange) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }
}

// MARK: - Progress Chart Section

struct ProgressChartSection: View {
    let timeRange: TimeRange
    @State private var chartData: [StudySession] = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Study Activity")
                .font(.headline)
            
            if #available(iOS 16.0, macOS 13.0, *) {
                Chart(chartData) { session in
                    BarMark(
                        x: .value("Date", session.date, unit: .day),
                        y: .value("Minutes", session.minutes)
                    )
                    .foregroundStyle(.blue.gradient)
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
            } else {
                // Fallback for older versions
                VStack {
                    Text("Study Activity Chart")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Charts available in iOS 16+ / macOS 13+")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(chartData.prefix(7)) { session in
                            HStack {
                                Text(session.date.formatted(.dateTime.weekday(.abbreviated)))
                                    .font(.caption)
                                    .frame(width: 40, alignment: .leading)
                                
                                Rectangle()
                                    .fill(.blue)
                                    .frame(width: CGFloat(session.minutes) * 2, height: 8)
                                
                                Text("\(session.minutes)m")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                            }
                        }
                    }
                    .padding()
                    .background(cardBackgroundColor)
                    .cornerRadius(8)
                }
                .frame(height: 200)
            }
        }
        .onAppear {
            generateChartData()
        }
        .onChange(of: timeRange) { _, _ in
            generateChartData()
        }
    }
    
    private func generateChartData() {
        let calendar = Calendar.current
        let now = Date()
        var data: [StudySession] = []
        
        let dayCount: Int = switch timeRange {
        case .week: 7
        case .month: 30
        case .quarter: 90
        case .year: 365
        }
        
        for i in 0..<min(dayCount, 30) {
            if let date = calendar.date(byAdding: .day, value: -i, to: now) {
                let studyTime = generateStudyTime(for: date)
                data.append(StudySession(date: date, minutes: studyTime))
            }
        }
        
        chartData = data.reversed()
    }
    
    private func generateStudyTime(for date: Date) -> Int {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        
        let baseMinutes: Int = if weekday == 1 || weekday == 7 {
            Int.random(in: 0...60)
        } else {
            Int.random(in: 20...90)
        }
        
        return max(0, baseMinutes + Int.random(in: -20...20))
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

struct StudySession: Identifiable {
    let id = UUID()
    let date: Date
    let minutes: Int
}

// MARK: - Chapter Progress Section

struct ChapterProgressSection: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedChapter: ChapterInfo?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Chapter Progress")
                .font(.headline)
            
            ForEach(appState.chapters) { chapter in
                ChapterProgressRow(chapter: chapter) {
                    selectedChapter = chapter
                }
            }
        }
    }
}

struct ChapterProgressRow: View {
    let chapter: ChapterInfo
    let onTap: () -> Void
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Chapter \(chapter.number): \(chapter.title)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text("\(completedSessions) of \(chapter.sessionCount) sessions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ProgressView(value: progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: chapter.difficulty.color))
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(Int(progress * 100))%")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(chapter.difficulty.color)
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(cardBackgroundColor)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
    
    private var completedSessions: Int {
        let sessionKey = "\(chapter.number)."
        return appState.userProgress.completedSessions.filter {
            $0.hasPrefix(sessionKey)
        }.count
    }
    
    private var progress: Double {
        return Double(completedSessions) / Double(chapter.sessionCount)
    }
    
    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        return Color(UIColor.secondarySystemGroupedBackground)
        #else
        return Color(NSColor.controlBackgroundColor)
        #endif
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ProgressDashboardView()
            .environmentObject(AppState())
    }
}
