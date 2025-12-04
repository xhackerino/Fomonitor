//
//  EditMoodEntryView.swift
//  FomonitorApp

import SwiftUI

struct EditMoodEntryView: View {
    let entry: MoodEntryData
    @State private var selectedMood: Mood
    @State private var notes: String
    let onSave: (Mood, String?) -> Void
    let onCancel: () -> Void
    
    init(entry: MoodEntryData, onSave: @escaping (Mood, String?) -> Void, onCancel: @escaping () -> Void) {
        self.entry = entry
        self.onSave = onSave
        self.onCancel = onCancel
        _selectedMood = State(initialValue: entry.mood)
        _notes = State(initialValue: entry.notes ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Mood") {
                    // Swipeable mood picker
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
                    .tabViewStyle(.page)
                    .frame(height: 150)
                    
                    // Quick selection
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Mood.allCases, id: \.self) { mood in
                                Button(action: {
                                    withAnimation {
                                        selectedMood = mood
                                    }
                                }) {
                                    Text(mood.rawValue)
                                        .font(.system(size: 32))
                                        .frame(width: 50, height: 50)
                                        .background(selectedMood == mood ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(selectedMood == mood ? Color.blue : Color.clear, lineWidth: 2)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Mood Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave(selectedMood, notes.isEmpty ? nil : notes)
                    }
                }
            }
        }
    }
}

#Preview {
    EditMoodEntryView(
        entry: MoodEntryData(mood: .happy, notes: "Feeling good"),
        onSave: { _, _ in },
        onCancel: { }
    )
}

