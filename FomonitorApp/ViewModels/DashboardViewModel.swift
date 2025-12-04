//
//  DashboardViewModel.swift
//  FomonitorApp

import Foundation
import SwiftUI
import Combine
import CoreData

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var fomoIndex: Double = 0
    @Published var lastCheckDate: Date?
    @Published var checksToday: Int = 0
    @Published var averageVolatility: Double = 0
    @Published var isCooldownModeActive: Bool = false
    @Published var cooldownTimeRemaining: TimeInterval?
    
    private let behaviorTracker = BehaviorTracker.shared
    private let portfolioStorage = PortfolioStorageService.shared
    nonisolated(unsafe) private var updateTimer: Timer?
    private var context: NSManagedObjectContext?
    
    func updateStats(context: NSManagedObjectContext) {
        // Store context for timer updates
        self.context = context
        
        // Try to use portfolio-aware FOMO Index first
        let portfolioAssets = portfolioStorage.fetchPortfolioAssets(context: context)
        
        if !portfolioAssets.isEmpty {
            // Calculate portfolio-weighted FOMO Index
            let behaviors = behaviorTracker.getBehaviors(from: context, withinHours: 24 * 7)
            
            let moodRequest: NSFetchRequest<MoodEntryEntity> = MoodEntryEntity.fetchRequest()
            let moodEntries = (try? context.fetch(moodRequest)) ?? []
            let moodData = moodEntries.map { entity in
                MoodEntryData(
                    id: entity.id ?? UUID(),
                    mood: Mood(rawValue: entity.mood ?? "😐") ?? .neutral,
                    timestamp: entity.timestamp ?? Date(),
                    notes: entity.notes,
                    marketVolatility: entity.marketVolatility
                )
            }
            
            // Calculate FOMO scores for each asset
            var assetFOMOs: [(value: Double, fomoScore: Double)] = []
            var totalValue: Double = 0
            
            for asset in portfolioAssets {
                // Simplified: use current value if available, otherwise estimate
                let assetValue = asset.currentValue > 0 ? asset.currentValue : (asset.amount * (asset.averageBuyPrice ?? 100))
                totalValue += assetValue
                
                // Calculate emotional risk for this asset
                let checkFrequency = EmotionalRiskCalculator.calculateCheckFrequency(
                    for: asset.symbol,
                    behaviors: behaviors,
                    withinDays: 7
                )
                
                let volatility = 5.0 // Simplified - would fetch from API
                
                let moodCorrelation = EmotionalRiskCalculator.calculateMoodCorrelation(
                    for: asset.symbol,
                    behaviors: behaviors,
                    moodEntries: moodData,
                    volatilityThreshold: 10.0
                )
                
                let emotionalRisk = EmotionalRiskCalculator.calculateEmotionalRisk(
                    checkFrequency: checkFrequency,
                    volatility: volatility,
                    moodCorrelation: moodCorrelation
                )
                
                // Calculate asset weight
                let assetWeight = totalValue > 0 ? assetValue / totalValue : 0
                
                // Calculate FOMO exposure
                let fomoScore = FOMOExposureCalculator.calculateFOMOExposure(
                    assetWeight: assetWeight,
                    emotionalRiskScore: emotionalRisk
                )
                
                assetFOMOs.append((value: assetValue, fomoScore: fomoScore))
            }
            
            // Calculate portfolio-weighted FOMO Index
            if totalValue > 0 {
                fomoIndex = FOMOExposureCalculator.calculatePortfolioFOMOIndex(
                    assets: assetFOMOs,
                    totalNetWorth: totalValue
                )
            } else {
                // Fallback to original calculation
                calculateOriginalFOMOIndex()
            }
        } else {
            // No portfolio, use original calculation
            calculateOriginalFOMOIndex()
        }
        
        // Update other stats
        lastCheckDate = behaviorTracker.getLastCheckDate()
        checksToday = behaviorTracker.getChecksToday()
        isCooldownModeActive = behaviorTracker.isCooldownModeActive()
        cooldownTimeRemaining = behaviorTracker.getCooldownTimeRemaining()
    }
    
    private func calculateOriginalFOMOIndex() {
        // Get behavior data
        let behaviors = behaviorTracker.getBehaviors(from: PersistenceController.shared.container.viewContext, withinHours: 24)
        
        // Calculate metrics
        let checkFrequency = FOMOCalculator.calculateCheckFrequency(from: behaviors, withinHours: 24)
        let volatility = FOMOCalculator.calculateAverageVolatility(from: behaviors, withinHours: 24)
        let timeSinceLastCheck = FOMOCalculator.timeSinceLastCheck(lastCheckDate: behaviorTracker.getLastCheckDate())
        
        // Calculate FOMO Index
        fomoIndex = FOMOCalculator.calculateFOMOIndex(
            checkFrequency: checkFrequency,
            volatility: volatility,
            timeSinceLastCheck: timeSinceLastCheck
        )
        
        averageVolatility = volatility
    }
    
    func enableCooldownMode() {
        behaviorTracker.enableCooldownMode(durationMinutes: 30)
        isCooldownModeActive = true
        cooldownTimeRemaining = behaviorTracker.getCooldownTimeRemaining()
    }
    
    func disableCooldownMode() {
        behaviorTracker.disableCooldownMode()
        isCooldownModeActive = false
        cooldownTimeRemaining = nil
    }
    
    var fomoLevel: (level: String, color: String) {
        FOMOCalculator.fomoLevel(for: fomoIndex)
    }
    
    var volatilityLevel: String {
        switch averageVolatility {
        case 0..<5:
            return "Low"
        case 5..<15:
            return "Moderate"
        default:
            return "High"
        }
    }
    
    // MARK: - Timer Management
    
    func startAutoUpdate(context: NSManagedObjectContext) {
        // Stop any existing timer
        stopAutoUpdate()
        
        // Store context
        self.context = context
        
        // Update immediately
        updateStats(context: context)
        
        // Start timer to update every minute
        updateTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, let context = self.context else { return }
                self.updateStats(context: context)
            }
        }
    }
    
    func stopAutoUpdate() {
        updateTimer?.invalidate()
        updateTimer = nil
    }
    
    deinit {
        // Timer can be safely invalidated from any thread
        updateTimer?.invalidate()
        updateTimer = nil
    }
}

