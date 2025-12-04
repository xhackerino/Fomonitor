//
//  CoreDataMoodStore.swift
//  FomonitorApp

import Foundation
import CoreData

actor CoreDataMoodStore {
    private let persistentContainer: NSPersistentContainer
    private let context: NSManagedObjectContext
    
    init(persistentContainer: NSPersistentContainer) {
        self.persistentContainer = persistentContainer
        
        let backgroundContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        backgroundContext.persistentStoreCoordinator = persistentContainer.persistentStoreCoordinator
        backgroundContext.automaticallyMergesChangesFromParent = true
        backgroundContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        self.context = backgroundContext
    }
    
    func fetchEntries(limit: Int = 100) async throws -> [MoodEntryData] {
        return try await context.perform {
            let request: NSFetchRequest<MoodEntryEntity> = MoodEntryEntity.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \MoodEntryEntity.timestamp, ascending: false)]
            request.fetchLimit = limit
            
            let entities = try self.context.fetch(request)
            return entities.compactMap { $0.toDataModel() }
        }
    }
    
    func saveEntry(_ entry: MoodEntryData) async throws {
        try await context.perform {
            let entity = MoodEntryEntity(context: self.context)
            entity.id = entry.id
            entity.mood = entry.mood.rawValue
            entity.timestamp = entry.timestamp
            entity.notes = entry.notes
            entity.marketVolatility = entry.marketVolatility ?? 0
            
            if self.context.hasChanges {
                do {
                    try self.context.save()
                } catch {
                    throw MoodStoreError.failedToSave(error)
                }
            }
        }
    }
    
    func updateEntry(_ entry: MoodEntryData) async throws {
        try await context.perform {
            let request: NSFetchRequest<MoodEntryEntity> = MoodEntryEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", entry.id as CVarArg)
            request.fetchLimit = 1
            
            guard let entity = try self.context.fetch(request).first else {
                throw MoodStoreError.notFound
            }
            
            entity.mood = entry.mood.rawValue
            entity.timestamp = entry.timestamp
            entity.notes = entry.notes
            entity.marketVolatility = entry.marketVolatility ?? 0
            
            if self.context.hasChanges {
                do {
                    try self.context.save()
                } catch {
                    throw MoodStoreError.failedToSave(error)
                }
            }
        }
    }
    
    func deleteEntry(id: UUID) async throws {
        try await context.perform {
            let request: NSFetchRequest<MoodEntryEntity> = MoodEntryEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            guard let entity = try self.context.fetch(request).first else {
                throw MoodStoreError.notFound
            }
            
            self.context.delete(entity)
            
            if self.context.hasChanges {
                do {
                    try self.context.save()
                } catch {
                    throw MoodStoreError.failedToSave(error)
                }
            }
        }
    }
}

