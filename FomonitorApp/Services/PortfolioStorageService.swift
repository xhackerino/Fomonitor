//
//  PortfolioStorageService.swift
//  FomonitorApp

import Foundation
import CoreData

class PortfolioStorageService {
    static let shared = PortfolioStorageService()
    
    private init() {}
    
    /// Save a portfolio asset to CoreData
    func savePortfolioAsset(_ asset: PortfolioAsset, context: NSManagedObjectContext) throws {
        let entity = PortfolioEntryEntity(context: context)
        entity.id = asset.id
        entity.symbol = asset.symbol
        entity.amount = asset.amount
        // Set buy price - use -1 as sentinel value to indicate "not set" since 0 could be a valid price
        if let buyPrice = asset.averageBuyPrice, buyPrice > 0 {
            entity.averageBuyPrice = buyPrice
        } else {
            entity.averageBuyPrice = -1 // Sentinel value to indicate not set
        }
        entity.notes = asset.notes
        entity.timestampAdded = asset.timestampAdded
        
        try context.save()
    }
    
    /// Fetch all portfolio assets from CoreData
    func fetchPortfolioAssets(context: NSManagedObjectContext) -> [PortfolioAsset] {
        let request: NSFetchRequest<PortfolioEntryEntity> = PortfolioEntryEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \PortfolioEntryEntity.timestampAdded, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { entity in
                // Check if averageBuyPrice was actually set (not sentinel -1)
                let buyPrice: Double? = entity.averageBuyPrice > 0 ? entity.averageBuyPrice : nil
                return PortfolioAsset(
                    id: entity.id ?? UUID(),
                    symbol: entity.symbol ?? "",
                    amount: entity.amount,
                    averageBuyPrice: buyPrice,
                    notes: entity.notes,
                    timestampAdded: entity.timestampAdded ?? Date()
                )
            }
        } catch {
            print("Error fetching portfolio assets: \(error)")
            return []
        }
    }
    
    /// Delete a portfolio asset
    func deletePortfolioAsset(id: UUID, context: NSManagedObjectContext) throws {
        let request: NSFetchRequest<PortfolioEntryEntity> = PortfolioEntryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        
        if let entity = try context.fetch(request).first {
            context.delete(entity)
            try context.save()
        }
    }
    
    /// Update a portfolio asset
    func updatePortfolioAsset(_ asset: PortfolioAsset, context: NSManagedObjectContext) throws {
        let request: NSFetchRequest<PortfolioEntryEntity> = PortfolioEntryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", asset.id as CVarArg)
        
        if let entity = try context.fetch(request).first {
            entity.symbol = asset.symbol
            entity.amount = asset.amount
            // Use -1 as sentinel value to indicate "not set" since 0 could be a valid price
            if let buyPrice = asset.averageBuyPrice, buyPrice > 0 {
                entity.averageBuyPrice = buyPrice
            } else {
                entity.averageBuyPrice = -1 // Sentinel value to indicate not set
            }
            entity.notes = asset.notes
            try context.save()
        }
    }
}

