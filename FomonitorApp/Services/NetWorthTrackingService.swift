//
//  NetWorthTrackingService.swift
//  FomonitorApp

import Foundation
import CoreData

class NetWorthTrackingService {
    static let shared = NetWorthTrackingService()
    
    private let userDefaults = UserDefaults.standard
    private let lastSnapshotDateKey = "lastNetWorthSnapshotDate"
    
    private init() {}
    
    /// Save a net worth snapshot
    func saveNetWorthSnapshot(value: Double, context: NSManagedObjectContext) throws {
        let entity = NetWorthEntryEntity(context: context)
        entity.id = UUID()
        entity.timestamp = Date()
        entity.value = value
        
        try context.save()
        
        // Update last snapshot date
        userDefaults.set(Date(), forKey: lastSnapshotDateKey)
    }
    
    /// Fetch net worth history
    func fetchNetWorthHistory(context: NSManagedObjectContext, limit: Int = 100) -> [PortfolioNetWorthSnapshot] {
        let request: NSFetchRequest<NetWorthEntryEntity> = NetWorthEntryEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \NetWorthEntryEntity.timestamp, ascending: true)]
        request.fetchLimit = limit
        
        do {
            let entities = try context.fetch(request)
            return entities.map { entity in
                PortfolioNetWorthSnapshot(
                    id: entity.id ?? UUID(),
                    timestamp: entity.timestamp ?? Date(),
                    value: entity.value
                )
            }
        } catch {
            print("Error fetching net worth history: \(error)")
            return []
        }
    }
    
    /// Get net worth history for chart (last N days)
    func fetchNetWorthHistoryForChart(context: NSManagedObjectContext, days: Int = 30) -> [NetWorthChartData] {
        let cutoffDate = Date().addingTimeInterval(TimeInterval(-days * 24 * 3600))
        let request: NSFetchRequest<NetWorthEntryEntity> = NetWorthEntryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "timestamp >= %@", cutoffDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \NetWorthEntryEntity.timestamp, ascending: true)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { entity in
                NetWorthChartData(
                    date: entity.timestamp ?? Date(),
                    value: entity.value
                )
            }
        } catch {
            print("Error fetching net worth chart data: \(error)")
            return []
        }
    }
    
    /// Check if we should save a snapshot (e.g., daily)
    func shouldSaveSnapshot() -> Bool {
        guard let lastDate = userDefaults.object(forKey: lastSnapshotDateKey) as? Date else {
            return true // Never saved, should save
        }
        
        let calendar = Calendar.current
        return !calendar.isDateInToday(lastDate)
    }
    
    /// Get latest net worth value
    func getLatestNetWorth(context: NSManagedObjectContext) -> Double? {
        let request: NSFetchRequest<NetWorthEntryEntity> = NetWorthEntryEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \NetWorthEntryEntity.timestamp, ascending: false)]
        request.fetchLimit = 1
        
        do {
            if let entity = try context.fetch(request).first {
                return entity.value
            }
        } catch {
            print("Error fetching latest net worth: \(error)")
        }
        
        return nil
    }
}

