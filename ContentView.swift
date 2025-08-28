
import Charts
import Foundation
import SwiftUI

// MARK: - Mood Entry Model
struct MoodEntry: Identifiable, Codable {
    let id: UUID
    let mood: String
    let intensity: Int
    let date: Date
}

// MARK: - Mood Data ViewModel
class MoodData: ObservableObject {
    @Published var entries: [MoodEntry] = []

    func addEntry(mood: String, intensity: Int) {
        let newEntry = MoodEntry(id: UUID(), mood: mood, intensity: intensity, date: Date())
        entries.append(newEntry)
    }
}

// MARK: - Mood Logger View
struct MoodLoggerView: View {
    @State private var selectedMood = "🙂"
    @State private var intensity: Double = 5
    @StateObject private var moodData = MoodData()

    let moods = ["😃", "😐", "😢", "😡", "😨", "😴", "🥳"]

    var body: some View {
        NavigationView {
            VStack {
                Text("How do you feel?")
                    .font(.title2)

                HStack {
                    ForEach(moods, id: \.self) { mood in
                        Text(mood)
                            .font(.largeTitle)
                            .padding()
                            .onTapGesture {
                                selectedMood = mood
                            }
                            .background(
                                mood == selectedMood ? Color.gray.opacity(0.3) : Color.clear
                            )
                            .cornerRadius(10)
                    }
                }

                Text("Intensity: \(Int(intensity))")
                Slider(value: $intensity, in: 1...10, step: 1)

                Button("Save Mood") {
                    moodData.addEntry(mood: selectedMood, intensity: Int(intensity))
                }
                .padding()
                .buttonStyle(.borderedProminent)

                NavigationLink("See Mood Chart") {
                    MoodChartView(entries: moodData.entries)
                }
                .padding()
            }
            .padding()
        }
    }
}

// MARK: - Mood Chart View
struct MoodChartView: View {
    let entries: [MoodEntry]

    var body: some View {
        VStack {
            Text("Mood Intensity Over Time")
                .font(.headline)

            Chart(entries) { entry in
                LineMark(
                    x: .value("Date", entry.date),
                    y: .value("Intensity", entry.intensity)
                )
                .foregroundStyle(by: .value("Mood", entry.mood))
                .symbol(by: .value("Mood", entry.mood))
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .padding()
        }
    }
}

// MARK: - App Entry Point
@main
struct MoodTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            MoodLoggerView()
        }
    }
}
 