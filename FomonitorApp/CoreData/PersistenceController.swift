//
//  PersistenceController.swift
//  FomonitorApp

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Add sample mood entries
        for i in 0..<7 {
            let moodEntry = MoodEntryEntity(context: viewContext)
            moodEntry.id = UUID()
            moodEntry.mood = Mood.allCases.randomElement()?.rawValue ?? "😐"
            moodEntry.timestamp = Calendar.current.date(byAdding: .day, value: -i, to: Date())
            moodEntry.marketVolatility = Double.random(in: 0...20)
        }
        
        // Add sample behavior entries
        for i in 0..<10 {
            let behavior = UserBehaviorEntity(context: viewContext)
            behavior.id = UUID()
            behavior.type = BehaviorType.allCases.randomElement()?.rawValue ?? "price_check"
            behavior.timestamp = Calendar.current.date(byAdding: .hour, value: -i, to: Date())
            behavior.volatility = Double.random(in: 0...20)
        }
        
        // Add sample portfolio entries
        let portfolioSymbols = ["BTC", "ETH", "AAPL", "GOOGL"]
        for symbol in portfolioSymbols {
            let entry = PortfolioEntryEntity(context: viewContext)
            entry.id = UUID()
            entry.symbol = symbol
            entry.amount = Double.random(in: 0.1...10)
            entry.averageBuyPrice = Double.random(in: 100...50000)
            entry.timestampAdded = Calendar.current.date(byAdding: .day, value: -Int.random(in: 0...30), to: Date())
        }
        
        // Add sample net worth entries
        for i in 0..<30 {
            let netWorth = NetWorthEntryEntity(context: viewContext)
            netWorth.id = UUID()
            netWorth.timestamp = Calendar.current.date(byAdding: .day, value: -i, to: Date())
            netWorth.value = Double.random(in: 10000...20000)
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "FomonitorApp")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}

