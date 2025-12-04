//
//  DashboardView.swift
//  FomonitorApp
//

import SwiftUI
import CoreData

struct DashboardView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = DashboardViewModel()
    @StateObject private var notificationsViewModel = NotificationsViewModel.shared
    @State private var showingNotificationSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // FOMO Index Card - More prominent and reflective
                    VStack(spacing: 20) {
                        FOMOIndicator(fomoIndex: viewModel.fomoIndex, size: 140)
                            .padding(.top, 8)
                        
                        VStack(spacing: 8) {
                        Text("Your FOMO Index")
                                .font(.title3)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            Text(fomoInsightText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                    )
                    
                    // Stats Grid - More spacious and clear
                    VStack(spacing: 12) {
                        Text("Activity Overview")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(
                            title: "Checks Today",
                            value: "\(viewModel.checksToday)",
                            icon: "arrow.clockwise.circle.fill",
                                color: Color.blue.opacity(0.7)
                        )
                        
                        StatCard(
                                title: "Market Volatility",
                            value: viewModel.volatilityLevel,
                            icon: "waveform.path.ecg",
                                color: Color.gray.opacity(0.7)
                        )
                        
                        if let lastCheck = viewModel.lastCheckDate {
                            StatCard(
                                title: "Last Check",
                                value: timeAgoString(from: lastCheck),
                                icon: "clock.fill",
                                    color: Color.gray.opacity(0.7)
                            )
                        }
                        
                        StatCard(
                            title: "Avg Volatility",
                            value: String(format: "%.1f%%", viewModel.averageVolatility),
                            icon: "chart.bar.fill",
                                color: Color.blue.opacity(0.7)
                        )
                        }
                    }
                    
                    // Cooldown Mode Card - More supportive and calm
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: 50, height: 50)
                                
                            Image(systemName: viewModel.isCooldownModeActive ? "moon.fill" : "moon")
                                    .font(.title3)
                                    .foregroundColor(Color.blue.opacity(0.8))
                            }
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Cooldown Mode")
                                    .font(.headline)
                                    .fontWeight(.medium)
                                
                                if viewModel.isCooldownModeActive, let remaining = viewModel.cooldownTimeRemaining {
                                    Text("Active • \(formatTime(remaining)) remaining")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                } else {
                                    Text("Take a mindful break from price checking")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                if viewModel.isCooldownModeActive {
                                    viewModel.disableCooldownMode()
                                } else {
                                    viewModel.enableCooldownMode()
                                    Task {
                                        await notificationsViewModel.scheduleCooldownReminder()
                                    }
                                }
                            }) {
                                Text(viewModel.isCooldownModeActive ? "End" : "Start")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(viewModel.isCooldownModeActive ? Color.blue : .white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(
                                        viewModel.isCooldownModeActive 
                                            ? Color.blue.opacity(0.1) 
                                            : Color.blue.opacity(0.8)
                                    )
                                    .cornerRadius(10)
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                    )
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingNotificationSettings = true
                    }) {
                        Image(systemName: "bell.fill")
                    }
                }
            }
            .sheet(isPresented: $showingNotificationSettings) {
                NotificationSettingsView()
            }
            .onAppear {
                viewModel.startAutoUpdate(context: viewContext)
                checkNotifications()
            }
            .onDisappear {
                viewModel.stopAutoUpdate()
            }
            .refreshable {
                viewModel.updateStats(context: viewContext)
            }
        }
    }
    
    private var volatilityColor: Color {
        // Neutral colors - avoid red/green triggers per product code
        switch viewModel.averageVolatility {
        case 0..<5:
            return Color.blue.opacity(0.6)
        case 5..<15:
            return Color.gray.opacity(0.7)
        default:
            return Color.blue.opacity(0.8)
        }
    }
    
    private var fomoInsightText: String {
        let level = viewModel.fomoLevel.level
        switch level {
        case "Low":
            return "You're maintaining a balanced approach to market monitoring."
        case "Moderate":
            return "Consider taking mindful breaks between checks."
        case "High":
            return "This might be a good time to step back and reflect."
        default:
            return "Track your activity to understand your patterns."
        }
    }
    
    private func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            return "\(Int(interval / 60))m ago"
        } else {
            return "\(Int(interval / 3600))h ago"
        }
    }
    
    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private func checkNotifications() {
        if !notificationsViewModel.hasPermission {
            notificationsViewModel.requestPermission()
        }
        
        // Check for frequent checking
        if viewModel.checksToday >= Int(notificationsViewModel.frequentCheckThreshold) {
            Task {
                await notificationsViewModel.scheduleFrequentCheckNotification(checkCount: viewModel.checksToday)
            }
        }
        
        // Check for high volatility
        if viewModel.averageVolatility > notificationsViewModel.volatilityThreshold {
            Task {
                await notificationsViewModel.scheduleHighVolatilityNotification()
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
            Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                .foregroundColor(color)
            }
            
            Text(value)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        )
    }
}

#Preview {
    DashboardView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

