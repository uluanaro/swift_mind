//
//  SwiftMindApp.swift
//  SwiftMind
//
//  Created by uluana_roshina on 29.06.2026.
//

import SwiftUI
import CoreData

@main
struct SwiftMindApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ThemeListView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
