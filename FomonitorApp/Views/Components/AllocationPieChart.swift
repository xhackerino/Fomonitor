//
//  AllocationPieChart.swift
//  FomonitorApp

import SwiftUI
import Charts

struct AllocationPieChart: View {
    let assets: [PortfolioAsset]
    
    var chartData: [AllocationData] {
        assets.map { asset in
            AllocationData(
                symbol: asset.symbol,
                value: asset.currentValue,
                allocation: asset.allocation
            )
        }
        .filter { $0.value > 0 }
        .sorted { $0.value > $1.value }
    }
    
    var body: some View {
        if chartData.isEmpty {
            VStack {
                Image(systemName: "chart.pie")
                    .font(.largeTitle)
                    .foregroundColor(.gray)
                Text("No portfolio data")
                    .foregroundColor(.secondary)
            }
            .frame(height: 200)
        } else {
            Chart(chartData, id: \.symbol) { item in
                SectorMark(
                    angle: .value("Allocation", item.allocation),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(by: .value("Symbol", item.symbol))
                .annotation(position: .overlay) {
                    if item.allocation > 5 {
                        Text(item.symbol)
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                }
            }
            .frame(height: 200)
            .chartLegend {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(chartData.prefix(5)) { item in
                        HStack {
                            Circle()
                                .fill(colorForSymbol(item.symbol))
                                .frame(width: 12, height: 12)
                            Text(item.symbol)
                                .font(.caption)
                            Spacer()
                            Text(String(format: "%.1f%%", item.allocation))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
    }
    
    private func colorForSymbol(_ symbol: String) -> Color {
        let colors: [Color] = [
            .blue, .green, .orange, .purple, .pink, .red, .yellow, .cyan, .mint, .indigo
        ]
        let index = abs(symbol.hashValue) % colors.count
        return colors[index]
    }
}

struct AllocationData: Identifiable {
    let id = UUID()
    let symbol: String
    let value: Double
    let allocation: Double
}

#Preview {
    AllocationPieChart(assets: [
        PortfolioAsset(symbol: "BTC", amount: 0.5, currentPrice: 45000),
        PortfolioAsset(symbol: "ETH", amount: 5, currentPrice: 3000),
        PortfolioAsset(symbol: "AAPL", amount: 10, currentPrice: 175)
    ])
    .padding()
}

