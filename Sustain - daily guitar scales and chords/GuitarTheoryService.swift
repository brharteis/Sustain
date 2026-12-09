import Foundation

// MARK: - GuitarTheoryService
//
// Wraps the guitartheory.com public API.
// Docs: https://www.guitartheory.com/how-to-use
//
// Scales & Modes
//   GET /modes                         → [ModeInfo]
//   GET /scales/{root}/{mode}          → ScaleResponse
//
// Chords
//   GET /chord-types                   → [ChordTypeInfo]
//   GET /chords/{root}/{type}          → ChordResponse
//
// Keys
//   GET /keys/{note}/{quality}         → KeyResponse
//   GET /circle-of-fifths              → CircleOfFifthsResponse
//
// Fretboard
//   GET /fretboard/notes               → FretboardResponse
//   GET /fretboard/scale/{root}/{mode} → FretboardScaleResponse

actor GuitarTheoryService {

    static let shared = GuitarTheoryService()

    private let baseURL = URL(string: "https://www.guitartheory.com/api/v1/")!
    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        session = URLSession(configuration: config)
    }

    // MARK: - Scales & Modes

    func scale(root: String, mode: String) async throws -> ScaleResponse {
        let url = baseURL.appendingPathComponent("scales/\(root)/\(mode)")
        return try await fetch(url)
    }

    func allModes() async throws -> [ModeInfo] {
        let url = baseURL.appendingPathComponent("modes")
        return try await fetch(url)
    }

    // MARK: - Chords

    func chord(root: String, type: String) async throws -> ChordResponse {
        let url = baseURL.appendingPathComponent("chords/\(root)/\(type)")
        return try await fetch(url)
    }

    func allChordTypes() async throws -> [ChordTypeInfo] {
        let url = baseURL.appendingPathComponent("chord-types")
        return try await fetch(url)
    }

    // MARK: - Keys

    func key(note: String, quality: String) async throws -> KeyResponse {
        let url = baseURL.appendingPathComponent("keys/\(note)/\(quality)")
        return try await fetch(url)
    }

    func circleOfFifths() async throws -> CircleOfFifthsResponse {
        let url = baseURL.appendingPathComponent("circle-of-fifths")
        return try await fetch(url)
    }

    // MARK: - Fretboard

    func fretboardNotes() async throws -> FretboardResponse {
        let url = baseURL.appendingPathComponent("fretboard/notes")
        return try await fetch(url)
    }

    func fretboardScale(root: String, mode: String) async throws -> FretboardScaleResponse {
        let url = baseURL.appendingPathComponent("fretboard/scale/\(root)/\(mode)")
        return try await fetch(url)
    }

    // MARK: - Private

    private func fetch<T: Decodable>(_ url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
