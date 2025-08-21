//
//  View+Extensions.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/20/25.
//

import Foundation
//
//  View+Extensions.swift
//  CoreAudioTutorialApp
//
//  Shared view extensions to avoid duplication
//

import SwiftUI

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
