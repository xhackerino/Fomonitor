//
//  EmotionalRiskBadge.swift
//  FomonitorApp

import SwiftUI

struct EmotionalRiskBadge: View {
    let level: EmotionalRiskLevel
    
    var body: some View {
        Text(level.rawValue)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(levelColor)
            .cornerRadius(8)
    }
    
    private var levelColor: Color {
        switch level {
        case .low:
            return Color(red: 0.2, green: 0.7, blue: 0.4)
        case .medium:
            return Color(red: 0.9, green: 0.7, blue: 0.2)
        case .high:
            return Color(red: 0.9, green: 0.4, blue: 0.3)
        }
    }
}

#Preview {
    HStack {
        EmotionalRiskBadge(level: .low)
        EmotionalRiskBadge(level: .medium)
        EmotionalRiskBadge(level: .high)
    }
    .padding()
}

