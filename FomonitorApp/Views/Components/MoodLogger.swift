//
//  MoodLogger.swift
//  FomonitorApp
//

import SwiftUI

struct MoodLogger: View {
    @Binding var selectedMood: Mood
    @Binding var notes: String
    let onSave: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("How are you feeling?")
                .font(.headline)
                .foregroundColor(.secondary)
            
            // Swipeable mood picker
            VStack(spacing: 0) {
                TabView(selection: $selectedMood) {
                    ForEach(Mood.allCases, id: \.self) { mood in
                        VStack(spacing: 12) {
                            Text(mood.rawValue)
                                .font(.system(size: 60))
                            
                            Text(mood.description)
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .tag(mood)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never)) // Hide default dots
                .frame(height: 120)
                .onChange(of: selectedMood) { oldValue, newValue in
                    // Haptic feedback when swiping
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                }
            }
            
            // Spacer between text and dots (first space)
            Spacer()
                .frame(height: 4)
            
            // Custom page indicator dots
            HStack(spacing: 6) {
                ForEach(Mood.allCases, id: \.self) { mood in
                    Circle()
                        .fill(selectedMood == mood ? Color.primary : Color.secondary.opacity(0.3))
                        .frame(width: 6, height: 6)
                }
            }
            .frame(height: 10)
            
            // Spacer between dots and emoji selector (same size as above)
            Spacer()
                .frame(height: 4)
            
            // Quick selection buttons below
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Mood.allCases, id: \.self) { mood in
                        Button(action: {
                            withAnimation {
                                selectedMood = mood
                            }
                        }) {
                            VStack(spacing: 6) {
                                Text(mood.rawValue)
                                    .font(.system(size: 32))
                                    .frame(width: 60, height: 60)
                                    .background(
                                        Group {
                                            if selectedMood == mood {
                                                LinearGradient(
                                                    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            } else {
                                                Color.gray.opacity(0.1)
                                            }
                                        }
                                    )
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                selectedMood == mood
                                                    ? LinearGradient(
                                                        colors: [Color.blue, Color.purple],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                    : LinearGradient(
                                                        colors: [Color.clear],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    ),
                                                lineWidth: 2.5
                                            )
                                    )
                                    .padding(2) // Ensure circle isn't cut off
                                
                                if selectedMood == mood {
                                    Text(mood.description)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.primary)
                                        .padding(.top, 2)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            }
            .frame(minHeight: 80) // Ensure enough space for circles and labels
            
            TextField("Optional notes...", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(3...6)
            
            Button(action: onSave) {
                Text("Save Mood")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.9), Color.purple.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 4)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

#Preview {
    MoodLogger(selectedMood: .constant(.neutral), notes: .constant("")) {
        print("Save")
    }
    .padding()
}
