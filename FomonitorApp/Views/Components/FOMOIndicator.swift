//
//  FOMOIndicator.swift
//  FomonitorApp

import SwiftUI

struct FOMOIndicator: View {
    let fomoIndex: Double
    let size: CGFloat
    
    init(fomoIndex: Double, size: CGFloat = 120) {
        self.fomoIndex = fomoIndex
        self.size = size
    }
    
    var fomoLevel: (level: String, color: Color) {
        // Neutral color palette - avoid red/green triggers per product code
        // Calm blues and grays for reflective, non-judgmental tone
        switch fomoIndex {
        case 0..<30:
            return ("Low", Color.blue.opacity(0.6))
        case 30..<60:
            return ("Moderate", Color.gray.opacity(0.7))
        case 60...100:
            return ("High", Color.blue.opacity(0.9))
        default:
            return ("Unknown", Color.gray.opacity(0.5))
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                    .frame(width: size, height: size)
                
                Circle()
                    .trim(from: 0, to: CGFloat(fomoIndex / 100))
                    .stroke(fomoLevel.color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: size, height: size)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: fomoIndex)
                
                VStack(spacing: 4) {
                    Text("\(Int(fomoIndex))")
                        .font(.system(size: size * 0.3, weight: .bold))
                        .foregroundColor(.primary)
                    Text("FOMO")
                        .font(.system(size: size * 0.12, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Text(fomoLevel.level)
                .font(.headline)
                .foregroundColor(fomoLevel.color)
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        FOMOIndicator(fomoIndex: 25)
        FOMOIndicator(fomoIndex: 55)
        FOMOIndicator(fomoIndex: 85)
    }
    .padding()
}

