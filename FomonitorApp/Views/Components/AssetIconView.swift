//
//  AssetIconView.swift
//  FomonitorApp

import SwiftUI

struct AssetIconView: View {
    let symbol: String
    let type: AssetType
    
    var body: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: 50, height: 50)
            
            Text(iconText)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(foregroundColor)
        }
    }
    
    private var iconText: String {
        // Use first letter(s) of symbol for logo
        if symbol.count <= 2 {
            return symbol
        } else {
            return String(symbol.prefix(2))
        }
    }
    
    private var backgroundColor: Color {
        // Different colors for different asset types
        switch type {
        case .crypto:
            return Color.blue.opacity(0.1)
        case .stock:
            return Color.blue.opacity(0.1)
        }
    }
    
    private var foregroundColor: Color {
        switch type {
        case .crypto:
            return Color.blue.opacity(0.7)
        case .stock:
            return Color.blue.opacity(0.7)
        }
    }
}

#Preview {
    HStack {
        AssetIconView(symbol: "BTC", type: .crypto)
        AssetIconView(symbol: "AAPL", type: .stock)
        AssetIconView(symbol: "ETH", type: .crypto)
    }
    .padding()
}

