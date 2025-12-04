//
//  MarketViewModel.swift
//  FomonitorApp

import Foundation
import SwiftUI
import Combine
import CoreData

@MainActor
class MarketViewModel: ObservableObject {
    @Published var cryptoAssets: [Asset] = []
    @Published var stockAssets: [Asset] = []
    @Published var topMovers: [Asset] = []
    @Published var errorMessage: String?
    @Published var selectedAsset: Asset?
    
    // Sorting options
    @Published var stockSortOption: AssetSortOption = .alphabet
    @Published var stockSortDirection: SortDirection = .ascending
    @Published var cryptoSortOption: AssetSortOption = .price
    @Published var cryptoSortDirection: SortDirection = .descending
    
    private let finnhubService = FinnhubService.shared
    private let behaviorTracker = BehaviorTracker.shared
    nonisolated(unsafe) private var refreshTimer: Timer?
    private var context: NSManagedObjectContext?
    private var hasLoadedInitially = false
    
    var allAssets: [Asset] {
        cryptoAssets + stockAssets
    }
    
    var sortedStockAssets: [Asset] {
        let sorted = stockAssets.sorted { asset1, asset2 in
            let comparison: Bool
            switch stockSortOption {
            case .alphabet:
                comparison = asset1.symbol < asset2.symbol
            case .price:
                comparison = (asset1.currentPrice ?? 0) < (asset2.currentPrice ?? 0)
            case .priceChange:
                comparison = (asset1.priceChangePercentage24h ?? 0) < (asset2.priceChangePercentage24h ?? 0)
            }
            return stockSortDirection.isAscending ? comparison : !comparison
        }
        return sorted
    }
    
    var sortedCryptoAssets: [Asset] {
        let sorted = cryptoAssets.sorted { asset1, asset2 in
            let comparison: Bool
            switch cryptoSortOption {
            case .alphabet:
                comparison = asset1.symbol < asset2.symbol
            case .price:
                comparison = (asset1.currentPrice ?? 0) < (asset2.currentPrice ?? 0)
            case .priceChange:
                comparison = (asset1.priceChangePercentage24h ?? 0) < (asset2.priceChangePercentage24h ?? 0)
            }
            return cryptoSortDirection.isAscending ? comparison : !comparison
        }
        return sorted
    }
    
    func loadAssets(context: NSManagedObjectContext, forceRefresh: Bool = false) {
        // Store context for timer updates
        self.context = context
        
        // Track market view opened only on initial load
        if !hasLoadedInitially {
        behaviorTracker.recordMarketViewOpened(volatility: 0, context: context)
        }
        
        // Fetch prices in background without blocking UI
        Task { @MainActor in
        do {
                let (cryptos, stocks) = try await finnhubService.fetchAllMarketPrices(cryptoLimit: 15, stockLimit: 20)
                // Update prices as they arrive - no waiting
                self.cryptoAssets = cryptos
                self.stockAssets = stocks
                self.errorMessage = nil
                self.hasLoadedInitially = true
                print("✅ Loaded \(cryptos.count) cryptos and \(stocks.count) stocks from Finnhub in one batch")
        } catch {
                // Only show error if we have no existing data
                if self.cryptoAssets.isEmpty && self.stockAssets.isEmpty {
                    self.errorMessage = "Failed to load market prices: \(error.localizedDescription)"
                }
                print("❌ Error loading market prices: \(error)")
            }
        }
    }
    
    func selectAsset(_ asset: Asset, context: NSManagedObjectContext) {
        selectedAsset = asset
        behaviorTracker.recordAssetTapped(assetId: asset.id, volatility: asset.volatility, context: context)
    }
    
    func refreshAssets(context: NSManagedObjectContext) {
        loadAssets(context: context, forceRefresh: true)
    }
    
    func refreshAssetsAsync(context: NSManagedObjectContext) async {
        // Async version for pull-to-refresh - always force refresh
        await loadAssetsAsync(context: context, forceRefresh: true)
    }
    
    func loadAssetsAsync(context: NSManagedObjectContext, forceRefresh: Bool = false) async {
        // Store context for timer updates
        self.context = context
        
        // Fetch prices in background without blocking UI
        do {
            let (cryptos, stocks) = try await finnhubService.fetchAllMarketPrices(cryptoLimit: 15, stockLimit: 20)
            // Update prices as they arrive - no waiting
            self.cryptoAssets = cryptos
            self.stockAssets = stocks
            self.errorMessage = nil
            self.hasLoadedInitially = true
            print("✅ Loaded \(cryptos.count) cryptos and \(stocks.count) stocks from Finnhub in one batch")
        } catch {
            // Only show error if we have no existing data
            if self.cryptoAssets.isEmpty && self.stockAssets.isEmpty {
                self.errorMessage = "Failed to load market prices: \(error.localizedDescription)"
            }
            print("❌ Error loading market prices: \(error)")
        }
    }
    
    // MARK: - Timer Management
    
    func startAutoRefresh(context: NSManagedObjectContext) {
        // Stop any existing timer
        stopAutoRefresh()
        
        // Store context
        self.context = context
        
        // Start timer to refresh every minute
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            guard let self = self, let context = self.context else { return }
            // Refresh in background - no blocking
            self.loadAssets(context: context)
        }
    }
    
    func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
    
    deinit {
        // Timer can be safely invalidated from any thread
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
}

