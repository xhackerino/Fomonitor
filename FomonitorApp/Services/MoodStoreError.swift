//
//  MoodStoreError.swift
//  FomonitorApp

import Foundation

enum MoodStoreError: Error, LocalizedError, Equatable {
    case notFound
    case failedToSave(Error)
    case invalidData
    
    static func == (lhs: MoodStoreError, rhs: MoodStoreError) -> Bool {
        switch (lhs, rhs) {
        case (.notFound, .notFound): return true
        case (.invalidData, .invalidData): return true
        case (.failedToSave(let lhsError), .failedToSave(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription // Simple comparison for testability
        default: return false
        }
    }
    
    var errorDescription: String? {
        switch self {
        case .notFound: return "Mood entry not found."
        case .failedToSave(let error): return "Failed to save mood entry: \(error.localizedDescription)"
        case .invalidData: return "Invalid mood entry data."
        }
    }
}

