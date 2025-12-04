//
//  PortfolioView.swift
//  FomonitorApp

import SwiftUI
import CoreData

struct PortfolioView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = PortfolioViewModel()
    @State private var showingAddAsset = false
    @State private var selectedAsset: PortfolioAsset?
    @State private var editingAsset: PortfolioAsset?
    @State private var showingEditAsset = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Net Worth Summary - More reflective and calm
                    if let summary = viewModel.summary {
                        VStack(spacing: 20) {
                            Text("Net Worth")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .tracking(0.5)
                            
                            Text(formatCurrency(summary.totalNetWorth))
                                .font(.system(size: 42, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            HStack(spacing: 32) {
                                VStack(spacing: 6) {
                                    Text("P/L")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(formatCurrency(summary.totalProfitLoss))
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                }
                                
                                Divider()
                                    .frame(height: 30)
                                
                                VStack(spacing: 6) {
                                    Text("Portfolio FOMO")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(String(format: "%.0f", summary.portfolioFOMOIndex))
                                        .font(.headline)
                                        .foregroundColor(fomoColor(summary.portfolioFOMOIndex))
                                }
                            }
                            .padding(.top, 8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 24)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                        )
                    }
                    
                    // Net Worth Chart - More explanatory
                    if !viewModel.netWorthHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Net Worth Trend")
                                    .font(.headline)
                                    .fontWeight(.medium)
                                
                                Text("Track your portfolio value over time")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                            
                            // Time Period Selector
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(ChartTimePeriod.allCases, id: \.self) { period in
                                        Button(action: {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                            viewModel.selectedTimePeriod = period
                                            }
                                        }) {
                                            Text(period.rawValue)
                                                .font(.subheadline)
                                                .fontWeight(viewModel.selectedTimePeriod == period ? .semibold : .regular)
                                                .foregroundColor(viewModel.selectedTimePeriod == period ? .white : .primary)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(
                                                    viewModel.selectedTimePeriod == period 
                                                        ? Color.blue.opacity(0.8) 
                                                        : Color(.systemGray5)
                                                )
                                                .cornerRadius(10)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                            
                            NetWorthChart(data: viewModel.netWorthHistory, selectedPeriod: $viewModel.selectedTimePeriod)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 20)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                        )
                    }
                    
                    // Top Movers (from user's portfolio) - More reflective
                    if !viewModel.portfolioAssets.isEmpty {
                        let topMovers = viewModel.getTopMovers()
                        if !topMovers.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Today's Activity")
                                    .font(.headline)
                                        .fontWeight(.medium)
                                    
                                    Text("Assets with notable price movements")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 20)
                                
                                ForEach(topMovers.prefix(5)) { asset in
                                    PortfolioAssetRow(
                                        asset: asset,
                                        analytics: viewModel.analytics[asset.symbol],
                                        onTap: {
                                        selectedAsset = asset
                                        },
                                        onEdit: {
                                            editingAsset = asset
                                            showingEditAsset = true
                                        },
                                        onDelete: {
                                            viewModel.deleteAsset(asset, context: viewContext)
                                        }
                                    )
                                    .padding(.horizontal, 20)
                                }
                            }
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                            )
                        }
                    }
                    
                    // Allocation Chart
                    if !viewModel.portfolioAssets.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                            Text("Portfolio Allocation")
                                .font(.headline)
                                    .fontWeight(.medium)
                                
                                Text("See how your assets are distributed")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                            
                            AllocationPieChart(assets: viewModel.portfolioAssets)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 20)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                        )
                    }
                    
                    // Holdings List
                    if !viewModel.portfolioAssets.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Your Holdings")
                                .font(.headline)
                                    .fontWeight(.medium)
                                
                                Text("All assets in your portfolio")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 20)
                            
                            ForEach(viewModel.portfolioAssets) { asset in
                                PortfolioAssetRow(
                                    asset: asset,
                                    analytics: viewModel.analytics[asset.symbol],
                                    onTap: {
                                    selectedAsset = asset
                                    },
                                    onEdit: {
                                        editingAsset = asset
                                        showingEditAsset = true
                                    },
                                    onDelete: {
                                        viewModel.deleteAsset(asset, context: viewContext)
                                    }
                                )
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                        )
                    } else {
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: 80, height: 80)
                                
                            Image(systemName: "briefcase")
                                    .font(.system(size: 36))
                                    .foregroundColor(Color.blue.opacity(0.6))
                            }
                            
                            VStack(spacing: 8) {
                            Text("No portfolio assets yet")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("Start tracking your investments to gain insights into your behavior patterns")
                                    .font(.subheadline)
                                .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    }
                }
                .padding(.vertical, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Portfolio")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddAsset = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        Task {
                            await viewModel.refresh(context: viewContext)
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .sheet(isPresented: $showingAddAsset) {
                AddAssetView()
            }
            .sheet(isPresented: $showingEditAsset) {
                if let asset = editingAsset {
                    EditAssetView(asset: asset) {
                        editingAsset = nil
                        Task {
                            await viewModel.loadPortfolio(context: viewContext)
                        }
                    }
                }
            }
            .sheet(item: $selectedAsset) { asset in
                PortfolioDetailView(asset: asset)
            }
            .task {
                await viewModel.loadPortfolio(context: viewContext)
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "$%.2fM", value / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "$%.2fK", value / 1_000)
        } else {
            return String(format: "$%.2f", value)
        }
    }
    
    private func fomoColor(_ index: Double) -> Color {
        // Neutral colors - avoid red/green triggers
        switch index {
        case 0..<30:
            return Color.blue.opacity(0.6)
        case 30..<60:
            return Color.gray.opacity(0.7)
        case 60...100:
            return Color.blue.opacity(0.9)
        default:
            return Color.gray.opacity(0.5)
        }
    }
}

#Preview {
    PortfolioView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

