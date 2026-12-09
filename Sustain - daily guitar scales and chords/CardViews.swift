import SwiftUI

// MARK: - ScaleCardView

struct ScaleCardView: View {
    let scale: Scale
    @State private var favorites = FavoritesStore.shared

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
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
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

// MARK: - ChordDiagramView
//
// Renders a guitar chord diagram from a ChordShape, which contains
// individual fret positions per string with note names.

struct ChordDiagramView: View {
    let shape: ChordShape

    private let stringCount = 6
    private let fretCount = 4
    private let stringSpacing: CGFloat = 30
    private let fretSpacing: CGFloat = 26

    // Map string number (1–6) to fret, with -1 meaning muted
    private var fretMap: [Int: Int] {
        Dictionary(uniqueKeysWithValues: shape.frets.map { ($0.string, $0.fret) })
    }

    private var usedStrings: Set<Int> {
        Set(shape.frets.map(\.string))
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
                path.addLine(to: CGPoint(x: leftMargin + CGFloat(stringCount - 1) * stringSpacing, y: y))
                context.stroke(path, with: .foreground, lineWidth: f == 0 ? 3 : 1)
            }

            // Draw string lines and markers
            for s in 1...stringCount {
                let x = leftMargin + CGFloat(s - 1) * stringSpacing
                var path = Path()
                path.move(to: CGPoint(x: x, y: topMargin))
                path.addLine(to: CGPoint(x: x, y: topMargin + CGFloat(fretCount) * fretSpacing))
                context.stroke(path, with: .foreground, lineWidth: 1.5)

                if let fret = fretMap[s] {
                    let relFret = fret - shape.baseFret + 1
                    let y = topMargin + (CGFloat(relFret) - 0.5) * fretSpacing
                    let isRoot = shape.frets.first(where: { $0.string == s })?.isRoot ?? false
                    var dot = Path()
                    dot.addEllipse(in: CGRect(x: x - 10, y: y - 10, width: 20, height: 20))
                    context.fill(dot, with: isRoot ? .color(.teal) : .foreground)
                } else if !usedStrings.contains(s) {
                    // Muted string
                    context.draw(
                        Text("✕").font(.caption2).foregroundStyle(.red),
                        at: CGPoint(x: x, y: topMargin - 14)
                    )
                }
            }
        }
        .frame(
            width: CGFloat(stringCount - 1) * stringSpacing + 48,
            height: CGFloat(fretCount) * fretSpacing + 44
        )
    }
}
