//
//  BehaviorTracker.swift
//  FomonitorApp

import Foundation
import CoreData

class BehaviorTracker {
    static let shared = BehaviorTracker()
    
    private let userDefaults = UserDefaults.standard
    private let lastCheckKey = "lastMarketCheck"
    private let checksTodayKey = "checksToday"
    private let checkDateKey = "checkDate"
    private let cooldownModeKey = "cooldownMode"
    private let cooldownEndTimeKey = "cooldownEndTime"
    
    private init() {}
    
    // MARK: - Check Tracking
    
    func recordMarketViewOpened(volatility: Double = 0, context: NSManagedObjectContext) {
        let now = Date()
        userDefaults.set(now, forKey: lastCheckKey)
        
        // Update checks today
        let calendar = Calendar.current
        if let lastCheckDate = userDefaults.object(forKey: checkDateKey) as? Date,
           calendar.isDateInToday(lastCheckDate) {
            let checks = userDefaults.integer(forKey: checksTodayKey)
            userDefaults.set(checks + 1, forKey: checksTodayKey)
        } else {
            userDefaults.set(1, forKey: checksTodayKey)
            userDefaults.set(now, forKey: checkDateKey)
        }
        
        // Save to CoreData
        saveBehavior(type: .marketViewOpened, assetId: nil, volatility: volatility, context: context)
    }
    
    func recordAssetTapped(assetId: String, volatility: Double, context: NSManagedObjectContext) {
        saveBehavior(type: .assetTapped, assetId: assetId, volatility: volatility, context: context)
    }
    
    func recordPriceCheck(assetId: String?, volatility: Double, context: NSManagedObjectContext) {
        saveBehavior(type: .priceCheck, assetId: assetId, volatility: volatility, context: context)
    }
    
    private func saveBehavior(type: BehaviorType, assetId: String?, volatility: Double, context: NSManagedObjectContext) {
        context.perform {
            let behavior = UserBehaviorEntity(context: context)
            behavior.id = UUID()
            behavior.type = type.rawValue
            behavior.timestamp = Date()
            behavior.assetId = assetId
            behavior.volatility = volatility
            
            do {
                try context.save()
            } catch {
                print("Error saving behavior: \(error)")
            }
        }
    }
    
    // MARK: - Statistics
    
    func getLastCheckDate() -> Date? {
        return userDefaults.object(forKey: lastCheckKey) as? Date
    }
    
    func getChecksToday() -> Int {
        let calendar = Calendar.current
        if let lastCheckDate = userDefaults.object(forKey: checkDateKey) as? Date,
           calendar.isDateInToday(lastCheckDate) {
            return userDefaults.integer(forKey: checksTodayKey)
        }
        return 0
    }
    
    func getBehaviors(from context: NSManagedObjectContext, withinHours: Double = 24) -> [UserBehaviorData] {
        let request: NSFetchRequest<UserBehaviorEntity> = UserBehaviorEntity.fetchRequest()
        let cutoffDate = Date().addingTimeInterval(-withinHours * 3600)
        request.predicate = NSPredicate(format: "timestamp >= %@", cutoffDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \UserBehaviorEntity.timestamp, ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { entity in
                UserBehaviorData(
                    id: entity.id ?? UUID(),
                    type: BehaviorType(rawValue: entity.type ?? "price_check") ?? .priceCheck,
                    timestamp: entity.timestamp ?? Date(),
                    assetId: entity.assetId,
                    volatility: entity.volatility
                )
            }
        } catch {
            print("Error fetching behaviors: \(error)")
            return []
        }
    }
    
    // MARK: - Cooldown Mode
    
    func enableCooldownMode(durationMinutes: Int = 30) {
        let endTime = Date().addingTimeInterval(TimeInterval(durationMinutes * 60))
        userDefaults.set(true, forKey: cooldownModeKey)
        userDefaults.set(endTime, forKey: cooldownEndTimeKey)
    }
    
    func disableCooldownMode() {
        userDefaults.set(false, forKey: cooldownModeKey)
        userDefaults.removeObject(forKey: cooldownEndTimeKey)
    }
    
    func isCooldownModeActive() -> Bool {
        guard userDefaults.bool(forKey: cooldownModeKey) else { return false }
        
        if let endTime = userDefaults.object(forKey: cooldownEndTimeKey) as? Date {
            if Date() >= endTime {
                disableCooldownMode()
                return false
            }
            return true
        }
        
        return false
    }
    
    func getCooldownTimeRemaining() -> TimeInterval? {
        guard isCooldownModeActive(),
              let endTime = userDefaults.object(forKey: cooldownEndTimeKey) as? Date else {
            return nil
        }
        return max(0, endTime.timeIntervalSinceNow)
    }
}

