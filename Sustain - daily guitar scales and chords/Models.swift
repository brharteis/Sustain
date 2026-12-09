import Foundation

// MARK: - Scale

struct Scale: Identifiable, Codable, Hashable {
    let id: String          // e.g. "C_major"
    let root: String        // e.g. "C"
    let name: String        // e.g. "Lydian"
    let displayName: String // e.g. "D# Lydian"
    let notes: [String]
    let intervals: [Int]    // semitone offsets, e.g. [0, 2, 4, 6, 7, 9, 11]
    let character: String   // e.g. "Dreamy, ethereal, floating quality"

    var displayTitle: String { displayName }

    init(root: String, name: String, displayName: String, notes: [String], intervals: [Int], character: String) {
        self.id          = "\(root)_\(name)".replacingOccurrences(of: " ", with: "_")
        self.root        = root
        self.name        = name
        self.displayName = displayName
        self.notes       = notes
        self.intervals   = intervals
        self.character   = character
    }
}

// MARK: - Chord

struct Chord: Identifiable, Codable, Hashable {
    let id: String          // e.g. "C_major"
    let root: String        // e.g. "A"
    let name: String        // e.g. "dim"
    let fullName: String    // e.g. "Adim"
    let notes: [String]
    let intervals: [Int]    // semitone offsets, e.g. [0, 3, 6]
    let formula: String     // e.g. "1 - ♭3 - ♭5"
    let shapes: [ChordShape]

    var displayTitle: String { fullName }

    init(root: String, name: String, fullName: String, notes: [String], intervals: [Int], formula: String, shapes: [ChordShape]) {
        self.id       = "\(root)_\(name)".replacingOccurrences(of: " ", with: "_")
        self.root     = root
        self.name     = name
        self.fullName = fullName
        self.notes    = notes
        self.intervals = intervals
        self.formula  = formula
        self.shapes   = shapes
    }
}

struct ChordShape: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let baseFret: Int
    let frets: [ChordFret]
    let barrePosition: Int?
    let difficulty: String
}

struct ChordFret: Codable, Hashable {
    let string: Int
    let fret: Int
    let note: String?
    let isRoot: Bool
}

// MARK: - API Response Wrappers

struct ScaleResponse: Decodable {
    let root: String
    let mode: String
    let displayName: String
    let notes: [String]
    let intervals: [Int]
    let character: String

    var asScale: Scale {
        Scale(root: root, name: mode, displayName: displayName, notes: notes, intervals: intervals, character: character)
    }
}

struct ChordResponse: Decodable {
    let root: String
    let type: String
    let fullName: String
    let notes: [String]
    let intervals: [Int]
    let formula: String
    let shapes: [ChordShape]

    var asChord: Chord {
        Chord(root: root, name: type, fullName: fullName, notes: notes, intervals: intervals, formula: formula, shapes: shapes)
    }
}
// MARK: - Catalog Types

struct ModeInfo: Decodable, Identifiable {
    let id: String
    let name: String
}

struct ChordTypeInfo: Decodable, Identifiable {
    let id: String
    let name: String
}

// MARK: - Key Response

struct KeyResponse: Decodable {
    let note: String
    let quality: String
    let chords: [String]
    let relativeKey: String?

    enum CodingKeys: String, CodingKey {
        case note, quality, chords
        case relativeKey = "relative_key"
    }
}

// MARK: - Circle of Fifths Response

struct CircleOfFifthsResponse: Decodable {
    let keys: [String]
}

// MARK: - Fretboard Responses

struct FretboardResponse: Decodable {
    let strings: [[String]]   // notes per string per fret
}

struct FretboardStringPosition: Decodable {
    let string: Int
    let fret: Int
    let note: String
    let isRoot: Bool
    let degree: Int
}

struct FretboardScaleResponse: Decodable {
    let root: String
    let mode: String
    let scale: [String]
    let positions: [FretboardStringPosition]
    let tuning: String
}

