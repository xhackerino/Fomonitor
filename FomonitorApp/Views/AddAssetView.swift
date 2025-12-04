//
//  AddAssetView.swift
//  FomonitorApp
//

import SwiftUI
import CoreData

struct AddAssetView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddAssetViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section("Asset") {
                    TextField("Symbol (e.g., BTC, AAPL)", text: $viewModel.symbol)
                        .textInputAutocapitalization(.characters)
                        .onChange(of: viewModel.symbol) { oldValue, newValue in
                            Task {
                                await viewModel.searchAssets()
                            }
                        }
                    
                    if viewModel.isSearching {
                        HStack {
                            ProgressView()
                            Text("Searching...")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if !viewModel.searchResults.isEmpty {
                        ForEach(viewModel.searchResults) { asset in
                            Button(action: {
                                viewModel.selectAsset(asset)
                            }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(asset.name)
                                            .font(.headline)
                                            .foregroundColor(.primary)
                                        Text(asset.symbol)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if viewModel.selectedAsset?.id == asset.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.blue)
                                            .font(.title3)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    } else if !viewModel.symbol.isEmpty && !viewModel.isSearching {
                        Text("No results found")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    }
                }
                
                Section("Holdings") {
                    TextField("Amount", text: $viewModel.amount)
                        .keyboardType(.decimalPad)
                    
                    TextField("Buy Price (optional)", text: $viewModel.buyPrice)
                        .keyboardType(.decimalPad)
                }
                
                Section("Notes") {
                    TextField("Optional notes...", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Add Asset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        do {
                            try viewModel.saveAsset(context: viewContext)
                            // Save initial net worth snapshot
                            let netWorthService = NetWorthTrackingService.shared
                            // Calculate estimated value
                            if let amount = Double(viewModel.amount), let buyPrice = Double(viewModel.buyPrice) {
                                let estimatedValue = amount * buyPrice
                                try? netWorthService.saveNetWorthSnapshot(value: estimatedValue, context: viewContext)
                            }
                            dismiss()
                        } catch {
                            viewModel.errorMessage = error.localizedDescription
                        }
                    }
                    .disabled(viewModel.selectedAsset == nil || viewModel.amount.isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddAssetView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

