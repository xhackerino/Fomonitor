//
//  AddAssetViewModel.swift
//  FomonitorApp
//

import Foundation
import SwiftUI
import Combine
import CoreData

@MainActor
class AddAssetViewModel: ObservableObject {
    @Published var symbol: String = ""
    @Published var amount: String = ""
    @Published var buyPrice: String = ""
    @Published var notes: String = ""
    @Published var isSearching = false
    @Published var searchResults: [Asset] = []
    @Published var selectedAsset: Asset?
    @Published var errorMessage: String?
    
    private let finnhubService = FinnhubService.shared
    private let portfolioStorage = PortfolioStorageService.shared
    private var searchTask: Task<Void, Never>?
    
    /// Search for assets (with debouncing)
    func searchAssets() async {
        // Cancel previous search task
        searchTask?.cancel()
        
        guard !symbol.isEmpty else {
            await MainActor.run {
                searchResults = []
                isSearching = false
            }
            return
        }
        
        // Debounce: wait 300ms before searching
        searchTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms
            
            // Check if task was cancelled
            guard !Task.isCancelled else { return }
            
            // Clear previous results
            searchResults = []
            isSearching = true
            errorMessage = nil
            
            // Search in both crypto and stocks in parallel
            async let cryptoResults = searchCryptos()
            async let stockResults = searchStocks()
            
            let (cryptos, stocks) = await (cryptoResults, stockResults)
            
            // Check again if task was cancelled
            guard !Task.isCancelled else { return }
            
            // Combine results
            searchResults = cryptos + stocks
            isSearching = false
        }
    }
    
    private func searchCryptos() async -> [Asset] {
        do {
            let assets = try await finnhubService.fetchTopCryptos(limit: 50)
            let filtered = assets.filter { asset in
                asset.symbol.lowercased().contains(symbol.lowercased()) ||
                asset.name.lowercased().contains(symbol.lowercased())
            }
            return filtered
        } catch {
            print("Error searching cryptos: \(error)")
            return []
        }
    }
    
    private func searchStocks() async -> [Asset] {
        // First, try exact symbol match (fast)
        do {
            let asset = try await finnhubService.fetchStock(symbol: symbol.uppercased())
            return [asset]
        } catch {
            // If exact match fails, try searching in popular stocks
            return await searchPopularStocks()
        }
    }
    
    private func searchPopularStocks() async -> [Asset] {
        do {
            let assets = try await finnhubService.fetchPopularStocks()
            let filtered = assets.filter { asset in
                asset.symbol.lowercased().contains(symbol.lowercased()) ||
                asset.name.lowercased().contains(symbol.lowercased())
            }
            return filtered
        } catch {
            print("Error searching popular stocks: \(error)")
            return []
        }
    }
    
    /// Save the asset to portfolio
    func saveAsset(context: NSManagedObjectContext) throws {
        guard let selectedAsset = selectedAsset else {
            throw NSError(domain: "AddAssetViewModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "No asset selected"])
        }
        
        guard let amountValue = Double(amount), amountValue > 0 else {
            throw NSError(domain: "AddAssetViewModel", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid amount"])
        }
        
        // Parse buy price - if empty or invalid, set to nil
        let buyPriceValue: Double?
        if buyPrice.isEmpty {
            buyPriceValue = nil
        } else if let price = Double(buyPrice), price > 0 {
            buyPriceValue = price
        } else {
            buyPriceValue = nil // Invalid input, treat as optional
        }
        
        let portfolioAsset = PortfolioAsset(
            symbol: selectedAsset.symbol,
            amount: amountValue,
            averageBuyPrice: buyPriceValue,
            notes: notes.isEmpty ? nil : notes
        )
        
        try portfolioStorage.savePortfolioAsset(portfolioAsset, context: context)
        
        // Reset form
        self.symbol = ""
        self.amount = ""
        self.buyPrice = ""
        self.notes = ""
        self.selectedAsset = nil
        self.searchResults = []
    }
    
    /// Select an asset from search results
    func selectAsset(_ asset: Asset) {
        selectedAsset = asset
        symbol = asset.symbol
        searchResults = []
    }
}

