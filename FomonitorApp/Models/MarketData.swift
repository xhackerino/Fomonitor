//
//  MarketData.swift
//  FomonitorApp

import Foundation

struct MarketData: Codable {
    let price: Double
    let change24h: Double
    let changePercentage24h: Double
    let high24h: Double?
    let low24h: Double?
    let volume24h: Double?
    
    var volatility: Double {
        guard let high = high24h, let low = low24h, high > 0 else { return 0 }
        return ((high - low) / high) * 100
    }
}

// CoinGecko API Response Models
struct CoinGeckoCoin: Codable {
    let id: String
    let symbol: String
    let name: String
    let currentPrice: Double
    let priceChange24h: Double
    let priceChangePercentage24h: Double
    let high24h: Double?
    let low24h: Double?
    let marketCap: Double?
    let totalVolume: Double?
    
    enum CodingKeys: String, CodingKey {
        case id, symbol, name
        case currentPrice = "current_price"
        case priceChange24h = "price_change_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case high24h = "high_24h"
        case low24h = "low_24h"
        case marketCap = "market_cap"
        case totalVolume = "total_volume"
    }
}

// Yahoo Finance API Response Models
struct YahooFinanceQuote: Codable {
    let symbol: String
    let regularMarketPrice: Double
    let regularMarketChange: Double
    let regularMarketChangePercent: Double
    let regularMarketDayHigh: Double?
    let regularMarketDayLow: Double?
    let regularMarketVolume: Double?
    
    enum CodingKeys: String, CodingKey {
        case symbol
        case regularMarketPrice = "regularMarketPrice"
        case regularMarketChange = "regularMarketChange"
        case regularMarketChangePercent = "regularMarketChangePercent"
        case regularMarketDayHigh = "regularMarketDayHigh"
        case regularMarketDayLow = "regularMarketDayLow"
        case regularMarketVolume = "regularMarketVolume"
    }
}

struct YahooFinanceResponse: Codable {
    let quoteResponse: QuoteResponse
    
    enum CodingKeys: String, CodingKey {
        case quoteResponse = "quoteResponse"
    }
}

struct QuoteResponse: Codable {
    let result: [YahooFinanceQuote]
}

