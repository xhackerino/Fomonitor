//
//  PortfolioDetailView.swift
//  FomonitorApp

import SwiftUI
import Charts
import CoreData

struct PortfolioDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: PortfolioDetailViewModel
    
    init(asset: PortfolioAsset) {
        _viewModel = StateObject(wrappedValue: PortfolioDetailViewModel(asset: asset))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(viewModel.asset.symbol)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(formatCurrency(viewModel.asset.currentValue))
                            .font(.system(size: 32, weight: .bold))
                        
                        if viewModel.asset.costBasis > 0 {
                            HStack(spacing: 8) {
                                Image(systemName: viewModel.asset.profitLoss >= 0 ? "arrow.up" : "arrow.down")
                                Text(String(format: "%.2f%%", viewModel.asset.profitLossPercentage))
                            }
                            .font(.headline)
                            .foregroundColor(viewModel.asset.profitLoss >= 0 ?
                                           Color(red: 0.2, green: 0.7, blue: 0.4) :
                                           Color(red: 0.9, green: 0.4, blue: 0.3))
                        }
                    }
                    .padding()
                    
                    // Financial Stats
                    VStack(spacing: 16) {
                        StatRow(label: "Amount", value: formatAmount(viewModel.asset.amount))
                        StatRow(label: "Current Price", value: formatCurrency(viewModel.asset.currentPrice ?? 0))
                        if let buyPrice = viewModel.asset.averageBuyPrice {
                            StatRow(label: "Buy Price", value: formatCurrency(buyPrice))
                        }
                        StatRow(label: "Cost Basis", value: formatCurrency(viewModel.asset.costBasis))
                        StatRow(label: "Current Value", value: formatCurrency(viewModel.asset.currentValue))
                        StatRow(label: "P/L", value: formatCurrency(viewModel.asset.profitLoss))
                        StatRow(label: "Allocation", value: String(format: "%.1f%%", viewModel.asset.allocation))
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                    
                    // Emotional Analytics
                    if let analytics = viewModel.analytics {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Emotional Analytics")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                HStack {
                                    Text("Emotional Risk")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    EmotionalRiskBadge(level: analytics.emotionalRiskLevel)
                                }
                                
                                StatRow(label: "Check Frequency", value: String(format: "%.1f/day", analytics.checkFrequency))
                                StatRow(label: "Volatility", value: String(format: "%.2f%%", analytics.volatility))
                                StatRow(label: "Mood Correlation", value: String(format: "%.2f", analytics.moodCorrelation))
                                StatRow(label: "FOMO Exposure", value: String(format: "%.0f", analytics.fomoExposureScore))
                            }
                            .padding()
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(radius: 5)
                        .padding(.horizontal)
                    }
                    
                    // Price Chart
                    if !viewModel.priceHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("24h Price Movement")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart(viewModel.priceHistory) { point in
                                LineMark(
                                    x: .value("Time", point.time),
                                    y: .value("Price", point.price)
                                )
                                .foregroundStyle(Color.blue)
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
                    
                    // Behavior Chart
                    if !viewModel.behaviorHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Check Frequency")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart(viewModel.behaviorHistory) { point in
                                BarMark(
                                    x: .value("Date", point.date),
                                    y: .value("Checks", point.checkCount)
                                )
                                .foregroundStyle(Color.purple)
                            }
                            .frame(height: 200)
                            .padding()
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(radius: 5)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Asset Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadAnalytics(context: viewContext)
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "$%.2f", value)
        } else if value >= 1 {
            return String(format: "$%.2f", value)
        } else {
            return String(format: "$%.4f", value)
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
}

#Preview {
    PortfolioDetailView(asset: PortfolioAsset(
        symbol: "BTC",
        amount: 0.5,
        averageBuyPrice: 40000,
        currentPrice: 45000
    ))
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

