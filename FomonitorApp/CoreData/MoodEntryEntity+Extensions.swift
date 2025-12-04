//
//  MoodEntryEntity+Extensions.swift
//  FomonitorApp

import Foundation
import CoreData

extension MoodEntryEntity {
    func toDataModel() -> MoodEntryData? {
        guard let id = id,
              let moodString = mood,
              let mood = Mood(rawValue: moodString),
              let timestamp = timestamp else {
            return nil
        }
        
        // Treat marketVolatility == 0 as nil only if it's the default/unset value, not user-provided 0
        let volatility: Double? = (marketVolatility > 0 || (marketVolatility == 0 && notes != nil)) ? marketVolatility : nil
        
        return MoodEntryData(
            id: id,
            mood: mood,
            timestamp: timestamp,
            notes: notes,
            marketVolatility: volatility
        )
    }
}

