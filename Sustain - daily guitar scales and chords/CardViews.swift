import SwiftUI

// MARK: - ScaleCardView

struct ScaleCardView: View {
    let scale: Scale
    @State private var favorites = FavoritesStore.shared
    @State private var showFretboard = false
    @State private var fretboardScale: FretboardScaleResponse?
    @State private var fretboardError: String?
    @State private var loadingFretboard = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(scale.displayTitle)
                        .font(.title2.bold())
                    Text("Scale")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    favorites.toggleFavorite(scale)
                } label: {
                    Image(systemName: favorites.isFavorite(scale) ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundStyle(favorites.isFavorite(scale) ? .red : .secondary)
                }
                .buttonStyle(.plain)
            }

            Divider()

            // Notes row
            VStack(alignment: .leading, spacing: 4) {
                Text("Notes")
                    .font(.caption.uppercaseSmallCaps())
                    .foregroundStyle(.secondary)
                NoteChipsView(notes: scale.notes)
            }

            // Intervals row
            VStack(alignment: .leading, spacing: 4) {
                Text("Intervals")
                    .font(.caption.uppercaseSmallCaps())
                    .foregroundStyle(.secondary)
                NoteChipsView(notes: scale.intervals.map { "\($0)" }, color: .indigo)
            }

            // Character
            if !scale.character.isEmpty {
                Divider()
                Text(scale.character)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .italic()
            }

            // Fretboard toggle
            Divider()

            Button {
                if fretboardScale == nil && !loadingFretboard {
                    Task { await loadFretboard() }
                }
                withAnimation { showFretboard.toggle() }
            } label: {
                HStack {
                    Label("Fretboard", systemImage: "music.note.list")
                        .font(.subheadline.bold())
                    Spacer()
                    if loadingFretboard {
                        ProgressView()
                    } else {
                        Image(systemName: showFretboard ? "chevron.up" : "chevron.down")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)

            if showFretboard {
                if let error = fretboardError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                } else if let fb = fretboardScale {
                    FretboardView(fretboardScale: fb, scaleNotes: scale.notes)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func loadFretboard() async {
        loadingFretboard = true
        do {
            fretboardScale = try await GuitarTheoryService.shared.fretboardScale(root: scale.root, mode: scale.name)
        } catch {
            print("❌ Fretboard error: \(error)")
            fretboardError = error.localizedDescription
        }
        loadingFretboard = false
    }
}

// MARK: - ChordCardView

struct ChordCardView: View {
    let chord: Chord
    @State private var favorites = FavoritesStore.shared
    @State private var selectedShapeIndex = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(chord.displayTitle)
                        .font(.title2.bold())
                    Text("Chord")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    favorites.toggleFavorite(chord)
                } label: {
                    Image(systemName: favorites.isFavorite(chord) ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundStyle(favorites.isFavorite(chord) ? .red : .secondary)
                }
                .buttonStyle(.plain)
            }

            Divider()

            // Notes row
            VStack(alignment: .leading, spacing: 4) {
                Text("Notes")
                    .font(.caption.uppercaseSmallCaps())
                    .foregroundStyle(.secondary)
                NoteChipsView(notes: chord.notes)
            }

            // Formula row
            VStack(alignment: .leading, spacing: 4) {
                Text("Formula")
                    .font(.caption.uppercaseSmallCaps())
                    .foregroundStyle(.secondary)
                Text(chord.formula)
                    .font(.footnote.bold())
                    .foregroundStyle(.indigo)
            }

            // Chord shapes
            if !chord.shapes.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Shapes")
                        .font(.caption.uppercaseSmallCaps())
                        .foregroundStyle(.secondary)

                    if chord.shapes.count > 1 {
                        Picker("Shape", selection: $selectedShapeIndex) {
                            ForEach(chord.shapes.indices, id: \.self) { i in
                                Text(chord.shapes[i].name).tag(i)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    let shape = chord.shapes[selectedShapeIndex]
                    ChordDiagramView(shape: shape)

                    HStack {
                        Label(shape.difficulty.capitalized, systemImage: "speedometer")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("Base fret \(shape.baseFret)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - NoteChipsView

struct NoteChipsView: View {
    let notes: [String]
    var color: Color = .teal

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(notes, id: \.self) { note in
                    Text(note)
                        .font(.footnote.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(color.opacity(0.15), in: Capsule())
                        .foregroundStyle(color)
                }
            }
        }
    }
}

// MARK: - FretboardView
//
// Displays scale note positions across all 6 strings of the fretboard.
// Root notes are highlighted in teal, other scale notes in indigo.

struct FretboardView: View {
    let fretboardScale: FretboardScaleResponse
    let scaleNotes: [String]

    // Standard guitar tuning, low to high (string 6 → string 1)
    private let openStrings = ["E", "A", "D", "G", "B", "E"]
    private let fretSpacing: CGFloat = 36
    private let stringSpacing: CGFloat = 22
    private let visibleFrets = 12
    private let markerFrets = [3, 5, 7, 9, 12]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Canvas { context, size in
                let leftMargin: CGFloat = 16
                let topMargin: CGFloat = 12
                let stringCount = openStrings.count
                let bottomY = topMargin + CGFloat(stringCount - 1) * stringSpacing

                // Fret lines (vertical)
                for f in 0...visibleFrets {
                    let x = leftMargin + CGFloat(f) * fretSpacing
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: topMargin))
                    path.addLine(to: CGPoint(x: x, y: bottomY))
                    context.stroke(path, with: .color(.primary.opacity(0.2)), lineWidth: f == 0 ? 3 : 1)
                }

                // String lines (horizontal)
                for (stringIndex, _) in openStrings.enumerated() {
                    let y = topMargin + CGFloat(stringIndex) * stringSpacing
                    var path = Path()
                    path.move(to: CGPoint(x: leftMargin, y: y))
                    path.addLine(to: CGPoint(x: leftMargin + CGFloat(visibleFrets) * fretSpacing, y: y))
                    let thickness = 1.0 + Double(stringIndex) * 0.3
                    context.stroke(path, with: .color(.primary.opacity(0.4)), lineWidth: thickness)
                }

                // Fret number labels below strings
                for f in 1...visibleFrets {
                    let x = leftMargin + CGFloat(f) * fretSpacing - fretSpacing * 0.5
                    context.draw(
                        Text("\(f)").font(.system(size: 9)).foregroundStyle(.secondary),
                        at: CGPoint(x: x, y: bottomY + 12)
                    )
                }

                // Position marker dots at standard frets (3, 5, 7, 9, 12)
                for f in markerFrets where f <= visibleFrets {
                    let x = leftMargin + CGFloat(f) * fretSpacing - fretSpacing * 0.5
                    var marker = Path()
                    marker.addEllipse(in: CGRect(x: x - 3, y: bottomY + 22, width: 6, height: 6))
                    context.fill(marker, with: .color(.primary.opacity(0.3)))
                }

                // Scale note dots
                for position in fretboardScale.positions {
                    // API: string 1 = high e, string 6 = low E
                    // Draw string 6 at top (index 0), string 1 at bottom (index 5)
                    let stringIndex = stringCount - position.string
                    guard stringIndex >= 0 && stringIndex < stringCount else { continue }
                    guard position.fret >= 0 && position.fret <= visibleFrets else { continue }
                    let y = topMargin + CGFloat(stringIndex) * stringSpacing
                    let x = leftMargin + CGFloat(position.fret) * fretSpacing
                    let dotX = position.fret == 0 ? x + fretSpacing * 0.25 : x - fretSpacing * 0.5
                    var dot = Path()
                    dot.addEllipse(in: CGRect(x: dotX - 8, y: y - 8, width: 16, height: 16))
                    context.fill(dot, with: position.isRoot ? .color(.teal) : .color(.indigo))
                }
            }
            .frame(
                width: CGFloat(visibleFrets) * fretSpacing + 32,
                height: CGFloat(openStrings.count - 1) * stringSpacing + 40
            )
        }
    }
}
//
// Renders a guitar chord diagram from a ChordShape, which contains
// individual fret positions per string with note names.

struct ChordDiagramView: View {
    let shape: ChordShape

    private let fretCount = 4
    private let stringSpacing: CGFloat = 30
    private let fretSpacing: CGFloat = 26

    // Only show up to 6 strings
    private var frets: [ChordFret] {
        shape.frets.filter { $0.string <= 6 }
    }

    private var usedStrings: Set<Int> {
        Set(frets.map(\.string))
    }

    // Actual fret range to display
    private var startFret: Int {
        if shape.baseFret == 0 {
            return 1
        }
        return shape.baseFret
    }

    private var fretMap: [Int: ChordFret] {
        Dictionary(uniqueKeysWithValues: frets.map { ($0.string, $0) })
    }

    var body: some View {
        Canvas { context, size in
            let leftMargin: CGFloat = 24
            let topMargin: CGFloat = 28

            // Draw fret lines
            for f in 0...fretCount {
                let y = topMargin + CGFloat(f) * fretSpacing
                var path = Path()
                path.move(to: CGPoint(x: leftMargin, y: y))
                path.addLine(to: CGPoint(x: leftMargin + CGFloat(5) * stringSpacing, y: y))
                // Thicker nut only when starting at fret 1
                context.stroke(path, with: .foreground, lineWidth: (f == 0 && startFret == 1) ? 3 : 1)
            }

            // Draw string lines and markers
            for s in 1...6 {
                let x = leftMargin + CGFloat(s - 1) * stringSpacing

                var path = Path()
                path.move(to: CGPoint(x: x, y: topMargin))
                path.addLine(to: CGPoint(x: x, y: topMargin + CGFloat(fretCount) * fretSpacing))
                context.stroke(path, with: .foreground, lineWidth: 1.5)

                if let chordFret = fretMap[s] {
                    let fret = chordFret.fret
                    if fret == 0 {
                        // Open string — draw circle above nut
                        var circle = Path()
                        circle.addEllipse(in: CGRect(x: x - 6, y: topMargin - 18, width: 12, height: 12))
                        context.stroke(circle, with: .foreground, lineWidth: 1.5)
                    } else {
                        // Fretted note — position relative to startFret
                        let relFret = fret - startFret + 1
                        let y = topMargin + (CGFloat(relFret) - 0.5) * fretSpacing
                        var dot = Path()
                        dot.addEllipse(in: CGRect(x: x - 10, y: y - 10, width: 20, height: 20))
                        context.fill(dot, with: chordFret.isRoot ? .color(.teal) : .foreground)
                    }
                } else {
                    // Muted string
                    context.draw(
                        Text("✕").font(.caption2).foregroundStyle(.red),
                        at: CGPoint(x: x, y: topMargin - 14)
                    )
                }
            }

            // Fret number label if not starting at the nut
            if startFret > 1 {
                context.draw(
                    Text("\(startFret)fr").font(.caption2).foregroundStyle(.secondary),
                    at: CGPoint(x: leftMargin + CGFloat(6) * stringSpacing - 4, y: topMargin + fretSpacing * 0.5)
                )
            }

            // Barre indicator
            if let barre = shape.barrePosition {
                let relFret = barre - startFret + 1
                let y = topMargin + (CGFloat(relFret) - 0.5) * fretSpacing
                let minString = frets.filter { $0.fret == barre }.map(\.string).min() ?? 1
                let maxString = frets.filter { $0.fret == barre }.map(\.string).max() ?? 6
                let x1 = leftMargin + CGFloat(minString - 1) * stringSpacing
                let x2 = leftMargin + CGFloat(maxString - 1) * stringSpacing
                var barrePath = Path()
                barrePath.move(to: CGPoint(x: x1, y: y))
                barrePath.addLine(to: CGPoint(x: x2, y: y))
                context.stroke(barrePath, with: .color(.teal), lineWidth: 14)
            }
        }
        .frame(
            width: CGFloat(5) * stringSpacing + 48,
            height: CGFloat(fretCount) * fretSpacing + 44
        )
    }
}
