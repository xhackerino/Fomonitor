//
//  AssetRow.swift
//  FomonitorApp

import SwiftUI

struct AssetRow: View {
    let asset: Asset
    let onTap: () -> Void
    
    var priceChangeColor: Color {
        // Neutral colors - avoid red/green triggers per product code
        // Use blue/gray palette for calm, reflective tone
        if abs(asset.priceChangePercentage24h) < 0.1 {
            return Color.gray.opacity(0.7)
        }
        return Color.blue.opacity(0.7)
    }
    
    var volatilityColor: Color {
        // Neutral colors for volatility indicator
        switch asset.volatility {
        case 0..<5:
            return Color.blue.opacity(0.5)
        case 5..<15:
            return Color.gray.opacity(0.6)
        default:
            return Color.blue.opacity(0.8)
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Asset Icon/Logo
                AssetIconView(symbol: asset.symbol, type: asset.type)
                
                // Asset Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(asset.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(asset.symbol)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Price Info
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatPrice(asset.currentPrice))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: asset.priceChangePercentage24h >= 0 ? "arrow.up" : "arrow.down")
                            .font(.caption)
                        Text(String(format: "%.2f%%", abs(asset.priceChangePercentage24h)))
                            .font(.subheadline)
                    }
                    .foregroundColor(priceChangeColor)
                }
                
                // Volatility Indicator
                Circle()
                    .fill(volatilityColor)
                    .frame(width: 8, height: 8)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
            )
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
}

#Preview {
    VStack {
        AssetRow(asset: Asset(
            id: "bitcoin",
            symbol: "BTC",
            name: "Bitcoin",
            type: .crypto,
            currentPrice: 45000,
            priceChangePercentage24h: 2.5,
            volatility: 8.5
        )) {
            print("Tapped")
        }
        
        AssetRow(asset: Asset(
            id: "aapl",
            symbol: "AAPL",
            name: "Apple Inc.",
            type: .stock,
            currentPrice: 175.50,
            priceChangePercentage24h: -1.2,
            volatility: 3.2
        )) {
            print("Tapped")
        }
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

