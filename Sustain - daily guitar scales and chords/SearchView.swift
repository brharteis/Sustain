import SwiftUI

// MARK: - SearchView
//
// Lets the user pick a root note + scale/chord type and fetch results from the API.

struct SearchView: View {

    private let roots = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

    private let scaleNames = [
        "major", "minor", "pentatonic_major", "pentatonic_minor",
        "blues", "dorian", "phrygian", "lydian", "mixolydian", "locrian",
        "harmonic_minor", "melodic_minor"
    ]

    private let chordNames = [
        "major", "minor", "7", "maj7", "min7", "sus2", "sus4",
        "dim", "aug", "9", "add9", "6"
    ]

    @State private var selectedRoot = "C"
    @State private var mode: SearchMode = .scale
    @State private var selectedName = "major"

    @State private var resultScale: Scale?
    @State private var resultChord: Chord?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private var availableNames: [String] {
        mode == .scale ? scaleNames : chordNames
    }

    enum SearchMode: String, CaseIterable {
        case scale = "Scale"
        case chord = "Chord"
    }

    var body: some View {
        NavigationStack {
            Form {
                // Mode picker
                Section {
                    Picker("Type", selection: $mode) {
                        ForEach(SearchMode.allCases, id: \.self) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: mode) {
                        selectedName = availableNames.first ?? ""
                        clearResults()
                    }
                }

                // Root + name pickers
                Section("Parameters") {
                    Picker("Root Note", selection: $selectedRoot) {
                        ForEach(roots, id: \.self) { root in
                            Text(root).tag(root)
                        }
                    }

                    Picker(mode == .scale ? "Scale" : "Chord", selection: $selectedName) {
                        ForEach(availableNames, id: \.self) { name in
                            Text(name.replacingOccurrences(of: "_", with: " ").capitalized)
                                .tag(name)
                        }
                    }
                }

                // Search button
                Section {
                    Button {
                        Task { await search() }
                    } label: {
                        HStack {
                            Spacer()
                            if isLoading {
                                ProgressView()
                            } else {
                                Label("Search", systemImage: "magnifyingglass")
                                    .bold()
                            }
                            Spacer()
                        }
                    }
                    .disabled(isLoading || selectedName.isEmpty)
                }

                // Results
                if let error = errorMessage {
                    Section {
                        Label(error, systemImage: "exclamationmark.circle")
                            .foregroundStyle(.red)
                    }
                }

                if let scale = resultScale {
                    Section("Result") {
                        ScaleCardView(scale: scale)
                            .listRowInsets(.init())
                            .listRowBackground(Color.clear)
                    }
                }

                if let chord = resultChord {
                    Section("Result") {
                        ChordCardView(chord: chord)
                            .listRowInsets(.init())
                            .listRowBackground(Color.clear)
                    }
                }
            }
            .navigationTitle("Search")
            .onChange(of: mode) {
                selectedName = availableNames.first ?? ""
                clearResults()
            }
        }
    }

    // MARK: - Helpers

    private func search() async {
        isLoading = true
        errorMessage = nil
        clearResults()
        do {
            if mode == .scale {
                let response = try await GuitarTheoryService.shared.scale(root: selectedRoot, mode: selectedName)
                resultScale = response.asScale
            } else {
                let response = try await GuitarTheoryService.shared.chord(root: selectedRoot, type: selectedName)
                resultChord = response.asChord
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func clearResults() {
        resultScale = nil
        resultChord = nil
        errorMessage = nil
    }
}
