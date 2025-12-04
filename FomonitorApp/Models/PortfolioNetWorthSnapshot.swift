//
//  PortfolioNetWorthSnapshot.swift
//  FomonitorApp

import Foundation

/// Represents a snapshot of net worth at a point in time
struct PortfolioNetWorthSnapshot: Identifiable {
    let id: UUID
    let timestamp: Date
    let value: Double
    
    init(id: UUID = UUID(), timestamp: Date = Date(), value: Double) {
        self.id = id
        self.timestamp = timestamp
        self.value = value
    }
}

/// Helper for chart data
struct NetWorthChartData: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

