//
//  ContentView.swift
//  FomonitorApp
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var notificationsViewModel = NotificationsViewModel.shared

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
            }
            
            PortfolioView()
                .tabItem {
                    Label("Portfolio", systemImage: "briefcase.fill")
        }
            
            MarketView()
                .tabItem {
                    Label("Markets", systemImage: "chart.line.uptrend.xyaxis")
                }
            
            EmotionsView()
                .tabItem {
                    Label("Emotions", systemImage: "face.smiling")
                }
        }
        .onAppear {
            if !notificationsViewModel.hasPermission {
                notificationsViewModel.requestPermission()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
