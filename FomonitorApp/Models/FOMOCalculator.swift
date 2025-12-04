//
//  FOMOCalculator.swift
//  FomonitorApp

import Foundation

struct FOMOCalculator {
    /// Calculate FOMO Index based on check frequency, volatility, and time since last check
    /// Formula: (checkFrequency * volatility) / max(timeSinceLastCheck, 1)
    /// Result is clamped to 0-100
    static func calculateFOMOIndex(
        checkFrequency: Double,
        volatility: Double,
        timeSinceLastCheck: TimeInterval
    ) -> Double {
        let timeInterval = max(timeSinceLastCheck, 1) // Prevent division by zero
        let rawIndex = (checkFrequency * volatility) / timeInterval
        return min(max(rawIndex, 0), 100) // Clamp to 0-100
    }
    
    /// Calculate check frequency (checks per hour) from behavior logs
    static func calculateCheckFrequency(from behaviors: [UserBehaviorData], withinHours: Double = 24) -> Double {
        let cutoffDate = Date().addingTimeInterval(-withinHours * 3600)
        let recentBehaviors = behaviors.filter { $0.timestamp >= cutoffDate }
        return Double(recentBehaviors.count) / withinHours
    }
    
    /// Calculate average volatility from recent behaviors
    static func calculateAverageVolatility(from behaviors: [UserBehaviorData], withinHours: Double = 24) -> Double {
        let cutoffDate = Date().addingTimeInterval(-withinHours * 3600)
        let recentBehaviors = behaviors.filter { $0.timestamp >= cutoffDate }
        guard !recentBehaviors.isEmpty else { return 0 }
        let sum = recentBehaviors.reduce(0.0) { $0 + $1.volatility }
        return sum / Double(recentBehaviors.count)
    }
    
    /// Get time since last check in seconds
    static func timeSinceLastCheck(lastCheckDate: Date?) -> TimeInterval {
        guard let lastCheck = lastCheckDate else { return 3600 } // Default to 1 hour if never checked
        return Date().timeIntervalSince(lastCheck)
    }
    
    /// Get FOMO level description
    static func fomoLevel(for index: Double) -> (level: String, color: String) {
        switch index {
        case 0..<30:
            return ("Low", "green")
        case 30..<60:
            return ("Moderate", "yellow")
        case 60...100:
            return ("High", "red")
        default:
            return ("Unknown", "gray")
        }
    }
}

// Note: UserBehaviorData is defined in UserBehavior.swift

