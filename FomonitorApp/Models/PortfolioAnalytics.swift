//
//  PortfolioAnalytics.swift
//  FomonitorApp

import Foundation

/// Analytics data for a single portfolio asset
struct PortfolioAnalytics {
    let symbol: String
    let checkFrequency: Double // Checks per day
    let volatility: Double // Current volatility percentage
    let moodCorrelation: Double // Correlation between mood and asset volatility
    let emotionalRiskScore: Double // 0-100
    let fomoExposureScore: Double // 0-100
    
    var emotionalRiskLevel: EmotionalRiskLevel {
        switch emotionalRiskScore {
        case 0..<30:
            return .low
        case 30..<60:
            return .medium
        case 60...100:
            return .high
        default:
            return .low
        }
    }
}

enum EmotionalRiskLevel: String {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "red"
        }
    }
}

/// Portfolio-level analytics
struct PortfolioSummary {
    let totalNetWorth: Double
    let totalCostBasis: Double
    let totalProfitLoss: Double
    let totalProfitLossPercentage: Double
    let portfolioFOMOIndex: Double // Portfolio-weighted FOMO Index
    let assetCount: Int
}

