 import Foundation

// MARK: - FavoritesStore
//
// Persists favorited scales and chords using UserDefaults.

@Observable
final class FavoritesStore {

    static let shared = FavoritesStore()

    private let scalesKey = "favorites.scales"
    private let chordsKey = "favorites.chords"

    private(set) var scales: [Scale] = []
    private(set) var chords: [Chord] = []

    init() {
        load()
    }

    // MARK: - Scales

    func toggleFavorite(_ scale: Scale) {
        if isFavorite(scale) {
            scales.removeAll { $0.id == scale.id }
        } else {
            scales.append(scale)
        }
        save()
    }

    func isFavorite(_ scale: Scale) -> Bool {
        scales.contains { $0.id == scale.id }
    }

    // MARK: - Chords

    func toggleFavorite(_ chord: Chord) {
        if isFavorite(chord) {
            chords.removeAll { $0.id == chord.id }
        } else {
            chords.append(chord)
        }
        save()
    }

    func isFavorite(_ chord: Chord) -> Bool {
        chords.contains { $0.id == chord.id }
    }

    // MARK: - Persistence

    private func save() {
        let encoder = JSONEncoder()
        if let scaledData = try? encoder.encode(scales) {
            UserDefaults.standard.set(scaledData, forKey: scalesKey)
        }
        if let chordsData = try? encoder.encode(chords) {
            UserDefaults.standard.set(chordsData, forKey: chordsKey)
        }
    }

    private func load() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: scalesKey),
           let decoded = try? decoder.decode([Scale].self, from: data) {
            scales = decoded
        }
        if let data = UserDefaults.standard.data(forKey: chordsKey),
           let decoded = try? decoder.decode([Chord].self, from: data) {
            chords = decoded
        }
    }
}
