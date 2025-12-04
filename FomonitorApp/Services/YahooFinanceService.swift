//
//  YahooFinanceService.swift
//  FomonitorApp

import Foundation

class YahooFinanceService {
    static let shared = YahooFinanceService()
    
    // Yahoo Finance v7 quote endpoint (supports multiple symbols in a single request)
    private let quoteURL = "https://query1.finance.yahoo.com/v7/finance/quote"
    private let session = URLSession.shared
    
    private init() {}
    
    /// Fetch stock prices for multiple symbols in a single request
    func fetchStocks(symbols: [String]) async throws -> [Asset] {
        guard !symbols.isEmpty else { return [] }
        
        // Yahoo Finance v7 quote API supports multiple symbols
        // URL encode the symbols to handle special characters
        let symbolsString = symbols.joined(separator: ",")
        guard let encodedSymbols = symbolsString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(quoteURL)?symbols=\(encodedSymbols)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30.0
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            
            guard httpResponse.statusCode == 200 else {
                print("❌ Yahoo Finance API error: HTTP \(httpResponse.statusCode)")
                throw URLError(.badServerResponse)
            }
            
            // Parse Yahoo Finance v7 quote response
            struct QuoteResponse: Codable {
                let quoteResponse: QuoteResult
                
                enum CodingKeys: String, CodingKey {
                    case quoteResponse = "quoteResponse"
                }
            }
            
            struct QuoteResult: Codable {
                let result: [QuoteData]
                let error: String?
            }
            
            struct QuoteData: Codable {
                let symbol: String
                let shortName: String?
                let longName: String?
                let regularMarketPrice: Double?
                let regularMarketPreviousClose: Double?
                let regularMarketDayHigh: Double?
                let regularMarketDayLow: Double?
                let regularMarketVolume: Int64?
                let regularMarketChange: Double?
                let regularMarketChangePercent: Double?
                
                enum CodingKeys: String, CodingKey {
                    case symbol
                    case shortName
                    case longName
                    case regularMarketPrice
                    case regularMarketPreviousClose
                    case regularMarketDayHigh
                    case regularMarketDayLow
                    case regularMarketVolume
                    case regularMarketChange
                    case regularMarketChangePercent
                }
            }
            
            let quoteResponse = try JSONDecoder().decode(QuoteResponse.self, from: data)
            
            // Check for API errors
            if let error = quoteResponse.quoteResponse.error {
                print("⚠️ Yahoo Finance API error: \(error)")
            }
            
            return quoteResponse.quoteResponse.result.compactMap { quote in
                // Skip invalid quotes (missing price data)
                guard let price = quote.regularMarketPrice, price > 0 else {
                    print("⚠️ Skipping \(quote.symbol): invalid price data")
                    return nil
                }
                
                let currentPrice = price
                let previousClose = quote.regularMarketPreviousClose ?? currentPrice
                let change24h = quote.regularMarketChange ?? (currentPrice - previousClose)
                let changePercent24h = quote.regularMarketChangePercent ?? (previousClose > 0 ? (change24h / previousClose) * 100 : 0)
                
                let high = quote.regularMarketDayHigh ?? currentPrice
                let low = quote.regularMarketDayLow ?? currentPrice
                let volatility = high > 0 ? ((high - low) / high) * 100 : 0
                
                let name = quote.longName ?? quote.shortName ?? quote.symbol
                
                return Asset(
                    id: quote.symbol,
                    symbol: quote.symbol,
                    name: name,
                    type: .stock,
                    currentPrice: currentPrice,
                    priceChange24h: change24h,
                    priceChangePercentage24h: changePercent24h,
                    volatility: volatility,
                    lastUpdated: Date()
                )
            }
        } catch let error as URLError {
            print("❌ Network error loading stocks: \(error.localizedDescription) (code: \(error.code.rawValue))")
            throw error
        } catch {
            print("❌ Error decoding Yahoo Finance response: \(error)")
            throw URLError(.badServerResponse)
        }
    }
    
    /// Fetch specific stock by symbol (single symbol)
    func fetchStock(symbol: String) async throws -> Asset {
        let assets = try await fetchStocks(symbols: [symbol])
        guard let asset = assets.first else {
            throw URLError(.badServerResponse)
        }
        return asset
    }
    
    /// Fetch 30 most popular stocks for beta testing
    func fetchPopularStocks() async throws -> [Asset] {
        // Top 30 most popular stocks by market cap
        // Split into batches to avoid URL length issues and rate limiting
        let popularSymbols = [
            "AAPL",   // Apple
            "MSFT",   // Microsoft
            "GOOGL",  // Alphabet (Google)
            "AMZN",   // Amazon
            "NVDA",   // NVIDIA
            "META",   // Meta (Facebook)
            "TSLA",   // Tesla
            "BRK.B",  // Berkshire Hathaway
            "V",      // Visa
            "JNJ",    // Johnson & Johnson
            "WMT",    // Walmart
            "JPM",    // JPMorgan Chase
            "MA",     // Mastercard
            "PG",     // Procter & Gamble
            "UNH",    // UnitedHealth
            "HD",     // Home Depot
            "DIS",    // Disney
            "BAC",    // Bank of America
            "ADBE",   // Adobe
            "NFLX",   // Netflix
            "CRM",    // Salesforce
            "VZ",     // Verizon
            "CMCSA",  // Comcast
            "PEP",    // PepsiCo
            "COST",   // Costco
            "AVGO",   // Broadcom
            "TMO",    // Thermo Fisher
            "ABBV",   // AbbVie
            "CSCO",   // Cisco
            "ACN"     // Accenture
        ]
        
        // Fetch in batches of 10 to avoid URL length and rate limit issues
        var allAssets: [Asset] = []
        let batchSize = 10
        
        for i in stride(from: 0, to: popularSymbols.count, by: batchSize) {
            let endIndex = min(i + batchSize, popularSymbols.count)
            let batch = Array(popularSymbols[i..<endIndex])
            
            do {
                let assets = try await fetchStocks(symbols: batch)
                allAssets.append(contentsOf: assets)
                print("✅ Loaded batch \(i/batchSize + 1): \(assets.count) stocks")
                
                // Small delay between batches to avoid rate limiting
                if endIndex < popularSymbols.count {
                    try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 second delay
                }
            } catch {
                print("⚠️ Error loading batch \(i/batchSize + 1): \(error.localizedDescription)")
                // Continue with next batch even if one fails
            }
        }
        
        return allAssets
    }
}

