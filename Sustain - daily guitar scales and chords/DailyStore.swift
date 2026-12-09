import Foundation

// MARK: - DailyStore
//
// Picks a deterministic daily scale and chord based on the current calendar date.
// The same day always returns the same result, refreshing at midnight.

@Observable
final class DailyStore {

    static let shared = DailyStore()

    // All roots and common scale/chord names used for daily selection. All of these values can be used to call the api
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

    private(set) var scale: Scale?
    private(set) var chord: Chord?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    // The day this data was last fetched (used to detect midnight refresh)
    private var lastFetchedDay: Int = -1

    // MARK: - Public

    func loadIfNeeded() async {
        let today = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        guard today != lastFetchedDay else { return }
        await load(day: today)
    }

    func reload() async {
        let today = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        await load(day: today)
    }

    // MARK: - Private

    private func load(day: Int) async {
        isLoading = true
        errorMessage = nil

        // Use day as a seed to pick deterministic root + name
        let scaleRoot = roots[day % roots.count]
        let scaleName = scaleNames[(day / roots.count) % scaleNames.count]

        // Offset chord by half the catalog so it differs from the scale
        let chordOffset = day + roots.count / 2
        let chordRoot = roots[chordOffset % roots.count]
        let chordName = chordNames[(chordOffset / roots.count) % chordNames.count]

        do {
            async let fetchedScale = GuitarTheoryService.shared.scale(root: scaleRoot, mode: scaleName)
            async let fetchedChord = GuitarTheoryService.shared.chord(root: chordRoot, type: chordName)
            let (s, c) = try await (fetchedScale, fetchedChord)
            scale = s.asScale
            chord = c.asChord
            lastFetchedDay = day
        } catch {
            print("❌ DailyStore error: \(error)")
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
