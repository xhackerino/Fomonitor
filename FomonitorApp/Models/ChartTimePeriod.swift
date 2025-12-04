//
//  ChartTimePeriod.swift
//  FomonitorApp

import Foundation

enum ChartTimePeriod: String, CaseIterable {
    case oneHour = "1H"
    case oneDay = "1D"
    case oneMonth = "1M"
    case sixMonths = "6M"
    case ytd = "YTD"
    case oneYear = "1Y"
    case fiveYears = "5Y"
    case allTime = "All"
    
    var days: Int? {
        switch self {
        case .oneHour: return nil // Special handling
        case .oneDay: return 1
        case .oneMonth: return 30
        case .sixMonths: return 180
        case .ytd: return nil // Special handling
        case .oneYear: return 365
        case .fiveYears: return 1825
        case .allTime: return nil // All data
        }
    }
    
    var hours: Int? {
        switch self {
        case .oneHour: return 1
        default: return nil
        }
    }
    
    var startDate: Date? {
        switch self {
        case .oneHour:
            return Date().addingTimeInterval(-3600)
        case .oneDay:
            return Date().addingTimeInterval(-24 * 3600)
        case .oneMonth:
            return Calendar.current.date(byAdding: .month, value: -1, to: Date())
        case .sixMonths:
            return Calendar.current.date(byAdding: .month, value: -6, to: Date())
        case .ytd:
            return Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))
        case .oneYear:
            return Calendar.current.date(byAdding: .year, value: -1, to: Date())
        case .fiveYears:
            return Calendar.current.date(byAdding: .year, value: -5, to: Date())
        case .allTime:
            return nil
        }
    }
}

