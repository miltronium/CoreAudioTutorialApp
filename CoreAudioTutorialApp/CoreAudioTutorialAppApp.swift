//
//  CoreAudioTutorialAppApp.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
//
import SwiftUI
import SwiftData

@main
struct CoreAudioTutorialAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            TutorialDocument.self,
            TutorialChapter.self,
            LearningSession.self,
            DocumentNote.self,
            CodeSnippet.self,
            ProgressMetrics.self
        ], isAutosaveEnabled: true, isUndoEnabled: true)
    }
}
