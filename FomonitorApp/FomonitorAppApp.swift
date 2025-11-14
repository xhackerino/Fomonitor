//
//  FomonitorAppApp.swift
//  FomonitorApp
//
//  Created by Ilia Rakin on 14.11.2025.
//

import SwiftUI
import CoreData

@main
struct FomonitorAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
