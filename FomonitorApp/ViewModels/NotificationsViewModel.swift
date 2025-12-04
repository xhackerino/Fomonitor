//
//  NotificationsViewModel.swift
//  FomonitorApp
//

import Foundation
import Combine
import UserNotifications
import UIKit

@MainActor
class NotificationsViewModel: ObservableObject {
    static let shared = NotificationsViewModel()
    
    @Published var hasPermission = false
    
    // High Volatility Settings
    @Published var highVolatilityEnabled = true
    @Published var volatilityThreshold: Double = 15.0
    @Published var highVolatilityTitle = "High Volatility Detected"
    @Published var highVolatilityMessage = "Market volatility is high. Take a moment to reflect before making any decisions."
    
    // Frequent Check Settings
    @Published var frequentCheckEnabled = true
    @Published var frequentCheckThreshold: Double = 10.0
    @Published var frequentCheckTitle = "Frequent Checking Alert"
    @Published var frequentCheckMessage = "You've opened the app {count} times today. Take a moment to reflect on your behavior."
    
    // Cooldown Settings
    @Published var cooldownReminderEnabled = true
    @Published var cooldownTitle = "Cooldown Mode Active"
    @Published var cooldownMessage = "You're in cooldown mode. Take this time to step away from the markets."
    
    private let userDefaults = UserDefaults.standard
    private var cancellables = Set<AnyCancellable>()
    
    private enum Keys {
        static let highVolatilityEnabled = "highVolatilityEnabled"
        static let volatilityThreshold = "volatilityThreshold"
        static let highVolatilityTitle = "highVolatilityTitle"
        static let highVolatilityMessage = "highVolatilityMessage"
        static let frequentCheckEnabled = "frequentCheckEnabled"
        static let frequentCheckThreshold = "frequentCheckThreshold"
        static let frequentCheckTitle = "frequentCheckTitle"
        static let frequentCheckMessage = "frequentCheckMessage"
        static let cooldownEnabled = "cooldownEnabled"
        static let cooldownTitle = "cooldownTitle"
        static let cooldownMessage = "cooldownMessage"
    }
    
    private init() {
        loadSettings()
        setupObservers()
        checkPermission()
    }
    
    private func loadSettings() {
        if userDefaults.object(forKey: Keys.highVolatilityEnabled) != nil {
            highVolatilityEnabled = userDefaults.bool(forKey: Keys.highVolatilityEnabled)
        }
        if userDefaults.object(forKey: Keys.frequentCheckEnabled) != nil {
            frequentCheckEnabled = userDefaults.bool(forKey: Keys.frequentCheckEnabled)
        }
        if userDefaults.object(forKey: Keys.cooldownEnabled) != nil {
            cooldownReminderEnabled = userDefaults.bool(forKey: Keys.cooldownEnabled)
        }
        
        let vt = userDefaults.double(forKey: Keys.volatilityThreshold)
        volatilityThreshold = vt == 0 ? 15.0 : vt
        
        let ft = userDefaults.double(forKey: Keys.frequentCheckThreshold)
        frequentCheckThreshold = ft == 0 ? 10.0 : ft
        
        highVolatilityTitle = userDefaults.string(forKey: Keys.highVolatilityTitle) ?? highVolatilityTitle
        highVolatilityMessage = userDefaults.string(forKey: Keys.highVolatilityMessage) ?? highVolatilityMessage
        
        frequentCheckTitle = userDefaults.string(forKey: Keys.frequentCheckTitle) ?? frequentCheckTitle
        frequentCheckMessage = userDefaults.string(forKey: Keys.frequentCheckMessage) ?? frequentCheckMessage
        
        cooldownTitle = userDefaults.string(forKey: Keys.cooldownTitle) ?? cooldownTitle
        cooldownMessage = userDefaults.string(forKey: Keys.cooldownMessage) ?? cooldownMessage
    }
    
    private func setupObservers() {
        func bind<T: Codable>(_ publisher: Published<T>.Publisher, to key: String) {
            publisher
                .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
                .sink { [weak self] value in
                    if let encoded = try? JSONEncoder().encode(value) {
                        self?.userDefaults.set(encoded, forKey: key)
                    }
                }
                .store(in: &cancellables)
        }
        
        func bindText(_ publisher: Published<String>.Publisher, to key: String) {
            publisher
                .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
                .sink { [weak self] value in
                    self?.userDefaults.set(value, forKey: key)
                }
                .store(in: &cancellables)
        }
        
        $highVolatilityEnabled
            .dropFirst()
            .sink { [weak self] value in
                self?.userDefaults.set(value, forKey: Keys.highVolatilityEnabled)
            }
            .store(in: &cancellables)
        
        $frequentCheckEnabled
            .dropFirst()
            .sink { [weak self] value in
                self?.userDefaults.set(value, forKey: Keys.frequentCheckEnabled)
            }
            .store(in: &cancellables)
        
        $cooldownReminderEnabled
            .dropFirst()
            .sink { [weak self] value in
                self?.userDefaults.set(value, forKey: Keys.cooldownEnabled)
            }
            .store(in: &cancellables)
        
        $volatilityThreshold
            .dropFirst()
            .sink { [weak self] value in
                self?.userDefaults.set(value, forKey: Keys.volatilityThreshold)
            }
            .store(in: &cancellables)
        
        $frequentCheckThreshold
            .dropFirst()
            .sink { [weak self] value in
                self?.userDefaults.set(value, forKey: Keys.frequentCheckThreshold)
            }
            .store(in: &cancellables)
        
        bindText($highVolatilityTitle, to: Keys.highVolatilityTitle)
        bindText($highVolatilityMessage, to: Keys.highVolatilityMessage)
        bindText($frequentCheckTitle, to: Keys.frequentCheckTitle)
        bindText($frequentCheckMessage, to: Keys.frequentCheckMessage)
        bindText($cooldownTitle, to: Keys.cooldownTitle)
        bindText($cooldownMessage, to: Keys.cooldownMessage)
    }
    
    func requestPermission() {
        Task { @MainActor in
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                hasPermission = granted
            } catch {
                print("Error requesting notification permission: \(error)")
            }
        }
    }
    
    func checkPermission() {
        Task { @MainActor in
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            hasPermission = settings.authorizationStatus == .authorized
        }
    }
    
    private func scheduleNotification(id: String, title: String, body: String) async {
        // Check permission first
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard settings.authorizationStatus == .authorized else {
            print("⚠️ Notification permission not granted. Current status: \(settings.authorizationStatus.rawValue)")
            return
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1
        
        // Use immediate trigger (0.1 seconds) for test notifications
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        let request = UNNotificationRequest(identifier: "\(id)_\(UUID().uuidString)", content: content, trigger: trigger)
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("✅ Notification scheduled: \(title)")
        } catch {
            print("❌ Error scheduling notification: \(error.localizedDescription)")
        }
    }
    
    func scheduleHighVolatilityNotification() async {
        guard highVolatilityEnabled else {
            print("⚠️ High volatility notifications are disabled")
            return
        }
        await scheduleNotification(
            id: "highVolatility",
            title: highVolatilityTitle,
            body: highVolatilityMessage
        )
    }
    
    func scheduleFrequentCheckNotification(checkCount: Int) async {
        guard frequentCheckEnabled else {
            print("⚠️ Frequent check notifications are disabled")
            return
        }
        let message = frequentCheckMessage.replacingOccurrences(of: "{count}", with: "\(checkCount)")
        await scheduleNotification(
            id: "frequentCheck",
            title: frequentCheckTitle,
            body: message
        )
    }
    
    func scheduleCooldownReminder() async {
        guard cooldownReminderEnabled else {
            print("⚠️ Cooldown reminder notifications are disabled")
            return
        }
        await scheduleNotification(
            id: "cooldownReminder",
            title: cooldownTitle,
            body: cooldownMessage
        )
    }
    
    func sendAllTestNotifications() {
        // Check permission first
        Task { @MainActor in
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            print("📱 Current notification authorization status: \(settings.authorizationStatus.rawValue)")
            
            if settings.authorizationStatus != .authorized {
                print("⚠️ Requesting notification permission first...")
                let granted = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                hasPermission = granted ?? false
                
                if !hasPermission {
                    print("❌ Notification permission denied. Please enable in Settings > FomonitorApp > Notifications")
                    return
                }
                print("✅ Notification permission granted")
            }
            
            print("📱 Sending test notifications...")
            
            // Send first notification immediately
            await scheduleHighVolatilityNotification()
            
            // Send second notification after 2 seconds
            try? await Task.sleep(for: .seconds(2))
            await scheduleFrequentCheckNotification(checkCount: 10)
            
            // Send third notification after another 2 seconds
            try? await Task.sleep(for: .seconds(2))
            await scheduleCooldownReminder()
            
            print("✅ All test notifications scheduled")
        }
    }
    
    func resetToDefaults() {
        highVolatilityEnabled = true
        volatilityThreshold = 15.0
        highVolatilityTitle = "High Volatility Detected"
        highVolatilityMessage = "Market volatility is high. Take a moment to reflect before making any decisions."
        
        frequentCheckEnabled = true
        frequentCheckThreshold = 10.0
        frequentCheckTitle = "Frequent Checking Alert"
        frequentCheckMessage = "You've opened the app {count} times today. Take a moment to reflect on your behavior."
        
        cooldownReminderEnabled = true
        cooldownTitle = "Cooldown Mode Active"
        cooldownMessage = "You're in cooldown mode. Take this time to step away from the markets."
    }
}
