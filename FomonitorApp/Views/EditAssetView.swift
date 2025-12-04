//
//  EditAssetView.swift
//  FomonitorApp

import SwiftUI
import CoreData

struct EditAssetView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    let asset: PortfolioAsset
    let onSave: () -> Void
    
    @State private var amount: String
    @State private var buyPrice: String
    @State private var notes: String
    @State private var errorMessage: String?
    
    private let portfolioStorage = PortfolioStorageService.shared
    
    init(asset: PortfolioAsset, onSave: @escaping () -> Void) {
        self.asset = asset
        self.onSave = onSave
        _amount = State(initialValue: String(asset.amount))
        _buyPrice = State(initialValue: asset.averageBuyPrice != nil ? String(asset.averageBuyPrice!) : "")
        _notes = State(initialValue: asset.notes ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Asset") {
                    HStack {
                        Text("Symbol")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(asset.symbol)
                            .font(.headline)
                    }
                }
                
                Section("Holdings") {
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    TextField("Buy Price (optional)", text: $buyPrice)
                        .keyboardType(.decimalPad)
                }
                
                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Asset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveAsset()
                    }
                    .disabled(amount.isEmpty)
                }
            }
        }
    }
    
    private func saveAsset() {
        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = "Invalid amount"
            return
        }
        
        // Parse buy price - if empty or invalid, set to nil
        let buyPriceValue: Double?
        if buyPrice.isEmpty {
            buyPriceValue = nil
        } else if let price = Double(buyPrice), price > 0 {
            buyPriceValue = price
        } else {
            buyPriceValue = nil
        }
        
        // Create updated asset with new values
        let updatedAsset = PortfolioAsset(
            id: asset.id,
            symbol: asset.symbol,
            amount: amountValue,
            averageBuyPrice: buyPriceValue,
            notes: notes.isEmpty ? nil : notes,
            timestampAdded: asset.timestampAdded,
            currentPrice: asset.currentPrice
        )
        
        do {
            try portfolioStorage.updatePortfolioAsset(updatedAsset, context: viewContext)
            onSave()
            dismiss()
        } catch {
            errorMessage = "Failed to update asset: \(error.localizedDescription)"
        }
    }
}

#Preview {
    EditAssetView(
        asset: PortfolioAsset(
            symbol: "BTC",
            amount: 0.5,
            averageBuyPrice: 40000,
            notes: "Test notes"
        ),
        onSave: {}
    )
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

