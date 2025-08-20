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
            ProgressMetrics.self,
            TutorialFile.self
        ], isAutosaveEnabled: true, isUndoEnabled: true)
    }
}
