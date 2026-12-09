import Foundation

actor GuitarTheoryService {

    static let shared = GuitarTheoryService()

    private let baseURL = URL(string: "https://www.guitartheory.com/api/v1/")!
    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        session = URLSession(configuration: config)
    }

    func scale(root: String, mode: String) async throws -> ScaleResponse {
        let url = baseURL.appendingPathComponent("scales/\(root)/\(mode)")
        return try await fetch(url)
    }

    func chord(root: String, type: String) async throws -> ChordResponse {
        let url = baseURL.appendingPathComponent("chords/\(root)/\(type)")
        return try await fetch(url)
    }

    func fretboardScale(root: String, mode: String) async throws -> FretboardScaleResponse {
        let url = baseURL.appendingPathComponent("fretboard/scale/\(root)/\(mode)")
        return try await fetch(url)
    }

    private func fetch<T: Decodable>(_ url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        #if DEBUG
        print("GET \(url)")
        print("Response: \(String(data: data, encoding: .utf8) ?? "<unreadable>")")
        #endif
        return try JSONDecoder().decode(T.self, from: data)
    }
}
