//
//  AssetDetailView.swift
//  FomonitorApp

import SwiftUI
import Charts

struct AssetDetailView: View {
    let asset: Asset
    @Environment(\.dismiss) private var dismiss
    @State private var priceHistory: [PricePoint] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(asset.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(asset.symbol)
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        Text(formatPrice(asset.currentPrice))
                            .font(.system(size: 36, weight: .bold))
                            .padding(.top, 8)
                        
                        HStack(spacing: 8) {
                            Image(systemName: asset.priceChangePercentage24h >= 0 ? "arrow.up" : "arrow.down")
                            Text(String(format: "%.2f%%", abs(asset.priceChangePercentage24h)))
                        }
                        .font(.headline)
                        .foregroundColor(asset.priceChangePercentage24h >= 0 ?
                                       Color(red: 0.2, green: 0.7, blue: 0.4) :
                                       Color(red: 0.9, green: 0.4, blue: 0.3))
                    }
                    .padding()
                    
                    // Chart
                    if !priceHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("24h Price Movement")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart(priceHistory) { point in
                                LineMark(
                                    x: .value("Time", point.time),
                                    y: .value("Price", point.price)
                                )
                                .foregroundStyle(Color.blue)
                                .interpolationMethod(.catmullRom)
                                
                                AreaMark(
                                    x: .value("Time", point.time),
                                    y: .value("Price", point.price)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.0)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .interpolationMethod(.catmullRom)
                            }
                            .frame(height: 200)
                            .padding()
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(radius: 5)
                        .padding(.horizontal)
                    }
                    
                    // Stats
                    VStack(spacing: 16) {
                        StatRow(label: "24h Change", value: formatPrice(asset.priceChange24h))
                        StatRow(label: "Volatility", value: String(format: "%.2f%%", asset.volatility))
                        StatRow(label: "Last Updated", value: formatDate(asset.lastUpdated))
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                generatePriceHistory()
            }
        }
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
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
    
    private func generatePriceHistory() {
        // Generate mock price history for demonstration
        // In production, you'd fetch this from the API
        var history: [PricePoint] = []
        let basePrice = asset.currentPrice
        let volatility = asset.volatility / 100
        
        for i in 0..<24 {
            let time = Date().addingTimeInterval(TimeInterval(-(23 - i) * 3600))
            let randomChange = Double.random(in: -volatility...volatility)
            let price = basePrice * (1 + randomChange)
            history.append(PricePoint(time: time, price: price))
        }
        
        priceHistory = history
    }
}

// PricePoint moved to Models/Asset.swift for shared access

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    AssetDetailView(asset: Asset(
        id: "bitcoin",
        symbol: "BTC",
        name: "Bitcoin",
        type: .crypto,
        currentPrice: 45000,
        priceChange24h: 1000,
        priceChangePercentage24h: 2.5,
        volatility: 8.5
    ))
}

