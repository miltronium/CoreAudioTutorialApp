//
//  ThreadSafeHelpers.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/21/25.
//

import Foundation
//
//  ThreadSafeHelpers.swift
//  CoreAudioTutorialApp
//
//  Thread safety utilities to prevent Main Thread Checker warnings
//

import Foundation
import SwiftUI

#if canImport(AppKit)
import AppKit
#endif

/// Utility class to handle thread-safe operations
final class ThreadSafeHelpers {
    
    /// Ensures a block executes on the main thread
    static func ensureMainThread(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async {
                block()
            }
        }
    }
    
    /// Safely configure app appearance without threading issues
    static func configureAppearanceSafely() {
        ensureMainThread {
            #if canImport(UIKit)
            // iOS appearance configuration
            if #available(iOS 15.0, *) {
                let appearance = UITabBarAppearance()
                appearance.configureWithOpaqueBackground()
                UITabBar.appearance().standardAppearance = appearance
                UITabBar.appearance().scrollEdgeAppearance = appearance
            }
            #endif
            
            #if canImport(AppKit)
            // For macOS, avoid NSApplication.appearance calls that cause threading issues
            // Let SwiftUI handle appearance automatically
            #endif
        }
    }
}

/// A view modifier that helps prevent appearance-related threading issues
struct ThreadSafeAppearance: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear {
                // Delay appearance configuration to avoid threading issues
                DispatchQueue.main.async {
                    ThreadSafeHelpers.configureAppearanceSafely()
                }
            }
    }
}

extension View {
    /// Apply thread-safe appearance configuration
    func threadSafeAppearance() -> some View {
        modifier(ThreadSafeAppearance())
    }
}
