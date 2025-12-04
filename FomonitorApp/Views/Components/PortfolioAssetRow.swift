//
//  PortfolioAssetRow.swift
//  FomonitorApp

import SwiftUI

struct PortfolioAssetRow: View {
    let asset: PortfolioAsset
    let analytics: PortfolioAnalytics?
    let onTap: () -> Void
    let onEdit: (() -> Void)?
    let onDelete: (() -> Void)?
    
    init(asset: PortfolioAsset, analytics: PortfolioAnalytics?, onTap: @escaping () -> Void, onEdit: (() -> Void)? = nil, onDelete: (() -> Void)? = nil) {
        self.asset = asset
        self.analytics = analytics
        self.onTap = onTap
        self.onEdit = onEdit
        self.onDelete = onDelete
    }
    
    var profitLossColor: Color {
        // Neutral colors - avoid red/green triggers per product code
        if abs(asset.profitLoss) < 0.01 {
            return Color.gray.opacity(0.7)
        }
        return Color.blue.opacity(0.7)
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Asset Icon/Logo
                AssetIconView(symbol: asset.symbol, type: determineAssetType(symbol: asset.symbol))
                
                // Asset Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(asset.symbol)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(formatAmount(asset.amount)) @ \(formatPrice(asset.currentPrice ?? 0))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Value and P/L
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatPrice(asset.currentValue))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: asset.profitLoss >= 0 ? "arrow.up" : "arrow.down")
                            .font(.caption)
                        Text(String(format: "%.2f%%", asset.profitLossPercentage))
                            .font(.subheadline)
                    }
                    .foregroundColor(profitLossColor)
                }
                
                // Emotional Risk Badge
                if let analytics = analytics {
                    EmotionalRiskBadge(level: analytics.emotionalRiskLevel)
                }
                
                // Edit/Delete Menu
                if onEdit != nil || onDelete != nil {
                    Menu {
                        if let onEdit = onEdit {
                            Button(action: onEdit) {
                                Label("Edit", systemImage: "pencil")
                            }
                        }
                        if let onDelete = onDelete {
                            Button(role: .destructive, action: onDelete) {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatPrice(_ price: Double) -> String {
        if price >= 1000 {
            return String(format: "$%.2f", price)
        } else if price >= 1 {
            return String(format: "$%.2f", price)
        } else {
            return String(format: "$%.4f", price)
        }
    }
    
    private func formatAmount(_ amount: Double) -> String {
        if amount >= 1000 {
            return String(format: "%.2f", amount)
        } else if amount >= 1 {
            return String(format: "%.2f", amount)
        } else {
            return String(format: "%.4f", amount)
        }
    }
    
    private func determineAssetType(symbol: String) -> AssetType {
        // Common crypto symbols
        let cryptoSymbols = ["BTC", "ETH", "BNB", "ADA", "SOL", "XRP", "DOT", "DOGE", "MATIC", "AVAX", "LINK", "UNI", "ATOM", "ETC", "LTC", "BCH", "XLM", "ALGO", "VET", "ICP", "FIL", "TRX", "EOS", "AAVE", "MKR", "COMP", "SUSHI", "SNX", "YFI", "CRV"]
        return cryptoSymbols.contains(symbol.uppercased()) ? .crypto : .stock
    }
}

#Preview {
    VStack {
        PortfolioAssetRow(
            asset: PortfolioAsset(
                symbol: "BTC",
                amount: 0.5,
                averageBuyPrice: 40000,
                currentPrice: 45000
            ),
            analytics: PortfolioAnalytics(
                symbol: "BTC",
                checkFrequency: 5.0,
                volatility: 8.5,
                moodCorrelation: -0.2,
                emotionalRiskScore: 45.0,
                fomoExposureScore: 25.0
            ),
            onTap: {
            print("Tapped")
            },
            onEdit: {
                print("Edit")
            },
            onDelete: {
                print("Delete")
            }
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

