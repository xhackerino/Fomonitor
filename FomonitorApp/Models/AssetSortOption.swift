//
//  AssetSortOption.swift
//  FomonitorApp

import Foundation

enum AssetSortOption: String, CaseIterable, Identifiable {
    case alphabet
    case price
    case priceChange
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .alphabet: return "Alphabet"
        case .price: return "Price"
        case .priceChange: return "Price Change"
        }
    }
}

enum SortDirection: String, CaseIterable, Identifiable {
    case ascending
    case descending
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .ascending: return "Asc"
        case .descending: return "Desc"
        }
    }
    
    var isAscending: Bool { self == .ascending }
}

