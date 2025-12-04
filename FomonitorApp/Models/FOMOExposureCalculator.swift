//
//  FOMOExposureCalculator.swift
//  FomonitorApp

import Foundation

struct FOMOExposureCalculator {
    /// Calculate FOMO Exposure Score for a single asset
    /// Formula: assetWeight * emotionalRiskScore
    /// Result clamped to 0-100
    static func calculateFOMOExposure(
        assetWeight: Double,
        emotionalRiskScore: Double
    ) -> Double {
        let exposure = assetWeight * emotionalRiskScore
        return min(max(exposure, 0), 100)
    }
    
    /// Calculate portfolio-weighted FOMO Index
    /// Formula: Σ (assetWeight * assetFOMOScore)
    /// Where assetWeight = assetValue / totalNetWorth
    static func calculatePortfolioFOMOIndex(
        assets: [(value: Double, fomoScore: Double)],
        totalNetWorth: Double
    ) -> Double {
        guard totalNetWorth > 0 else { return 0 }
        
        let weightedSum = assets.reduce(0.0) { sum, asset in
            let weight = asset.value / totalNetWorth
            return sum + (weight * asset.fomoScore)
        }
        
        return min(max(weightedSum, 0), 100) // Clamp to 0-100
    }
    
    /// Calculate asset weight in portfolio
    static func calculateAssetWeight(assetValue: Double, totalNetWorth: Double) -> Double {
        guard totalNetWorth > 0 else { return 0 }
        return assetValue / totalNetWorth
    }
}

