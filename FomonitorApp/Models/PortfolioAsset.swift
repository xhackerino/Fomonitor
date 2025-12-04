//
//  PortfolioAsset.swift
//  FomonitorApp

import Foundation

/// Represents a user's portfolio holding
struct PortfolioAsset: Identifiable {
    let id: UUID
    let symbol: String
    var amount: Double
    var averageBuyPrice: Double?
    var notes: String?
    let timestampAdded: Date
    
    /// Current market price (fetched from API)
    var currentPrice: Double?
    
    /// Current value of the holding
    var currentValue: Double {
        guard let price = currentPrice else { return 0 }
        return amount * price
    }
    
    /// Total cost basis
    var costBasis: Double {
        guard let buyPrice = averageBuyPrice else { return 0 }
        return amount * buyPrice
    }
    
    /// Profit/Loss amount
    var profitLoss: Double {
        return currentValue - costBasis
    }
    
    /// Profit/Loss percentage
    var profitLossPercentage: Double {
        guard costBasis > 0 else { return 0 }
        return (profitLoss / costBasis) * 100
    }
    
    /// Allocation percentage (calculated externally based on total portfolio)
    var allocation: Double = 0
    
    init(id: UUID = UUID(), symbol: String, amount: Double, averageBuyPrice: Double? = nil, notes: String? = nil, timestampAdded: Date = Date(), currentPrice: Double? = nil) {
        self.id = id
        self.symbol = symbol
        self.amount = amount
        self.averageBuyPrice = averageBuyPrice
        self.notes = notes
        self.timestampAdded = timestampAdded
        self.currentPrice = currentPrice
    }
}

