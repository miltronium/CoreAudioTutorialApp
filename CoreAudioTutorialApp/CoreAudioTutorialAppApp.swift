//
//  CoreAudioTutorialAppApp.swift
//  CoreAudioTutorialApp
//
//  Created by milTron Southern on 8/19/25.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

@main
struct CoreAudioTutorialAppApp: App {
    var body: some Scene {
        DocumentGroup(editing: .itemDocument, migrationPlan: CoreAudioTutorialAppMigrationPlan.self) {
            ContentView()
        }
    }
}

extension UTType {
    static var itemDocument: UTType {
        UTType(importedAs: "com.example.item-document")
    }
}

struct CoreAudioTutorialAppMigrationPlan: SchemaMigrationPlan {
    static var schemas: [VersionedSchema.Type] = [
        CoreAudioTutorialAppVersionedSchema.self,
    ]

    static var stages: [MigrationStage] = [
        // Stages of migration between VersionedSchema, if required.
    ]
}

struct CoreAudioTutorialAppVersionedSchema: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] = [
        Item.self,
    ]
}
