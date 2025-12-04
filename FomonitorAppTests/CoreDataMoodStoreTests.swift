//
//  CoreDataMoodStoreTests.swift
//  FomonitorAppTests

import XCTest
import CoreData
@testable import FomonitorApp

@MainActor
final class CoreDataMoodStoreTests: XCTestCase {
    var store: CoreDataMoodStore!
    var persistentContainer: NSPersistentContainer!
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create in-memory persistent container for testing
        persistentContainer = NSPersistentContainer(name: "FomonitorApp")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]
        
        let expectation = expectation(description: "Load persistent store")
        persistentContainer.loadPersistentStores { _, error in
            if let error = error {
                XCTFail("Failed to load persistent store: \(error)")
            }
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 1.0)
        
        store = CoreDataMoodStore(persistentContainer: persistentContainer)
    }
    
    override func tearDown() async throws {
        store = nil
        persistentContainer = nil
        try await super.tearDown()
    }
    
    // MARK: - Save Entry Tests
    
    func testSaveEntry() async throws {
        let entry = MoodEntryData(
            mood: .happy,
            timestamp: Date(),
            notes: "Test note",
            marketVolatility: 5.0
        )
        
        try await store.saveEntry(entry)
        
        let fetched = try await store.fetchEntries(limit: 1)
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.id, entry.id)
        XCTAssertEqual(fetched.first?.mood, .happy)
        XCTAssertEqual(fetched.first?.notes, "Test note")
        XCTAssertEqual(fetched.first?.marketVolatility, 5.0)
    }
    
    func testSaveEntryWithoutNotes() async throws {
        let entry = MoodEntryData(
            mood: .neutral,
            timestamp: Date(),
            notes: nil,
            marketVolatility: nil
        )
        
        try await store.saveEntry(entry)
        
        let fetched = try await store.fetchEntries(limit: 1)
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.id, entry.id)
        XCTAssertNil(fetched.first?.notes)
        XCTAssertNil(fetched.first?.marketVolatility)
    }
    
    // MARK: - Fetch Entries Tests
    
    func testFetchEntries() async throws {
        // Save multiple entries
        let entry1 = MoodEntryData(mood: .happy, timestamp: Date().addingTimeInterval(-100))
        let entry2 = MoodEntryData(mood: .anxious, timestamp: Date().addingTimeInterval(-50))
        let entry3 = MoodEntryData(mood: .neutral, timestamp: Date())
        
        try await store.saveEntry(entry1)
        try await store.saveEntry(entry2)
        try await store.saveEntry(entry3)
        
        let fetched = try await store.fetchEntries(limit: 10)
        XCTAssertEqual(fetched.count, 3)
        
        // Verify sort order (most recent first)
        XCTAssertEqual(fetched[0].id, entry3.id)
        XCTAssertEqual(fetched[1].id, entry2.id)
        XCTAssertEqual(fetched[2].id, entry1.id)
    }
    
    func testFetchEntriesWithLimit() async throws {
        // Save more than limit
        for i in 0..<15 {
            let entry = MoodEntryData(
                mood: .neutral,
                timestamp: Date().addingTimeInterval(-Double(i) * 60)
            )
            try await store.saveEntry(entry)
        }
        
        let fetched = try await store.fetchEntries(limit: 10)
        XCTAssertEqual(fetched.count, 10)
    }
    
    func testFetchEntriesEmpty() async throws {
        let fetched = try await store.fetchEntries()
        XCTAssertTrue(fetched.isEmpty)
    }
    
    // MARK: - Update Entry Tests
    
    func testUpdateEntry() async throws {
        let entry = MoodEntryData(
            mood: .happy,
            timestamp: Date(),
            notes: "Original note"
        )
        
        try await store.saveEntry(entry)
        
        let updated = MoodEntryData(
            id: entry.id,
            mood: .anxious,
            timestamp: entry.timestamp,
            notes: "Updated note",
            marketVolatility: 10.0
        )
        
        try await store.updateEntry(updated)
        
        let fetched = try await store.fetchEntries(limit: 1)
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.mood, .anxious)
        XCTAssertEqual(fetched.first?.notes, "Updated note")
        XCTAssertEqual(fetched.first?.marketVolatility, 10.0)
    }
    
    func testUpdateEntryNotFound() async throws {
        let entry = MoodEntryData(
            id: UUID(),
            mood: .happy,
            timestamp: Date()
        )
        
        do {
            try await store.updateEntry(entry)
            XCTFail("Should have thrown notFound error")
        } catch MoodStoreError.notFound {
            // Expected
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    // MARK: - Delete Entry Tests
    
    func testDeleteEntry() async throws {
        let entry = MoodEntryData(mood: .happy, timestamp: Date())
        
        try await store.saveEntry(entry)
        
        var fetched = try await store.fetchEntries()
        XCTAssertEqual(fetched.count, 1)
        
        try await store.deleteEntry(id: entry.id)
        
        fetched = try await store.fetchEntries()
        XCTAssertTrue(fetched.isEmpty)
    }
    
    func testDeleteEntryNotFound() async throws {
        let nonExistentId = UUID()
        
        do {
            try await store.deleteEntry(id: nonExistentId)
            XCTFail("Should have thrown notFound error")
        } catch MoodStoreError.notFound {
            // Expected
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    // MARK: - Mapping Tests
    
    func testMappingWithAllFields() async throws {
        let entry = MoodEntryData(
            mood: .veryHappy,
            timestamp: Date(),
            notes: "Great day!",
            marketVolatility: 15.5
        )
        
        try await store.saveEntry(entry)
        
        let fetched = try await store.fetchEntries(limit: 1)
        XCTAssertEqual(fetched.count, 1)
        let fetchedEntry = fetched.first!
        
        XCTAssertEqual(fetchedEntry.id, entry.id)
        XCTAssertEqual(fetchedEntry.mood, .veryHappy)
        XCTAssertEqual(fetchedEntry.notes, "Great day!")
        XCTAssertEqual(fetchedEntry.marketVolatility, 15.5)
    }
    
    func testMappingWithZeroVolatility() async throws {
        // When volatility is nil, it's stored as 0.0 and mapped back to nil
        let entry = MoodEntryData(
            mood: .neutral,
            timestamp: Date(),
            notes: nil,
            marketVolatility: nil
        )
        
        try await store.saveEntry(entry)
        
        let fetched = try await store.fetchEntries(limit: 1)
        XCTAssertEqual(fetched.count, 1)
        XCTAssertNil(fetched.first?.marketVolatility)
    }
    
    // MARK: - Sort Order Tests
    
    func testSortOrderDescending() async throws {
        let dates = [
            Date().addingTimeInterval(-300), // Oldest
            Date().addingTimeInterval(-200),
            Date().addingTimeInterval(-100),
            Date() // Newest
        ]
        
        for date in dates {
            let entry = MoodEntryData(mood: .neutral, timestamp: date)
            try await store.saveEntry(entry)
        }
        
        let fetched = try await store.fetchEntries(limit: 10)
        XCTAssertEqual(fetched.count, 4)
        
        // Verify descending order (newest first)
        for i in 0..<fetched.count - 1 {
            XCTAssertGreaterThanOrEqual(
                fetched[i].timestamp,
                fetched[i + 1].timestamp,
                "Entries should be sorted descending by timestamp"
            )
        }
    }
}

