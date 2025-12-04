//
//  MoodEntry.swift
//  FomonitorApp

import Foundation

enum Mood: String, CaseIterable, Codable {
    case veryHappy = "😄"
    case happy = "😊"
    case neutral = "😐"
    case anxious = "😰"
    case stressed = "😓"
    case panicked = "😱"
    
    var value: Int {
        switch self {
        case .veryHappy: return 5
        case .happy: return 4
        case .neutral: return 3
        case .anxious: return 2
        case .stressed: return 1
        case .panicked: return 0
        }
    }
    
    var description: String {
        switch self {
        case .veryHappy: return "Very Happy"
        case .happy: return "Happy"
        case .neutral: return "Neutral"
        case .anxious: return "Anxious"
        case .stressed: return "Stressed"
        case .panicked: return "Panicked"
        }
    }
}

struct MoodEntryData: Identifiable, Codable, Equatable {
    let id: UUID
    let mood: Mood
    let timestamp: Date
    let notes: String?
    let marketVolatility: Double?
    
    init(id: UUID = UUID(), mood: Mood, timestamp: Date = Date(), notes: String? = nil, marketVolatility: Double? = nil) {
        self.id = id
        self.mood = mood
        self.timestamp = timestamp
        self.notes = notes
        self.marketVolatility = marketVolatility
    }
}

