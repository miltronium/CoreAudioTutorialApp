// =============================================================================
// SOLUTION: Redesigned ContentView to Avoid SwiftUI Material Threading Issues
// =============================================================================

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()
    @State private var selectedTab: TabSelection = .chapters
    
    enum TabSelection: Int, CaseIterable {
        case chapters = 0
        case progress = 1
        case resources = 2
        case settings = 3
        
        var title: String {
            switch self {
            case .chapters: return "Chapters"
            case .progress: return "Progress"
            case .resources: return "Resources"
            case .settings: return "Settings"
            }
        }
        
        var systemImage: String {
            switch self {
            case .chapters: return "book.fill"
            case .progress: return "chart.line.uptrend.xyaxis"
            case .resources: return "folder.fill"
            case .settings: return "gear"
            }
        }
    }
    
    var body: some View {
        // SOLUTION 1: Use NavigationSplitView instead of TabView
        // This avoids the material effects that cause threading issues
        NavigationSplitView {
            SidebarView(selectedTab: $selectedTab)
                .environmentObject(appState)
                .frame(minWidth: 200)
        } detail: {
            DetailView(selectedTab: selectedTab)
                .environmentObject(appState)
        }
        .navigationTitle("CoreAudio Tutorial")
    }
}

// MARK: - Sidebar View (Replaces TabView)

struct SidebarView: View {
    @Binding var selectedTab: ContentView.TabSelection
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        List(ContentView.TabSelection.allCases, id: \.self, selection: $selectedTab) { tab in
            NavigationLink(value: tab) {
                Label(tab.title, systemImage: tab.systemImage)
            }
        }
        .navigationTitle("Sections")
        .listStyle(.sidebar)
    }
}

// MARK: - Detail View (Main Content)

struct DetailView: View {
    let selectedTab: ContentView.TabSelection
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Group {
            switch selectedTab {
            case .chapters:
                ChapterListContentView()
            case .progress:
                ProgressDashboardView()
            case .resources:
                ResourcesView()
            case .settings:
                SettingsView()
            }
        }
        .environmentObject(appState)
        .navigationTitle(selectedTab.title)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// =============================================================================
// ALTERNATIVE SOLUTION: Simplified TabView with Manual Styling
// =============================================================================

struct ContentView_AlternativeTabView: View {
    @StateObject private var appState = AppState()
    @State private var selectedTab: TabSelection = .chapters
    
    enum TabSelection: Int, CaseIterable {
        case chapters = 0
        case progress = 1
        case resources = 2
        case settings = 3
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Main content area
            Group {
                switch selectedTab {
                case .chapters:
                    NavigationStack {
                        ChapterListContentView()
                            .environmentObject(appState)
                    }
                case .progress:
                    NavigationStack {
                        ProgressDashboardView()
                            .environmentObject(appState)
                    }
                case .resources:
                    NavigationStack {
                        ResourcesView()
                            .environmentObject(appState)
                    }
                case .settings:
                    NavigationStack {
                        SettingsView()
                            .environmentObject(appState)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom tab bar (avoids SwiftUI TabView material effects)
            CustomTabBar(selectedTab: $selectedTab)
        }
        .background(Color(NSColor.windowBackgroundColor))
    }
}

// MARK: - Custom Tab Bar (No Materials/Effects)

struct CustomTabBar: View {
    @Binding var selectedTab: ContentView_AlternativeTabView.TabSelection
    
    private let tabs: [(ContentView_AlternativeTabView.TabSelection, String, String)] = [
        (.chapters, "Chapters", "book.fill"),
        (.progress, "Progress", "chart.line.uptrend.xyaxis"),
        (.resources, "Resources", "folder.fill"),
        (.settings, "Settings", "gear")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.0.rawValue) { tab, title, icon in
                Button(action: {
                    selectedTab = tab
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .medium))
                        
                        Text(title)
                            .font(.caption)
                    }
                    .foregroundColor(selectedTab == tab ? .blue : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
                .background(
                    selectedTab == tab
                    ? Color.blue.opacity(0.1)
                    : Color.clear
                )
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(NSColor.separatorColor)),
            alignment: .top
        )
    }
}

// =============================================================================
// MINIMAL SOLUTION: Keep TabView but Remove All Styling
// =============================================================================

struct ContentView_Minimal: View {
    @StateObject private var appState = AppState()
    @State private var selectedTab: TabSelection = .chapters
    
    enum TabSelection {
        case chapters
        case progress
        case resources
        case settings
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Chapters Tab
            NavigationStack {
                ChapterListContentView()
                    .environmentObject(appState)
            }
            .tabItem {
                Image(systemName: "book.fill")
                Text("Chapters")
            }
            .tag(TabSelection.chapters)
            
            // Progress Tab
            NavigationStack {
                ProgressDashboardView()
                    .environmentObject(appState)
            }
            .tabItem {
                Image(systemName: "chart.line.uptrend.xyaxis")
                Text("Progress")
            }
            .tag(TabSelection.progress)
            
            // Resources Tab
            NavigationStack {
                ResourcesView()
                    .environmentObject(appState)
            }
            .tabItem {
                Image(systemName: "folder.fill")
                Text("Resources")
            }
            .tag(TabSelection.resources)
            
            // Settings Tab
            NavigationStack {
                SettingsView()
                    .environmentObject(appState)
            }
            .tabItem {
                Image(systemName: "gear")
                Text("Settings")
            }
            .tag(TabSelection.settings)
        }
        // Remove ALL styling modifiers that could trigger material effects:
        // - No .accentColor()
        // - No .background()
        // - No .foregroundStyle()
        // - No .tint()
        // - No appearance modifiers
    }
}

// =============================================================================
// Keep your existing ResourcesView and SettingsView exactly as they are
// (They don't cause the threading issue)
// =============================================================================

// ResourcesView - No changes needed
struct ResourcesView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        List {
            Section("Learning Resources") {
                ResourceRow(
                    title: "Learning Core Audio Book",
                    description: "Official textbook and reference material",
                    icon: "book.closed",
                    color: .blue
                )
                
                ResourceRow(
                    title: "Apple Documentation",
                    description: "Core Audio Programming Guide",
                    icon: "doc.text",
                    color: .green
                )
                
                ResourceRow(
                    title: "Sample Code",
                    description: "Complete working examples",
                    icon: "curlybraces",
                    color: .orange
                )
                
                ResourceRow(
                    title: "Video Tutorials",
                    description: "Step-by-step walkthroughs",
                    icon: "play.rectangle",
                    color: .purple
                )
            }
            
            Section("AI/ML Resources") {
                ResourceRow(
                    title: "CoreML Documentation",
                    description: "On-device machine learning",
                    icon: "brain.head.profile",
                    color: .pink
                )
                
                ResourceRow(
                    title: "CreateML Playground",
                    description: "Train custom audio models",
                    icon: "waveform.path.ecg",
                    color: .cyan
                )
                
                ResourceRow(
                    title: "TensorFlow Swift",
                    description: "Server-side ML development",
                    icon: "server.rack",
                    color: .yellow
                )
            }
            
            Section("Development Tools") {
                ResourceRow(
                    title: "Xcode",
                    description: "Integrated development environment",
                    icon: "hammer",
                    color: .blue
                )
                
                ResourceRow(
                    title: "Instruments",
                    description: "Performance analysis and debugging",
                    icon: "speedometer",
                    color: .red
                )
                
                ResourceRow(
                    title: "Git Repository",
                    description: "Version control and collaboration",
                    icon: "externaldrive.connected.to.line.below",
                    color: .gray
                )
            }
        }
        .navigationTitle("Resources")
    }
}

struct ResourceRow: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            // Handle resource selection
            print("Selected resource: \(title)")
        }
    }
}

// SettingsView - No changes needed
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingResetAlert = false
    
    var body: some View {
        List {
            Section("Learning Preferences") {
                HStack {
                    Text("Current Chapter")
                    Spacer()
                    Text("Chapter \(appState.currentChapter)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Current Session")
                    Spacer()
                    Text("Session \(appState.currentSession)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Difficulty Preference")
                    Spacer()
                    Text("Adaptive")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Progress") {
                HStack {
                    Text("Completed Chapters")
                    Spacer()
                    Text("\(appState.userProgress.completedChapters.count)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Completed Sessions")
                    Spacer()
                    Text("\(appState.userProgress.completedSessions.count)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Study Streak")
                    Spacer()
                    Text("\(appState.userProgress.streakDays) days")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Language Focus") {
                SettingsToggleRow(title: "C Programming", isEnabled: true)
                SettingsToggleRow(title: "C++ Development", isEnabled: true)
                SettingsToggleRow(title: "Objective-C Integration", isEnabled: false)
                SettingsToggleRow(title: "Swift Modern APIs", isEnabled: true)
                SettingsToggleRow(title: "SwiftUI Interfaces", isEnabled: true)
            }
            
            Section("AI/ML Features") {
                SettingsToggleRow(title: "CoreML Integration", isEnabled: true)
                SettingsToggleRow(title: "Audio Analysis", isEnabled: true)
                SettingsToggleRow(title: "Predictive Features", isEnabled: false)
            }
            
            Section("Data Management") {
                Button("Export Progress") {
                    exportUserData()
                }
                .foregroundColor(.blue)
                
                Button("Reset Progress") {
                    showingResetAlert = true
                }
                .foregroundColor(.red)
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Build")
                    Spacer()
                    Text("2024.08.20")
                        .foregroundColor(.secondary)
                }
                
                Button("View Tutorial Information") {
                    // Show tutorial info
                }
                .foregroundColor(.blue)
            }
        }
        .navigationTitle("Settings")
        .alert("Reset Progress", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetUserProgress()
            }
        } message: {
            Text("This will permanently delete all your progress. This action cannot be undone.")
        }
    }
    
    private func exportUserData() {
        // TODO: Implement data export
        print("Exporting user data...")
    }
    
    private func resetUserProgress() {
        appState.userProgress = UserProgress()
        appState.recentItems.removeAll()
        // Keep favorites but could optionally clear those too
        print("User progress reset")
    }
}

struct SettingsToggleRow: View {
    let title: String
    @State var isEnabled: Bool
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Toggle("", isOn: $isEnabled)
                .labelsHidden()
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}












////
////  ContentView.swift
////  CoreAudioTutorialApp
////
////  Main application interface with navigation
//////
////  ContentView.swift
////  CoreAudioTutorialApp
////
////  Main application interface with navigation
////
//// =============================================================================
//// ContentView.swift (UPDATED FOR YOUR ACTUAL APP STRUCTURE)
//// =============================================================================
//import SwiftUI
//
//struct ContentView: View {
//    @StateObject private var appState = AppState()
//    @State private var selectedTab: TabSelection = .chapters
//    
//    enum TabSelection {
//        case chapters
//        case progress
//        case resources
//        case settings
//    }
//    
//    var body: some View {
//        TabView(selection: $selectedTab) {
//            // Chapters Tab
//            NavigationStack {
//                ChapterListContentView()
//                    .environmentObject(appState)
//            }
//            .tabItem {
//                Label("Chapters", systemImage: "book.fill")
//            }
//            .tag(TabSelection.chapters)
//            
//            // Progress Tab
//            NavigationStack {
//                ProgressDashboardView()
//                    .environmentObject(appState)
//            }
//            .tabItem {
//                Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
//            }
//            .tag(TabSelection.progress)
//            
//            // Resources Tab
//            NavigationStack {
//                ResourcesView()
//                    .environmentObject(appState)
//            }
//            .tabItem {
//                Label("Resources", systemImage: "folder.fill")
//            }
//            .tag(TabSelection.resources)
//            
//            // Settings Tab
//            NavigationStack {
//                SettingsView()
//                    .environmentObject(appState)
//            }
//            .tabItem {
//                Label("Settings", systemImage: "gear")
//            }
//            .tag(TabSelection.settings)
//        }
////        .accentColor(.blue)
//        .onAppear {
//            Task { @MainActor in _ = NSApplication.shared.effectiveAppearance}
//        }
//    }
//}
//
//// MARK: - Resources View
//
//struct ResourcesView: View {
//    @EnvironmentObject var appState: AppState
//    
//    var body: some View {
//        List {
//            Section("Learning Resources") {
//                ResourceRow(
//                    title: "Learning Core Audio Book",
//                    description: "Official textbook and reference material",
//                    icon: "book.closed",
//                    color: .blue
//                )
//                
//                ResourceRow(
//                    title: "Apple Documentation",
//                    description: "Core Audio Programming Guide",
//                    icon: "doc.text",
//                    color: .green
//                )
//                
//                ResourceRow(
//                    title: "Sample Code",
//                    description: "Complete working examples",
//                    icon: "curlybraces",
//                    color: .orange
//                )
//                
//                ResourceRow(
//                    title: "Video Tutorials",
//                    description: "Step-by-step walkthroughs",
//                    icon: "play.rectangle",
//                    color: .purple
//                )
//            }
//            
//            Section("AI/ML Resources") {
//                ResourceRow(
//                    title: "CoreML Documentation",
//                    description: "On-device machine learning",
//                    icon: "brain.head.profile",
//                    color: .pink
//                )
//                
//                ResourceRow(
//                    title: "CreateML Playground",
//                    description: "Train custom audio models",
//                    icon: "waveform.path.ecg",
//                    color: .cyan
//                )
//                
//                ResourceRow(
//                    title: "TensorFlow Swift",
//                    description: "Server-side ML development",
//                    icon: "server.rack",
//                    color: .yellow
//                )
//            }
//            
//            Section("Development Tools") {
//                ResourceRow(
//                    title: "Xcode",
//                    description: "Integrated development environment",
//                    icon: "hammer",
//                    color: .blue
//                )
//                
//                ResourceRow(
//                    title: "Instruments",
//                    description: "Performance analysis and debugging",
//                    icon: "speedometer",
//                    color: .red
//                )
//                
//                ResourceRow(
//                    title: "Git Repository",
//                    description: "Version control and collaboration",
//                    icon: "externaldrive.connected.to.line.below",
//                    color: .gray
//                )
//            }
//        }
//        .navigationTitle("Resources")
//    }
//}
//
//struct ResourceRow: View {
//    let title: String
//    let description: String
//    let icon: String
//    let color: Color
//    
//    var body: some View {
//        HStack {
//            Image(systemName: icon)
//                .foregroundColor(color)
//                .frame(width: 24, height: 24)
//            
//            VStack(alignment: .leading, spacing: 2) {
//                Text(title)
//                    .font(.subheadline)
//                    .fontWeight(.medium)
//                
//                Text(description)
//                    .font(.caption)
//                    .foregroundColor(.secondary)
//            }
//            
//            Spacer()
//            
//            Image(systemName: "chevron.right")
//                .font(.caption)
//                .foregroundColor(.secondary)
//        }
//        .contentShape(Rectangle())
//        .onTapGesture {
//            // Handle resource selection
//            print("Selected resource: \(title)")
//        }
//    }
//}
//
//// MARK: - Settings View
//
//struct SettingsView: View {
//    @EnvironmentObject var appState: AppState
//    @State private var showingResetAlert = false
//    
//    var body: some View {
//        List {
//            Section("Learning Preferences") {
//                HStack {
//                    Text("Current Chapter")
//                    Spacer()
//                    Text("Chapter \(appState.currentChapter)")
//                        .foregroundColor(.secondary)
//                }
//                
//                HStack {
//                    Text("Current Session")
//                    Spacer()
//                    Text("Session \(appState.currentSession)")
//                        .foregroundColor(.secondary)
//                }
//                
//                HStack {
//                    Text("Difficulty Preference")
//                    Spacer()
//                    Text("Adaptive")
//                        .foregroundColor(.secondary)
//                }
//            }
//            
//            Section("Progress") {
//                HStack {
//                    Text("Completed Chapters")
//                    Spacer()
//                    Text("\(appState.userProgress.completedChapters.count)")
//                        .foregroundColor(.secondary)
//                }
//                
//                HStack {
//                    Text("Completed Sessions")
//                    Spacer()
//                    Text("\(appState.userProgress.completedSessions.count)")
//                        .foregroundColor(.secondary)
//                }
//                
//                HStack {
//                    Text("Study Streak")
//                    Spacer()
//                    Text("\(appState.userProgress.streakDays) days")
//                        .foregroundColor(.secondary)
//                }
//            }
//            
//            Section("Language Focus") {
//                SettingsToggleRow(title: "C Programming", isEnabled: true)
//                SettingsToggleRow(title: "C++ Development", isEnabled: true)
//                SettingsToggleRow(title: "Objective-C Integration", isEnabled: false)
//                SettingsToggleRow(title: "Swift Modern APIs", isEnabled: true)
//                SettingsToggleRow(title: "SwiftUI Interfaces", isEnabled: true)
//            }
//            
//            Section("AI/ML Features") {
//                SettingsToggleRow(title: "CoreML Integration", isEnabled: true)
//                SettingsToggleRow(title: "Audio Analysis", isEnabled: true)
//                SettingsToggleRow(title: "Predictive Features", isEnabled: false)
//            }
//            
//            Section("Data Management") {
//                Button("Export Progress") {
//                    exportUserData()
//                }
//                .foregroundColor(.blue)
//                
//                Button("Reset Progress") {
//                    showingResetAlert = true
//                }
//                .foregroundColor(.red)
//            }
//            
//            Section("About") {
//                HStack {
//                    Text("Version")
//                    Spacer()
//                    Text("1.0.0")
//                        .foregroundColor(.secondary)
//                }
//                
//                HStack {
//                    Text("Build")
//                    Spacer()
//                    Text("2024.08.20")
//                        .foregroundColor(.secondary)
//                }
//                
//                Button("View Tutorial Information") {
//                    // Show tutorial info
//                }
//                .foregroundColor(.blue)
//            }
//        }
//        .navigationTitle("Settings")
//        .alert("Reset Progress", isPresented: $showingResetAlert) {
//            Button("Cancel", role: .cancel) { }
//            Button("Reset", role: .destructive) {
//                resetUserProgress()
//            }
//        } message: {
//            Text("This will permanently delete all your progress. This action cannot be undone.")
//        }
//    }
//    
//    private func exportUserData() {
//        // TODO: Implement data export
//        print("Exporting user data...")
//    }
//    
//    private func resetUserProgress() {
//        appState.userProgress = UserProgress()
//        appState.recentItems.removeAll()
//        // Keep favorites but could optionally clear those too
//        print("User progress reset")
//    }
//}
//
//struct SettingsToggleRow: View {
//    let title: String
//    @State var isEnabled: Bool
//    
//    var body: some View {
//        HStack {
//            Text(title)
//            Spacer()
//            Toggle("", isOn: $isEnabled)
//                .labelsHidden()
//        }
//    }
//}
//
//// MARK: - Preview
//
//#Preview {
//    ContentView()
//}
