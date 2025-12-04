//
//  PortfolioViewModel.swift
//  FomonitorApp

import Foundation
import SwiftUI
import Combine
import CoreData

@MainActor
class PortfolioViewModel: ObservableObject {
    @Published var portfolioAssets: [PortfolioAsset] = []
    @Published var analytics: [String: PortfolioAnalytics] = [:]
    @Published var summary: PortfolioSummary?
    @Published var netWorthHistory: [NetWorthChartData] = []
    @Published var selectedTimePeriod: ChartTimePeriod = .oneMonth
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let portfolioStorage = PortfolioStorageService.shared
    private let netWorthService = NetWorthTrackingService.shared
    private let behaviorTracker = BehaviorTracker.shared
    private let finnhubService = FinnhubService.shared
    
    /// Load portfolio data
    func loadPortfolio(context: NSManagedObjectContext) async {
        isLoading = true
        errorMessage = nil
        
        // Load portfolio assets from CoreData
        portfolioAssets = portfolioStorage.fetchPortfolioAssets(context: context)
        
        // Fetch current prices FIRST before calculating anything
        await updatePrices(context: context)
        
        // Load net worth history (load more data for all time periods)
        netWorthHistory = netWorthService.fetchNetWorthHistoryForChart(context: context, days: 1825) // 5 years
        
        // Calculate analytics after prices are set
        await updateAnalytics(context: context)
        
        // Calculate summary
        calculateSummary()
        
        // Save net worth snapshot if needed (always save after price update)
        if let totalValue = summary?.totalNetWorth, totalValue > 0 {
            try? netWorthService.saveNetWorthSnapshot(value: totalValue, context: context)
            netWorthHistory = netWorthService.fetchNetWorthHistoryForChart(context: context, days: 1825)
        }
        
        isLoading = false
    }
    
    /// Update prices for all assets
    private func updatePrices(context: NSManagedObjectContext) async {
        print("🔄 Fetching prices for \(portfolioAssets.count) assets...")
        
        // Fetch prices for all assets in parallel
        await withTaskGroup(of: (Int, Double?).self) { group in
            for index in portfolioAssets.indices {
                let symbol = portfolioAssets[index].symbol
                group.addTask { [weak self] in
                    guard let self = self else { return (index, nil) }
                    let price = try? await self.fetchPrice(for: symbol)
                    return (index, price)
                }
            }
            
            for await (index, price) in group {
                if let price = price {
                    portfolioAssets[index].currentPrice = price
                    print("✅ Set price for \(portfolioAssets[index].symbol): \(price)")
                } else {
                    // Fallback to buy price if available
                    if portfolioAssets[index].currentPrice == nil,
                       let buyPrice = portfolioAssets[index].averageBuyPrice {
                        portfolioAssets[index].currentPrice = buyPrice
                        print("⚠️ Using buy price for \(portfolioAssets[index].symbol): \(buyPrice)")
                    }
                }
            }
        }
        
        print("✅ Finished fetching prices. Total portfolio value: \(portfolioAssets.reduce(0) { $0 + $1.currentValue })")
    }
    
    /// Calculate analytics for all assets
    private func updateAnalytics(context: NSManagedObjectContext) async {
        // Get behavior and mood data for analytics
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
        
        // Calculate analytics for each asset (prices already fetched)
        for index in portfolioAssets.indices {
            let asset = portfolioAssets[index]
            let symbol = asset.symbol
            
            // Calculate analytics
            let checkFrequency = EmotionalRiskCalculator.calculateCheckFrequency(
                for: symbol,
                behaviors: behaviors,
                withinDays: 7
            )
            
            let volatility = asset.currentPrice != nil ? 
                calculateVolatility(for: symbol) : 0
            
            let moodCorrelation = EmotionalRiskCalculator.calculateMoodCorrelation(
                for: symbol,
                behaviors: behaviors,
                moodEntries: moodData,
                volatilityThreshold: 10.0
            )
            
            let emotionalRisk = EmotionalRiskCalculator.calculateEmotionalRisk(
                checkFrequency: checkFrequency,
                volatility: volatility,
                moodCorrelation: moodCorrelation
            )
            
            analytics[symbol] = PortfolioAnalytics(
                symbol: symbol,
                checkFrequency: checkFrequency,
                volatility: volatility,
                moodCorrelation: moodCorrelation,
                emotionalRiskScore: emotionalRisk,
                fomoExposureScore: 0 // Will be calculated after allocations
            )
            
            portfolioAssets[index] = asset
        }
        
        // Calculate allocations after all prices are updated
        let totalValue = portfolioAssets.reduce(0.0) { $0 + $1.currentValue }
        if totalValue > 0 {
            for index in portfolioAssets.indices {
                var asset = portfolioAssets[index]
                let assetWeight = FOMOExposureCalculator.calculateAssetWeight(
                    assetValue: asset.currentValue,
                    totalNetWorth: totalValue
                )
                asset.allocation = assetWeight * 100
                
                // Update FOMO exposure with correct weight
                if let analytics = analytics[asset.symbol] {
                    let fomoExposure = FOMOExposureCalculator.calculateFOMOExposure(
                        assetWeight: assetWeight,
                        emotionalRiskScore: analytics.emotionalRiskScore
                    )
                    self.analytics[asset.symbol] = PortfolioAnalytics(
                        symbol: analytics.symbol,
                        checkFrequency: analytics.checkFrequency,
                        volatility: analytics.volatility,
                        moodCorrelation: analytics.moodCorrelation,
                        emotionalRiskScore: analytics.emotionalRiskScore,
                        fomoExposureScore: fomoExposure
                    )
                }
                
                portfolioAssets[index] = asset
            }
        } else {
            // If no prices available, use estimated values based on buy price
            let estimatedTotal = portfolioAssets.reduce(0.0) { total, asset in
                let estimatedValue = asset.amount * (asset.averageBuyPrice ?? 100)
                return total + estimatedValue
            }
            if estimatedTotal > 0 {
                for index in portfolioAssets.indices {
                    var asset = portfolioAssets[index]
                    let estimatedValue = asset.amount * (asset.averageBuyPrice ?? 100)
                    let assetWeight = estimatedValue / estimatedTotal
                    asset.allocation = assetWeight * 100
                    portfolioAssets[index] = asset
                }
            }
        }
    }
    
    /// Fetch price for a symbol from Finnhub API
    private func fetchPrice(for symbol: String) async throws -> Double? {
        let upperSymbol = symbol.uppercased()
        
        // Try as crypto first
        do {
            let asset = try await finnhubService.fetchCrypto(symbol: upperSymbol)
            return asset.currentPrice
        } catch {
            // If crypto fails, try as stock
            do {
                let asset = try await finnhubService.fetchStock(symbol: upperSymbol)
                return asset.currentPrice
            } catch {
                print("Error fetching \(upperSymbol) from Finnhub: \(error)")
                return nil
            }
        }
    }
    
    /// Calculate volatility for an asset (simplified)
    private func calculateVolatility(for symbol: String) -> Double {
        // In production, fetch historical data and calculate
        // For now, return a placeholder
        return 5.0
    }
    
    /// Calculate portfolio summary
    private func calculateSummary() {
        let totalValue = portfolioAssets.reduce(0.0) { $0 + $1.currentValue }
        let totalCost = portfolioAssets.reduce(0.0) { $0 + $1.costBasis }
        let totalPL = totalValue - totalCost
        let totalPLPercentage = totalCost > 0 ? (totalPL / totalCost) * 100 : 0
        
        // Calculate portfolio-weighted FOMO Index
        let assetFOMOs = portfolioAssets.map { asset in
            (value: asset.currentValue, fomoScore: analytics[asset.symbol]?.fomoExposureScore ?? 0)
        }
        
        let portfolioFOMO = FOMOExposureCalculator.calculatePortfolioFOMOIndex(
            assets: assetFOMOs,
            totalNetWorth: totalValue > 0 ? totalValue : 1
        )
        
        summary = PortfolioSummary(
            totalNetWorth: totalValue,
            totalCostBasis: totalCost,
            totalProfitLoss: totalPL,
            totalProfitLossPercentage: totalPLPercentage,
            portfolioFOMOIndex: portfolioFOMO,
            assetCount: portfolioAssets.count
        )
    }
    
    /// Refresh portfolio data
    func refresh(context: NSManagedObjectContext) async {
        await loadPortfolio(context: context)
    }
    
    /// Delete an asset
    func deleteAsset(_ asset: PortfolioAsset, context: NSManagedObjectContext) {
        do {
            try portfolioStorage.deletePortfolioAsset(id: asset.id, context: context)
            portfolioAssets.removeAll { $0.id == asset.id }
            analytics.removeValue(forKey: asset.symbol)
            calculateSummary()
        } catch {
            errorMessage = "Failed to delete asset: \(error.localizedDescription)"
        }
    }
    
    /// Get top movers from user's portfolio
    func getTopMovers() -> [PortfolioAsset] {
        // Calculate price changes for portfolio assets
        // For now, we'll use a simplified approach - in production, fetch historical prices
        return portfolioAssets
            .sorted { abs($0.profitLossPercentage) > abs($1.profitLossPercentage) }
            .prefix(10)
            .map { $0 }
    }
}


