//
//  EmotionalRiskCalculator.swift
//  FomonitorApp

import Foundation

struct EmotionalRiskCalculator {
    /// Calculate emotional risk score for an asset
    /// Formula: normalize(checkFrequency * volatility - moodCorrelation)
    /// Result clamped to 0-100
    static func calculateEmotionalRisk(
        checkFrequency: Double,
        volatility: Double,
        moodCorrelation: Double
    ) -> Double {
        // Normalize check frequency (assume max 20 checks per day is high)
        let normalizedFrequency = min(checkFrequency / 20.0, 1.0) * 100
        
        // Normalize volatility (assume max 50% is high)
        let normalizedVolatility = min(volatility / 50.0, 1.0) * 100
        
        // Mood correlation is already normalized (-1 to 1), convert to 0-100 scale
        // Negative correlation (mood drops with volatility) increases risk
        let normalizedMoodCorrelation = (1.0 - moodCorrelation) * 50 // Convert -1..1 to 0..100
        
        // Calculate risk: higher frequency and volatility increase risk
        // Lower mood correlation (more negative) increases risk
        let rawRisk = (normalizedFrequency * 0.4) + (normalizedVolatility * 0.4) + (normalizedMoodCorrelation * 0.2)
        
        return min(max(rawRisk, 0), 100) // Clamp to 0-100
    }
    
    /// Calculate check frequency for an asset over the last N days
    static func calculateCheckFrequency(
        for symbol: String,
        behaviors: [UserBehaviorData],
        withinDays: Double = 7
    ) -> Double {
        let cutoffDate = Date().addingTimeInterval(-withinDays * 24 * 3600)
        let assetBehaviors = behaviors.filter { $0.assetId == symbol && $0.timestamp >= cutoffDate }
        return Double(assetBehaviors.count) / withinDays
    }
    
    /// Calculate mood correlation for an asset
    /// Simplified: average mood during high volatility periods vs global average
    static func calculateMoodCorrelation(
        for symbol: String,
        behaviors: [UserBehaviorData],
        moodEntries: [MoodEntryData],
        volatilityThreshold: Double = 10.0
    ) -> Double {
        // Find high volatility periods for this asset
        let highVolatilityBehaviors = behaviors.filter { 
            $0.assetId == symbol && $0.volatility >= volatilityThreshold 
        }
        
        guard !highVolatilityBehaviors.isEmpty else {
            // No high volatility data, return neutral
            return 0.0
        }
        
        // Get mood entries within 1 hour of high volatility events
        var moodsDuringHighVol: [Int] = []
        for behavior in highVolatilityBehaviors {
            let timeWindow = behavior.timestamp.addingTimeInterval(-1800)...behavior.timestamp.addingTimeInterval(1800)
            let relevantMoods = moodEntries.filter { timeWindow.contains($0.timestamp) }
            moodsDuringHighVol.append(contentsOf: relevantMoods.map { $0.mood.value })
        }
        
        // Calculate average mood during high volatility
        let avgMoodDuringHighVol = moodsDuringHighVol.isEmpty ? 3.0 : 
            Double(moodsDuringHighVol.reduce(0, +)) / Double(moodsDuringHighVol.count)
        
        // Calculate global average mood
        let globalAvgMood = moodEntries.isEmpty ? 3.0 :
            Double(moodEntries.map { $0.mood.value }.reduce(0, +)) / Double(moodEntries.count)
        
        // Correlation: negative means mood drops during high volatility (bad)
        // Positive means mood stays stable or improves (good)
        let correlation = avgMoodDuringHighVol - globalAvgMood
        
        // Normalize to -1 to 1 range (assuming max difference of 3)
        return max(-1.0, min(1.0, correlation / 3.0))
    }
}

