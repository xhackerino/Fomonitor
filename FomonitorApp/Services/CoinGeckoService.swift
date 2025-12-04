//
//  CoinGeckoService.swift
//  FomonitorApp

import Foundation

actor CoinGeckoService {
    static let shared = CoinGeckoService()
    
    private let baseURL = "https://api.coingecko.com/api/v3"
    private let session = URLSession.shared
    
    // Prevent rate-limit bans
    private var lastRequestTime: Date = .distantPast
    private let minDelay: TimeInterval = 1.0  // 1 request per second
    
    private init() {}
    
    private func throttle() async {
        let now = Date()
        let diff = now.timeIntervalSince(lastRequestTime)
        
        if diff < minDelay {
            try? await Task.sleep(nanoseconds: UInt64((minDelay - diff) * 1_000_000_000))
        }
        
        lastRequestTime = Date()
    }
    
    // MARK: Fetch top coins
    func fetchTopCryptos(limit: Int = 20) async throws -> [Asset] {
        await throttle()
        
        let perPage = min(limit, 250)
        let url = URL(string: "\(baseURL)/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=\(perPage)&page=1&sparkline=false")!
        
        let (data, response) = try await session.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let coins = try JSONDecoder().decode([SafeCoinGeckoCoin].self, from: data)
        
        return coins.map { coin in
            let volatility = (coin.high24h ?? 0) > 0
                ? ((coin.high24h! - (coin.low24h ?? 0)) / coin.high24h!) * 100
                : 0
            
            return Asset(
                id: coin.id,
                symbol: coin.symbol.uppercased(),
                name: coin.name,
                type: .crypto,
                currentPrice: coin.currentPrice ?? 0,
                priceChange24h: coin.priceChange24h ?? 0,
                priceChangePercentage24h: coin.priceChangePercentage24h ?? 0,
                volatility: volatility,
                lastUpdated: Date()
            )
        }
    }
    
    // MARK: Fetch single coin
    func fetchCrypto(id: String) async throws -> Asset {
        await throttle()
        
        let url = URL(string: "\(baseURL)/coins/\(id)?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=false")!
        
        let (data, response) = try await session.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let detail = try JSONDecoder().decode(SafeCoinDetail.self, from: data)
        
        let price = detail.marketData.currentPrice["usd"] ?? 0
        let high = detail.marketData.high24h["usd"] ?? 0
        let low = detail.marketData.low24h["usd"] ?? 0
        
        let volatility = high > 0 ? ((high - low) / high) * 100 : 0
        
        return Asset(
            id: detail.id,
            symbol: detail.symbol.uppercased(),
            name: detail.name,
            type: .crypto,
            currentPrice: price,
            priceChange24h: detail.marketData.priceChange24h ?? 0,
            priceChangePercentage24h: detail.marketData.priceChangePercentage24h ?? 0,
            volatility: volatility,
            lastUpdated: Date()
        )
    }
}

// MARK: Safe models that won't crash on null values
struct SafeCoinGeckoCoin: Codable {
    let id: String
    let symbol: String
    let name: String
    let currentPrice: Double?
    let priceChange24h: Double?
    let priceChangePercentage24h: Double?
    let high24h: Double?
    let low24h: Double?
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name
        case currentPrice = "current_price"
        case priceChange24h = "price_change_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case high24h = "high_24h"
        case low24h = "low_24h"
    }
}

struct SafeCoinDetail: Codable {
    let id: String
    let symbol: String
    let name: String
    let marketData: SafeMarketData
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name
        case marketData = "market_data"
    }
}

struct SafeMarketData: Codable {
    let currentPrice: [String: Double]
    let priceChange24h: Double?
    let priceChangePercentage24h: Double?
    let high24h: [String: Double]
    let low24h: [String: Double]
    
    enum CodingKeys: String, CodingKey {
        case currentPrice = "current_price"
        case priceChange24h = "price_change_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case high24h = "high_24h"
        case low24h = "low_24h"
    }
}

