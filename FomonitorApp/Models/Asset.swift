//
//  Asset.swift
//  FomonitorApp

import Foundation

enum AssetType: String, Codable {
    case crypto
    case stock
}

struct Asset: Identifiable, Codable {
    let id: String
    let symbol: String
    let name: String
    let type: AssetType
    var currentPrice: Double
    var priceChange24h: Double
    var priceChangePercentage24h: Double
    var volatility: Double
    var lastUpdated: Date
    
    init(id: String, symbol: String, name: String, type: AssetType, currentPrice: Double, priceChange24h: Double = 0, priceChangePercentage24h: Double = 0, volatility: Double = 0, lastUpdated: Date = Date()) {
        self.id = id
        self.symbol = symbol
        self.name = name
        self.type = type
        self.currentPrice = currentPrice
        self.priceChange24h = priceChange24h
        self.priceChangePercentage24h = priceChangePercentage24h
        self.volatility = volatility
        self.lastUpdated = lastUpdated
    }
}

/// Price point for charting
struct PricePoint: Identifiable {
    let id = UUID()
    let time: Date
    let price: Double
}

