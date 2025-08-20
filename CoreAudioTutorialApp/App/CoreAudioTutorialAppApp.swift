//
// CoreAudioTutorialAppApp.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
import SwiftUI
import SwiftData
import Combine

@main
struct CoreAudioTutorialApp: App {
    // MARK: - SwiftData Model Container
    let modelContainer: ModelContainer
    
    // MARK: - Real-time Data Sync Manager
    @StateObject private var dataSyncManager = DataSyncManager()
    
    // MARK: - App State
    @StateObject private var appState = AppState()
    
    init() {
        do {
            // Create schema with all models
            let schema = Schema([
                TutorialChapter.self,
                LearningSession.self,
                DocumentNote.self,
                CodeSnippet.self,
                ProgressMetrics.self,
                TutorialFile.self,
                Repository.self,
                RepositoryFile.self,
                MediaResource.self
            ])
            
            // Simple configuration without CloudKit initially
            let configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                allowsSave: true
            )
            
            modelContainer = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
            
            print("✅ ModelContainer initialized successfully")
            
        } catch {
            print("❌ ModelContainer initialization failed")
            print("Error details: \(error)")
            
            // Create a minimal in-memory container as fallback
            do {
                let minimalSchema = Schema([
                    TutorialChapter.self,
                    LearningSession.self,
                    DocumentNote.self,
                    CodeSnippet.self
                ])
                
                let fallbackConfig = ModelConfiguration(
                    schema: minimalSchema,
                    isStoredInMemoryOnly: true
                )
                
                modelContainer = try ModelContainer(
                    for: minimalSchema,
                    configurations: [fallbackConfig]
                )
                
                print("⚠️ Using minimal in-memory container")
                
            } catch {
                fatalError("Failed to create any ModelContainer: \(error)")
            }
        }
    }
    
    var body: some Scene {
        // MARK: - Main Window
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(dataSyncManager)
                .modelContainer(modelContainer)
                .task {
                    // Configure data sync manager with model context
                    await MainActor.run {
                        dataSyncManager.configure(with: modelContainer.mainContext)
                        print("🚀 App launched with real-time sync")
                    }
                }
        }
        .commands {
            // Tutorial menu
            CommandMenu("Tutorial") {
                Button("Show Progress") {
                    Task { @MainActor in
                        appState.showProgress.toggle()
                    }
                }
                .keyboardShortcut("P", modifiers: [.command, .shift])
                
                Button("Refresh Data") {
                    Task { @MainActor in
                        await dataSyncManager.refreshAllData()
                    }
                }
                .keyboardShortcut("R", modifiers: [.command])
                
                Divider()
                
                Button("Add Chapter") {
                    Task { @MainActor in
                        appState.showNewChapterSheet = true
                    }
                }
                .keyboardShortcut("N", modifiers: [.command])
            }
        }
        
        // MARK: - Settings Window (macOS)
        #if os(macOS)
        Settings {
            SettingsView()
                .environmentObject(appState)
                .environmentObject(dataSyncManager)
                .modelContainer(modelContainer)
        }
        #endif
    }
}

// MARK: - Enhanced App State with Real-time Updates
@MainActor
class AppState: ObservableObject {
    // Selection State
    @Published var selectedChapter: TutorialChapter? {
        didSet {
            if selectedChapter != oldValue {
                objectWillChange.send()
            }
        }
    }
    
    @Published var selectedSession: LearningSession? {
        didSet {
            if selectedSession != oldValue {
                objectWillChange.send()
            }
        }
    }
    
    @Published var selectedNote: DocumentNote? {
        didSet {
            if selectedNote != oldValue {
                objectWillChange.send()
            }
        }
    }
    
    // UI State
    @Published var showProgress = false
    @Published var showNewChapterSheet = false
    @Published var showNewSessionSheet = false
    @Published var searchText = "" {
        didSet {
            if searchText != oldValue {
                objectWillChange.send()
            }
        }
    }
    
    // Learning metrics
    @Published var dailyGoalMinutes: Int = 120
    @Published var todayLearningMinutes: Int = 0
    @Published var currentStreak: Int = 0
    
    // Real-time update trigger
    @Published var lastRefresh = Date()
    
    func resetSelection() {
        selectedChapter = nil
        selectedSession = nil
        selectedNote = nil
    }
    
    func triggerRefresh() {
        lastRefresh = Date()
        objectWillChange.send()
    }
}

// MARK: - Simple Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dataSyncManager: DataSyncManager
    
    var body: some View {
        TabView {
            GeneralSettingsTab()
                .tabItem {
                    Label("General", systemImage: "gear")
                }
            
            LearningSettingsTab()
                .tabItem {
                    Label("Learning", systemImage: "book")
                }
            
            SyncSettingsTab()
                .tabItem {
                    Label("Sync", systemImage: "arrow.triangle.2.circlepath")
                }
        }
        .frame(width: 450, height: 350)
        .padding()
    }
}

struct GeneralSettingsTab: View {
    @AppStorage("autoSave") private var autoSave = true
    @AppStorage("enableRealTimeSync") private var enableRealTimeSync = true
    
    var body: some View {
        Form {
            Section("Preferences") {
                Toggle("Auto-save changes", isOn: $autoSave)
                Toggle("Enable real-time sync", isOn: $enableRealTimeSync)
            }
        }
        .formStyle(.grouped)
    }
}

struct LearningSettingsTab: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Form {
            Section("Daily Goals") {
                Stepper(
                    "Target: \(appState.dailyGoalMinutes) minutes",
                    value: $appState.dailyGoalMinutes,
                    in: 30...480,
                    step: 30
                )
                
                HStack {
                    Text("Progress Today:")
                    Spacer()
                    Text("\(appState.todayLearningMinutes) min")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Streak") {
                HStack {
                    Text("Current Streak:")
                    Spacer()
                    Text("\(appState.currentStreak) days")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}

struct SyncSettingsTab: View {
    @EnvironmentObject var dataSyncManager: DataSyncManager
    @AppStorage("syncInterval") private var syncInterval = 2.0
    
    var body: some View {
        Form {
            Section("Sync Status") {
                HStack {
                    Text("Last Update:")
                    Spacer()
                    Text(dataSyncManager.lastUpdate.formatted(date: .omitted, time: .standard))
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Pending Changes:")
                    Spacer()
                    Image(systemName: dataSyncManager.pendingChanges ? "circle.fill" : "circle")
                        .foregroundColor(dataSyncManager.pendingChanges ? .orange : .green)
                }
                
                Button("Force Refresh") {
                    Task {
                        await dataSyncManager.refreshAllData()
                    }
                }
            }
            
            Section("Statistics") {
                HStack {
                    Text("Chapters:")
                    Spacer()
                    Text("\(dataSyncManager.chapters.count)")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Sessions:")
                    Spacer()
                    Text("\(dataSyncManager.sessions.count)")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Notes:")
                    Spacer()
                    Text("\(dataSyncManager.notes.count)")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Code Snippets:")
                    Spacer()
                    Text("\(dataSyncManager.codeSnippets.count)")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}
