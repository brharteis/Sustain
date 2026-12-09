import SwiftUI

struct FavoritesView: View {
    @State private var favorites = FavoritesStore.shared
    @State private var selectedTab: FavTab = .scales

    enum FavTab: String, CaseIterable {
        case scales = "Scales"
        case chords = "Chords"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Category", selection: $selectedTab) {
                    ForEach(FavTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if selectedTab == .scales {
                    FavoriteScalesListView(scales: favorites.scales)
                } else {
                    FavoriteChordsListView(chords: favorites.chords)
                }
            }
            .navigationTitle("Favorites")
        }
    }
}

// MARK: - Scales List

private struct FavoriteScalesListView: View {
    let scales: [Scale]

    var body: some View {
        if scales.isEmpty {
            ContentUnavailableView(
                "No Favorite Scales",
                systemImage: "heart",
                description: Text("Tap the heart on any scale to save it here.")
            )
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(scales) { scale in
                        ScaleCardView(scale: scale)
                    }
                }
                .padding()
            }
        }
    }
}

// MARK: - Chords List

private struct FavoriteChordsListView: View {
    let chords: [Chord]

    var body: some View {
        if chords.isEmpty {
            ContentUnavailableView(
                "No Favorite Chords",
                systemImage: "heart",
                description: Text("Tap the heart on any chord to save it here.")
            )
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(chords) { chord in
                        ChordCardView(chord: chord)
                    }
                }
                .padding()
            }
        }
    }
}
