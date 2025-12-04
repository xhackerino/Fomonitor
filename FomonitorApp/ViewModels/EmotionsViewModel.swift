//
//  EmotionsViewModel.swift
//  FomonitorApp

import Foundation
import SwiftUI
import Combine
import CoreData

@MainActor
class EmotionsViewModel: ObservableObject {
    @Published private(set) var moodEntries: [MoodEntryData] = []
    
    private let store: CoreDataMoodStore
    private let behaviorTracker = BehaviorTracker.shared
    
    init(persistentContainer: NSPersistentContainer = PersistenceController.shared.container) {
        self.store = CoreDataMoodStore(persistentContainer: persistentContainer)
    }
    
    func load() async {
        do {
            let entries = try await store.fetchEntries(limit: 100)
            moodEntries = entries
            sortEntries()
        } catch {
            print("❌ Error loading mood entries: \(error.localizedDescription)")
        }
    }
    
    func add(mood: Mood, notes: String? = nil, marketVolatility: Double? = nil) async {
        let entry = MoodEntryData(
            mood: mood,
            timestamp: Date(),
            notes: notes,
            marketVolatility: marketVolatility
        )
        
        do {
            try await store.saveEntry(entry)
            moodEntries.insert(entry, at: 0)
            if moodEntries.count > 100 {
                moodEntries = Array(moodEntries.prefix(100))
            }
            sortEntries()
        } catch {
            print("❌ Error saving mood entry: \(error.localizedDescription)")
        }
    }
    
    func update(entry: MoodEntryData) async {
        do {
            try await store.updateEntry(entry)
            if let index = moodEntries.firstIndex(where: { $0.id == entry.id }) {
                moodEntries[index] = entry
                sortEntries()
            }
        } catch {
            print("❌ Error updating mood entry: \(error.localizedDescription)")
        }
    }
    
    func delete(entry: MoodEntryData) async {
        do {
            try await store.deleteEntry(id: entry.id)
            moodEntries.removeAll { $0.id == entry.id }
        } catch {
            print("❌ Error deleting mood entry: \(error.localizedDescription)")
        }
    }
    
    private func sortEntries() {
        moodEntries.sort { $0.timestamp > $1.timestamp }
    }
    
    func getMoodEntriesForLast7Days() -> [MoodEntryData] {
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return moodEntries.filter { $0.timestamp >= sevenDaysAgo }
    }
    
    func getAverageMoodForLast7Days() -> Double {
        let recentEntries = getMoodEntriesForLast7Days()
        guard !recentEntries.isEmpty else { return 3.0 }
        let sum = recentEntries.reduce(0) { $0 + $1.mood.value }
        return Double(sum) / Double(recentEntries.count)
    }
}
