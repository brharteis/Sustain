import Foundation

// MARK: - Scale

struct Scale: Identifiable, Codable, Hashable {
    let id: String          // e.g. "C_major"
    let root: String        // e.g. "C"
    let name: String        // e.g. "Major"
    let notes: [String]
    let intervals: [String]

    // Computed display title
    var displayTitle: String { "\(root) \(name)" }

    // Stable synthetic id from root+name in case the API doesn't return one
    init(root: String, name: String, notes: [String], intervals: [String]) {
        self.id        = "\(root)_\(name)".replacingOccurrences(of: " ", with: "_")
        self.root      = root
        self.name      = name
        self.notes     = notes
        self.intervals = intervals
    }
}

// MARK: - Chord

struct Chord: Identifiable, Codable, Hashable {
    let id: String          // e.g. "C_major"
    let root: String        // e.g. "C"
    let name: String        // e.g. "Major"
    let notes: [String]
    let intervals: [String]
    let positions: [[Int]]  // fret positions per string (0 = open, -1 = muted)

    var displayTitle: String { "\(root) \(name)" }

    init(root: String, name: String, notes: [String], intervals: [String], positions: [[Int]] = []) {
        self.id        = "\(root)_\(name)".replacingOccurrences(of: " ", with: "_")
        self.root      = root
        self.name      = name
        self.notes     = notes
        self.intervals = intervals
        self.positions = positions
    }
}

// MARK: - API Response Wrappers

struct ScaleResponse: Decodable {
    let root: String
    let scale: String
    let notes: [String]
    let intervals: [String]

    var asScale: Scale {
        Scale(root: root, name: scale, notes: notes, intervals: intervals)
    }
}

struct ChordResponse: Decodable {
    let root: String
    let chord: String
    let notes: [String]
    let intervals: [String]
    let positions: [[Int]]?

    var asChord: Chord {
        Chord(root: root, name: chord, notes: notes, intervals: intervals, positions: positions ?? [])
    }
}
