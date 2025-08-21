////
//  CoreAudioTutorialApp.swift
//  CoreAudioTutorialApp
//
//  Main application entry point
//
import SwiftUI

@main
struct CoreAudioTutorialApp: App {
    
    init() {
        // Configure appearance during app initialization (on main thread)
        configureAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        #if os(macOS)
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        #endif
    }
    
    // MARK: - App Configuration
    
    /// Configure app-wide appearance settings
    private func configureAppearance() {
        // Only configure iOS appearance, avoid macOS NSApplication.appearance issues
        #if canImport(UIKit)
        if #available(iOS 15.0, *) {
            DispatchQueue.main.async {
                let appearance = UITabBarAppearance()
                appearance.configureWithOpaqueBackground()
                UITabBar.appearance().standardAppearance = appearance
                UITabBar.appearance().scrollEdgeAppearance = appearance
            }
        }
        #endif // canImport(UIKit)
        
        // For macOS, let SwiftUI handle appearance automatically
        // This avoids NSApplication.appearance threading issues
    }
}
