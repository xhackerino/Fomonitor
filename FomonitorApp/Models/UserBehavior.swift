//
//  UserBehavior.swift
//  FomonitorApp

import Foundation

enum BehaviorType: String, Codable, CaseIterable {
    case marketViewOpened = "market_view_opened"
    case assetTapped = "asset_tapped"
    case priceCheck = "price_check"
}

struct UserBehaviorData {
    let id: UUID
    let type: BehaviorType
    let timestamp: Date
    let assetId: String?
    let volatility: Double
    let fomoIndex: Double?
    
    init(id: UUID = UUID(), type: BehaviorType, timestamp: Date = Date(), assetId: String? = nil, volatility: Double = 0, fomoIndex: Double? = nil) {
        self.id = id
        self.type = type
        self.timestamp = timestamp
        self.assetId = assetId
        self.volatility = volatility
        self.fomoIndex = fomoIndex
    }
}

