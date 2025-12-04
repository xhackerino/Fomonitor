//
//  NotificationSettingsView.swift
//  FomonitorApp
//

import SwiftUI

struct NotificationSettingsView: View {
    @StateObject private var viewModel = NotificationsViewModel.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                // High Volatility Notifications
                Section {
                    Toggle("Enable High Volatility Alerts", isOn: $viewModel.highVolatilityEnabled)
                    
                    if viewModel.highVolatilityEnabled {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Volatility Threshold: \(Int(viewModel.volatilityThreshold))%")
                                .font(.subheadline)
                            
                            Slider(value: $viewModel.volatilityThreshold, in: 5...50, step: 1)
                            
                            TextField("Notification Title", text: $viewModel.highVolatilityTitle)
                            TextField("Notification Message", text: $viewModel.highVolatilityMessage, axis: .vertical)
                                .lineLimit(2...4)
                        }
                    }
                } header: {
                    Text("High Volatility")
                } footer: {
                    Text("Get notified when market volatility exceeds your threshold")
                }
                
                // Frequent Checking Notifications
                Section {
                    Toggle("Enable Frequent Check Alerts", isOn: $viewModel.frequentCheckEnabled)
                    
                    if viewModel.frequentCheckEnabled {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Check Threshold: \(Int(viewModel.frequentCheckThreshold)) times")
                                .font(.subheadline)
                            
                            Slider(value: $viewModel.frequentCheckThreshold, in: 5...50, step: 1)
                            
                            TextField("Notification Title", text: $viewModel.frequentCheckTitle)
                            TextField("Notification Message", text: $viewModel.frequentCheckMessage, axis: .vertical)
                                .lineLimit(2...4)
                        }
                    }
                } header: {
                    Text("Frequent Checking")
                } footer: {
                    Text("Get notified when you check the app too frequently")
                }
                
                // Cooldown Reminders
                Section {
                    Toggle("Enable Cooldown Reminders", isOn: $viewModel.cooldownReminderEnabled)
                    
                    if viewModel.cooldownReminderEnabled {
                        TextField("Notification Title", text: $viewModel.cooldownTitle)
                        TextField("Notification Message", text: $viewModel.cooldownMessage, axis: .vertical)
                            .lineLimit(2...4)
                    }
                } header: {
                    Text("Cooldown Mode")
                } footer: {
                    Text("Get reminders when cooldown mode is active")
                }
                
                // Permission Status
                Section {
                    HStack {
                        Image(systemName: viewModel.hasPermission ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(viewModel.hasPermission ? .green : .orange)
                        Text(viewModel.hasPermission ? "Notifications Enabled" : "Notifications Disabled")
                            .foregroundColor(viewModel.hasPermission ? .primary : .secondary)
                        Spacer()
                        if !viewModel.hasPermission {
                            Button("Enable") {
                                viewModel.requestPermission()
                            }
                            .foregroundColor(.blue)
                        }
                    }
                } header: {
                    Text("Permission Status")
                } footer: {
                    if !viewModel.hasPermission {
                        Text("Enable notifications in Settings > FomonitorApp > Notifications to receive alerts")
                    } else {
                        Text("Notifications are enabled and ready to use")
                    }
                }
                
                // Test Notifications
                Section {
                    Button("Send Test Notifications") {
                        viewModel.sendAllTestNotifications()
                    }
                    .foregroundColor(.blue)
                    .disabled(!viewModel.hasPermission)
                } header: {
                    Text("Testing")
                } footer: {
                    if viewModel.hasPermission {
                        Text("Test all notification types. They will appear 2 seconds apart.")
                    } else {
                        Text("Enable notifications first to test")
                    }
                }
                
                // Reset to Defaults
                Section {
                    Button("Reset to Defaults") {
                        viewModel.resetToDefaults()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Notification Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.checkPermission()
            }
        }
    }
}

#Preview {
    NotificationSettingsView()
}

