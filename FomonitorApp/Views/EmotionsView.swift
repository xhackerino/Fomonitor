//
//  EmotionsView.swift
//  FomonitorApp

import SwiftUI
import Charts
import CoreData

struct EmotionsView: View {
    @StateObject private var viewModel = EmotionsViewModel()
    @State private var selectedMood: Mood = .neutral
    @State private var notes: String = ""
    @State private var showingMoodLogger = false
    @State private var editingEntry: MoodEntryData?
    @State private var showingEditSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Optional Summary Header
                    if !viewModel.getMoodEntriesForLast7Days().isEmpty {
                        HStack {
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("This Week")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(averageMoodText)
                                    .font(.title3)
                                    .fontWeight(.semibold)
                            }
                            .padding(.horizontal)
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    
                    // Mood Logger Card
                    if showingMoodLogger {
                        MoodLogger(
                            selectedMood: $selectedMood,
                            notes: $notes
                        ) {
                            // Capture values before resetting
                            let moodToSave = selectedMood
                            let notesToSave = notes.isEmpty ? nil : notes
                            
                            Task {
                                await viewModel.add(
                                    mood: moodToSave,
                                    notes: notesToSave,
                                    marketVolatility: nil
                                )
                            }
                            
                            // Reset after capturing
                            notes = ""
                            selectedMood = .neutral
                            showingMoodLogger = false
                        }
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .top)).combined(with: .scale(scale: 0.95)))
                    } else {
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                showingMoodLogger = true
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                Text("Log Your Mood")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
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
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                    
                    // Mood Trend Chart
                    if !viewModel.moodEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Mood Trend")
                                .font(.title3)
                                .fontWeight(.bold)
                                
                                Text("Track your emotional patterns over time")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                            
                            Chart {
                                // Show all entries, sorted by date
                                ForEach(viewModel.moodEntries.sorted(by: { $0.timestamp < $1.timestamp })) { entry in
                                    AreaMark(
                                        x: .value("Date", entry.timestamp),
                                        y: .value("Mood", entry.mood.value)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.1)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .interpolationMethod(.catmullRom)
                                    
                                    LineMark(
                                        x: .value("Date", entry.timestamp),
                                        y: .value("Mood", entry.mood.value)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.blue, Color.purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .interpolationMethod(.catmullRom)
                                    .lineStyle(StrokeStyle(lineWidth: 3))
                                    
                                    PointMark(
                                        x: .value("Date", entry.timestamp),
                                        y: .value("Mood", entry.mood.value)
                                    )
                                    .foregroundStyle(Color.blue)
                                    .symbol {
                                        Circle()
                                            .strokeBorder(Color.white, lineWidth: 3)
                                            .background(Circle().fill(Color.blue))
                                            .frame(width: 12, height: 12)
                                    }
                                    .symbolSize(180)
                                }
                            }
                            .frame(height: 220)
                            .chartYScale(domain: 0...5)
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day)) { _ in
                                    AxisGridLine()
                                        .foregroundStyle(Color.secondary.opacity(0.2))
                                    AxisValueLabel(format: .dateTime.month().day())
                                        .foregroundStyle(Color.secondary)
                                }
                            }
                            .chartYAxis {
                                AxisMarks { _ in
                                    AxisGridLine()
                                        .foregroundStyle(Color.secondary.opacity(0.2))
                                    AxisValueLabel()
                                        .foregroundStyle(Color.secondary)
                                }
                            }
                            .chartPlotStyle { plotArea in
                                plotArea
                                    .background(Color.secondary.opacity(0.05))
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    
                    // Recent Mood Entries
                    if !viewModel.moodEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Recent Entries")
                                .font(.title3)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ForEach(viewModel.moodEntries.prefix(10)) { entry in
                                MoodEntryRow(
                                    entry: entry,
                                    onEdit: {
                                        editingEntry = entry
                                        showingEditSheet = true
                                    },
                                    onDelete: {
                                        Task {
                                            await viewModel.delete(entry: entry)
                                        }
                                    }
                                )
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                        .padding(.horizontal)
                        .animation(.easeInOut(duration: 0.25), value: viewModel.moodEntries.count)
                    } else {
                        VStack(spacing: 20) {
                            Text("😊")
                                .font(.system(size: 64))
                            
                            Text("No mood entries yet")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                            
                            Text("Start tracking your emotions to see patterns")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Emotions")
            .task {
                await viewModel.load()
            }
            .sheet(isPresented: $showingEditSheet) {
                if let entry = editingEntry {
                    EditMoodEntryView(
                        entry: entry,
                        onSave: { mood, notes in
                            let updatedEntry = MoodEntryData(
                                id: entry.id,
                                mood: mood,
                                timestamp: entry.timestamp,
                                notes: notes,
                                marketVolatility: entry.marketVolatility
                            )
                            Task {
                                await viewModel.update(entry: updatedEntry)
                            }
                            showingEditSheet = false
                            editingEntry = nil
                        },
                        onCancel: {
                            showingEditSheet = false
                            editingEntry = nil
                        }
                    )
                }
            }
        }
    }
    
    private var averageMoodText: String {
        let average = viewModel.getAverageMoodForLast7Days()
        let mood: Mood
        switch average {
        case 4.5...5.0:
            mood = .veryHappy
        case 3.5..<4.5:
            mood = .happy
        case 2.5..<3.5:
            mood = .neutral
        case 1.5..<2.5:
            mood = .anxious
        case 0.5..<1.5:
            mood = .stressed
        default:
            mood = .panicked
        }
        return "\(mood.rawValue) \(mood.description)"
    }
}

struct MoodEntryRow: View {
    let entry: MoodEntryData
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Left: Circle with emoji
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                
                Text(entry.mood.rawValue)
                    .font(.system(size: 36))
            }
            
            // Middle: Content
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.mood.description)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                if let notes = entry.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Text(entry.timestamp, format: .relative(presentation: .numeric))
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.12))
                    .cornerRadius(8)
            }
            
            Spacer()
            
            // Right: Menu button
            Menu {
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                }
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle.fill")
                    .font(.title3)
                    .foregroundColor(.secondary.opacity(0.6))
            }
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

#Preview {
    EmotionsView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
