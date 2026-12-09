import SwiftUI

// MARK: - SearchView
//
// Lets the user pick a root note + scale/chord type and fetch results from the API.

struct SearchView: View {

    private let roots = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

    @State private var selectedRoot = "C"
    @State private var mode: SearchMode = .scale

    @State private var scaleNames: [String] = []
    @State private var chordNames: [String] = []
    @State private var selectedName = ""

    @State private var resultScale: Scale?
    @State private var resultChord: Chord?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var catalogError: String?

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

                    if availableNames.isEmpty {
                        if catalogError != nil {
                            Label("Couldn't load names", systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.orange)
                        } else {
                            ProgressView()
                        }
                    } else {
                        Picker(mode == .scale ? "Scale" : "Chord", selection: $selectedName) {
                            ForEach(availableNames, id: \.self) { name in
                                Text(name.replacingOccurrences(of: "_", with: " ").capitalized)
                                    .tag(name)
                            }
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
            .task {
                await loadCatalog()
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
                resultScale = try await GuitarTheoryService.shared.scale(root: selectedRoot, name: selectedName)
            } else {
                resultChord = try await GuitarTheoryService.shared.chord(root: selectedRoot, name: selectedName)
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

    private func loadCatalog() async {
        do {
            async let scales = GuitarTheoryService.shared.allScaleNames()
            async let chords = GuitarTheoryService.shared.allChordNames()
            let (s, c) = try await (scales, chords)
            scaleNames = s
            chordNames = c
            selectedName = availableNames.first ?? ""
        } catch {
            catalogError = error.localizedDescription
        }
    }
}
