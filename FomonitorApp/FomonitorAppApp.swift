//
//  FomonitorAppApp.swift
//  FomonitorApp
//

import SwiftUI
import CoreData
import UserNotifications

@main
struct FomonitorAppApp: App {
    let persistenceController = PersistenceController.shared
    
    init() {
        // Set up notification delegate to handle foreground notifications
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
