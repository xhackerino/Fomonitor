//
//  PortfolioDetailViewModel.swift
//  FomonitorApp

import Foundation
import SwiftUI
import Combine
import CoreData

@MainActor
class PortfolioDetailViewModel: ObservableObject {
    @Published var asset: PortfolioAsset
    @Published var analytics: PortfolioAnalytics?
    @Published var priceHistory: [PricePoint] = []
    @Published var behaviorHistory: [BehaviorDataPoint] = []
    @Published var isLoading = false
    
    private let behaviorTracker = BehaviorTracker.shared
    private let finnhubService = FinnhubService.shared
    
    init(asset: PortfolioAsset) {
        self.asset = asset
    }
    
    /// Load detailed analytics for the asset
    func loadAnalytics(context: NSManagedObjectContext) async {
        isLoading = true
        
        // Get behavior data
        let behaviors = behaviorTracker.getBehaviors(from: context, withinHours: 24 * 7)
        
        // Get mood data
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
        
        // Calculate analytics
        let checkFrequency = EmotionalRiskCalculator.calculateCheckFrequency(
            for: asset.symbol,
            behaviors: behaviors,
            withinDays: 7
        )
        
        let volatility = calculateVolatility(for: asset.symbol)
        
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
        
        // Calculate FOMO exposure (simplified - would need total portfolio value)
        let fomoExposure = emotionalRisk // Simplified
        
        analytics = PortfolioAnalytics(
            symbol: asset.symbol,
            checkFrequency: checkFrequency,
            volatility: volatility,
            moodCorrelation: moodCorrelation,
            emotionalRiskScore: emotionalRisk,
            fomoExposureScore: fomoExposure
        )
        
        // Generate price history (mock - in production, fetch from API)
        generatePriceHistory()
        
        // Generate behavior history
        generateBehaviorHistory(behaviors: behaviors)
        
        isLoading = false
    }
    
    private func calculateVolatility(for symbol: String) -> Double {
        // Simplified - in production, fetch historical data
        return 5.0
    }
    
    private func generatePriceHistory() {
        var history: [PricePoint] = []
        let basePrice = asset.currentPrice ?? 100.0
        let volatility = analytics?.volatility ?? 5.0 / 100
        
        for i in 0..<24 {
            let time = Date().addingTimeInterval(TimeInterval(-(23 - i) * 3600))
            let randomChange = Double.random(in: -volatility...volatility)
            let price = basePrice * (1 + randomChange)
            history.append(PricePoint(time: time, price: price))
        }
        
        priceHistory = history
    }
    
    private func generateBehaviorHistory(behaviors: [UserBehaviorData]) {
        let assetBehaviors = behaviors.filter { $0.assetId == asset.symbol }
        behaviorHistory = assetBehaviors.map { behavior in
            BehaviorDataPoint(
                date: behavior.timestamp,
                checkCount: 1,
                volatility: behavior.volatility
            )
        }
    }
}

struct BehaviorDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let checkCount: Int
    let volatility: Double
}

