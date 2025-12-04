//
//  MarketView.swift
//  FomonitorApp

import SwiftUI
import CoreData

struct MarketView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = MarketViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Segmented Control - More modern
                Picker("", selection: $selectedTab) {
                    Text("Crypto").tag(0)
                    Text("Stocks").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 12)
                
                // Content - Always show, update as prices arrive
                ScrollView {
                    VStack(spacing: 16) {
                        // Header with sort
                            HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(selectedTab == 0 ? "Cryptocurrencies" : "Stocks")
                                    .font(.headline)
                                    .fontWeight(.medium)
                                
                                Text("Market overview")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                                
                                Spacer()
                                
                                // Sort Options
                                Menu {
                                    Picker("Sort By", selection: selectedTab == 0 ? $viewModel.cryptoSortOption : $viewModel.stockSortOption) {
                                        ForEach(AssetSortOption.allCases) { option in
                                            Text(option.displayName).tag(option)
                                        }
                                    }
                                    
                                    Picker("Direction", selection: selectedTab == 0 ? $viewModel.cryptoSortDirection : $viewModel.stockSortDirection) {
                                        ForEach(SortDirection.allCases) { direction in
                                            Text(direction.displayName).tag(direction)
                                        }
                                    }
                                } label: {
                                HStack(spacing: 6) {
                                        Image(systemName: "arrow.up.arrow.down")
                                        .font(.caption)
                                        Text(selectedTab == 0 ? viewModel.cryptoSortOption.displayName : viewModel.stockSortOption.displayName)
                                            .font(.caption)
                                    }
                                .foregroundColor(.blue)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                                }
                            }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        // Show error message if no data and error exists
                        if let error = viewModel.errorMessage, 
                           (selectedTab == 0 ? viewModel.sortedCryptoAssets.isEmpty : viewModel.sortedStockAssets.isEmpty) {
                            VStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                                Text(error)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                Button("Retry") {
                                    viewModel.refreshAssets(context: viewContext)
                                }
                                .buttonStyle(.borderedProminent)
                    }
                            .padding()
                        }
                        
                        // Assets List - Show immediately, update as data arrives
                        if selectedTab == 0 ? !viewModel.sortedCryptoAssets.isEmpty : !viewModel.sortedStockAssets.isEmpty {
                            ForEach(selectedTab == 0 ? viewModel.sortedCryptoAssets : viewModel.sortedStockAssets) { asset in
                                AssetRow(asset: asset) {
                                    viewModel.selectAsset(asset, context: viewContext)
                                }
                                .padding(.horizontal, 20)
                            }
                        } else if viewModel.errorMessage == nil {
                            // Show loading indicator only if no data and no error
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .refreshable {
                    // Pull-to-refresh functionality
                    await viewModel.refreshAssetsAsync(context: viewContext)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Markets")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $viewModel.selectedAsset) { asset in
                AssetDetailView(asset: asset)
            }
            .onAppear {
                // Start auto-refresh timer (runs every minute while view is visible)
                viewModel.startAutoRefresh(context: viewContext)
                // Only load on first appearance - check if assets are empty
                if viewModel.cryptoAssets.isEmpty && viewModel.stockAssets.isEmpty {
                    viewModel.loadAssets(context: viewContext)
                }
            }
            .onDisappear {
                // Stop timer when view disappears to avoid unnecessary API calls
                viewModel.stopAutoRefresh()
            }
        }
    }
}

#Preview {
    MarketView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}


