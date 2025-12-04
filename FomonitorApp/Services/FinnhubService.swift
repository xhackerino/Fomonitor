//
//  FinnhubService.swift
//  FomonitorApp
//

import Foundation

class FinnhubService {
    static let shared = FinnhubService()
    
    // Finnhub API endpoints
    private let baseURL = "https://finnhub.io/api/v1"
    private let session = URLSession.shared
    
    private let apiKey = "YOUR_FINNHUB_API_KEY_HERE"
    
    // Symbol name cache (persisted in UserDefaults)
    private var symbolNameCache: [String: String] = [:]
    private let cacheKey = "FinnhubSymbolNameCache"
    private var isPreloadingNames = false
    
    private init() {
        loadCacheFromUserDefaults()
    }
    
    // MARK: - Cache Management
    
    /// Load symbol name cache from UserDefaults
    private func loadCacheFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: cacheKey),
           let cache = try? JSONDecoder().decode([String: String].self, from: data) {
            symbolNameCache = cache
        }
    }
    
    /// Save symbol name cache to UserDefaults
    private func saveCacheToUserDefaults() {
        if let data = try? JSONEncoder().encode(symbolNameCache) {
            UserDefaults.standard.set(data, forKey: cacheKey)
        }
    }
    
    /// Preload all US stock symbol names (called lazily on first fetch)
    func preloadSymbolNames() async {
        // Prevent concurrent preloading
        guard !isPreloadingNames, symbolNameCache.isEmpty else { return }
        isPreloadingNames = true
        
        defer { isPreloadingNames = false }
        
        guard let url = URL(string: "\(baseURL)/stock/symbol?exchange=US&token=\(apiKey)") else {
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30.0
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return
            }
            
            // Parse symbol list response
            struct SymbolInfo: Codable {
                let symbol: String
                let description: String?
            }
            
            let symbols = try JSONDecoder().decode([SymbolInfo].self, from: data)
            
            // Fill cache
            for symbolInfo in symbols {
                if let description = symbolInfo.description, !description.isEmpty {
                    symbolNameCache[symbolInfo.symbol.uppercased()] = description
                }
            }
            
            // Save to UserDefaults
            saveCacheToUserDefaults()
            
            print("✅ Preloaded \(symbolNameCache.count) symbol names")
        } catch {
            print("⚠️ Failed to preload symbol names: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Stock Prices
    
    /// Fetch stock prices for multiple symbols (parallel fetching)
    func fetchStocks(symbols: [String]) async throws -> [Asset] {
        guard !symbols.isEmpty else { return [] }
        
        // Lazy preload symbol names on first fetch if cache is empty
        if symbolNameCache.isEmpty {
            Task {
                await preloadSymbolNames()
            }
        }
        
        // Split into batches if needed (>50 symbols)
        let batchSize = 40
        let chunks = symbols.chunked(into: batchSize)
        var allAssets: [Asset] = []
        
        for (index, chunk) in chunks.enumerated() {
            // Process each chunk in parallel
            let chunkAssets = try await withThrowingTaskGroup(of: Asset?.self) { group in
                var results: [Asset?] = []
                
                for symbol in chunk {
                    group.addTask {
                        do {
                            return try await self.fetchStock(symbol: symbol)
                        } catch {
                            print("⚠️ Failed to fetch \(symbol): \(error.localizedDescription)")
                            return nil
                        }
                    }
                }
                
                for try await asset in group {
                    results.append(asset)
                }
                
                return results.compactMap { $0 }
            }
            
            allAssets.append(contentsOf: chunkAssets)
            
            // Small delay between batches (only if not the last chunk)
            if index < chunks.count - 1 {
                try? await Task.sleep(nanoseconds: 150_000_000) // 150ms
            }
        }
        
        return allAssets
    }
    
    /// Fetch single stock by symbol
    func fetchStock(symbol: String) async throws -> Asset {
        // Finnhub quote endpoint
        guard let url = URL(string: "\(baseURL)/quote?symbol=\(symbol.uppercased())&token=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30.0
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            let errorBody = String(data: data, encoding: .utf8) ?? "No error body"
            print("❌ Finnhub stock API error: Invalid response type - \(errorBody.prefix(200))")
            throw URLError(.badServerResponse)
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "No error body"
            print("❌ Finnhub stock API error: HTTP \(httpResponse.statusCode) - \(errorBody.prefix(200))")
            throw URLError(.badServerResponse)
        }
        
        // Parse Finnhub quote response
        struct FinnhubQuote: Codable {
            let c: Double?  // Current price
            let d: Double?  // Change
            let dp: Double? // Change percent
            let h: Double?  // High price of the day
            let l: Double?  // Low price of the day
            let o: Double?  // Open price of the day
            let pc: Double? // Previous close price
        }
        
        let quote = try JSONDecoder().decode(FinnhubQuote.self, from: data)
        
        guard let currentPrice = quote.c, currentPrice > 0 else {
            throw URLError(.badServerResponse)
        }
        
        let previousClose = quote.pc ?? currentPrice
        let change24h = quote.d ?? (currentPrice - previousClose)
        let changePercent24h = quote.dp ?? (previousClose > 0 ? (change24h / previousClose) * 100 : 0)
        
        let high = quote.h ?? currentPrice
        let low = quote.l ?? currentPrice
        let volatility = high > 0 ? ((high - low) / high) * 100 : 0
        
        // Use cached name (or symbol as fallback)
        let name = symbolNameCache[symbol.uppercased()] ?? symbol
        
        return Asset(
            id: symbol,
            symbol: symbol,
            name: name,
            type: .stock,
            currentPrice: currentPrice,
            priceChange24h: change24h,
            priceChangePercentage24h: changePercent24h,
            volatility: volatility,
            lastUpdated: Date()
        )
    }
    
    // MARK: - Crypto Prices
    
    /// Fetch cryptocurrency prices
    func fetchCrypto(symbol: String) async throws -> Asset {
        // Finnhub uses exchange format: BINANCE:BTCUSDT
        // For simplicity, try common exchanges
        let exchanges = ["BINANCE", "COINBASE"]
        let cryptoSymbol = symbol.uppercased() + "USDT"
        
        for exchange in exchanges {
            let exchangeSymbol = "\(exchange):\(cryptoSymbol)"
            
            if let asset = try? await fetchCryptoFromExchange(symbol: symbol, exchangeSymbol: exchangeSymbol) {
                return asset
            }
        }
        
        // If all exchanges fail, throw error
        throw URLError(.badServerResponse)
    }
    
    /// Fetch crypto from specific exchange
    private func fetchCryptoFromExchange(symbol: String, exchangeSymbol: String) async throws -> Asset {
        guard let url = URL(string: "\(baseURL)/quote?symbol=\(exchangeSymbol)&token=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30.0
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "No error body"
            print("❌ Finnhub crypto API error: HTTP \(httpResponse.statusCode) - \(errorBody.prefix(200))")
            throw URLError(.badServerResponse)
        }
        
        // Parse Finnhub quote response (same format as stocks)
        struct FinnhubQuote: Codable {
            let c: Double?  // Current price
            let d: Double?  // Change
            let dp: Double? // Change percent
            let h: Double?  // High price of the day
            let l: Double?  // Low price of the day
            let o: Double?  // Open price of the day
            let pc: Double? // Previous close price
        }
        
        let quote = try JSONDecoder().decode(FinnhubQuote.self, from: data)
        
        guard let currentPrice = quote.c, currentPrice > 0 else {
            throw URLError(.badServerResponse)
        }
        
        let previousClose = quote.pc ?? currentPrice
        let change24h = quote.d ?? (currentPrice - previousClose)
        let changePercent24h = quote.dp ?? (previousClose > 0 ? (change24h / previousClose) * 100 : 0)
        
        let high = quote.h ?? currentPrice
        let low = quote.l ?? currentPrice
        let volatility = high > 0 ? ((high - low) / high) * 100 : 0
        
        return Asset(
            id: symbol,
            symbol: symbol,
            name: symbol,
            type: .crypto,
            currentPrice: currentPrice,
            priceChange24h: change24h,
            priceChangePercentage24h: changePercent24h,
            volatility: volatility,
            lastUpdated: Date()
        )
    }
    
    /// Fetch top cryptocurrencies (parallel fetching)
    func fetchTopCryptos(limit: Int = 20) async throws -> [Asset] {
        // Popular 9 crypto symbols
        let cryptoSymbols = ["BTC", "ETH", "BNB", "SOL", "XRP", "ARB", "ADA", "POL", "ATOM"]
        
        let symbolsToFetch = Array(cryptoSymbols.prefix(limit))
        
        // Split into batches if needed (>50 symbols)
        let batchSize = 40
        let chunks = symbolsToFetch.chunked(into: batchSize)
        var allAssets: [Asset] = []
        
        for (index, chunk) in chunks.enumerated() {
            // Process each chunk in parallel
            let chunkAssets = try await withThrowingTaskGroup(of: Asset?.self) { group in
                var results: [Asset?] = []
                
                for symbol in chunk {
                    group.addTask {
                        do {
                            return try await self.fetchCrypto(symbol: symbol)
                        } catch {
                            print("⚠️ Failed to fetch crypto \(symbol): \(error.localizedDescription)")
                            return nil
                        }
                    }
                }
                
                for try await asset in group {
                    results.append(asset)
                }
                
                return results.compactMap { $0 }
            }
            
            allAssets.append(contentsOf: chunkAssets)
            
            // Small delay between batches (only if not the last chunk)
            if index < chunks.count - 1 {
                try? await Task.sleep(nanoseconds: 150_000_000) // 150ms
            }
        }
        
        return allAssets
    }
    
    /// Fetch 20 most popular stocks
    func fetchPopularStocks() async throws -> [Asset] {
        let popularSymbols = [
            "AAPL", "MSFT", "GOOGL", "AMZN", "NVDA", "META", "TSLA", "BRK.B", "V", "JNJ",
            "WMT", "JPM", "MA", "PG", "UNH", "HD", "DIS", "BAC", "ADBE", "NFLX"
        ]
        
        return try await fetchStocks(symbols: popularSymbols)
    }
    
    // MARK: - Batch Fetch (Optimized for API Limits)
    
    /// Fetch both cryptos and stocks in a single optimized batch operation
    /// This minimizes API calls by combining all requests into one parallel operation
    func fetchAllMarketPrices(cryptoLimit: Int = 15, stockLimit: Int = 20) async throws -> (cryptos: [Asset], stocks: [Asset]) {
        // Define all symbols to fetch
        let cryptoSymbols = ["BTC", "ETH", "BNB", "SOL", "XRP", "ARB", "ADA", "POL", "ATOM"]
        let stockSymbols = [
            "AAPL", "MSFT", "GOOGL", "AMZN", "NVDA", "META", "TSLA", "BRK.B", "V", "JNJ",
            "WMT", "JPM", "MA", "PG", "UNH", "HD", "DIS", "BAC", "ADBE", "NFLX"
        ]
        
        let cryptosToFetch = Array(cryptoSymbols.prefix(cryptoLimit))
        let stocksToFetch = Array(stockSymbols.prefix(stockLimit))
        
        // Fetch all in parallel as a single batch operation
        async let cryptoAssets = fetchCryptoBatch(symbols: cryptosToFetch)
        async let stockAssets = fetchStockBatch(symbols: stocksToFetch)
        
        // Wait for both to complete
        let (cryptos, stocks) = try await (cryptoAssets, stockAssets)
        
        return (cryptos, stocks)
    }
    
    /// Fetch multiple cryptos in parallel (internal batch method)
    private func fetchCryptoBatch(symbols: [String]) async throws -> [Asset] {
        guard !symbols.isEmpty else { return [] }
        
        return try await withThrowingTaskGroup(of: Asset?.self) { group in
            var results: [Asset?] = []
            
            for symbol in symbols {
                group.addTask {
                    do {
                        return try await self.fetchCrypto(symbol: symbol)
                    } catch {
                        print("⚠️ Failed to fetch crypto \(symbol): \(error.localizedDescription)")
                        return nil
                    }
                }
            }
            
            for try await asset in group {
                results.append(asset)
            }
            
            return results.compactMap { $0 }
        }
    }
    
    /// Fetch multiple stocks in parallel (internal batch method)
    private func fetchStockBatch(symbols: [String]) async throws -> [Asset] {
        guard !symbols.isEmpty else { return [] }
        
        // Lazy preload symbol names on first fetch if cache is empty
        if symbolNameCache.isEmpty {
            Task {
                await preloadSymbolNames()
            }
        }
        
        return try await withThrowingTaskGroup(of: Asset?.self) { group in
            var results: [Asset?] = []
            
            for symbol in symbols {
                group.addTask {
                    do {
                        return try await self.fetchStock(symbol: symbol)
                    } catch {
                        print("⚠️ Failed to fetch stock \(symbol): \(error.localizedDescription)")
                        return nil
                    }
                }
            }
            
            for try await asset in group {
                results.append(asset)
            }
            
            return results.compactMap { $0 }
        }
    }
}

// MARK: - Array Extension for Chunking

extension Array {
    /// Split array into chunks of specified size
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

