# Sustain — Daily Guitar Scales & Chords

Sustain is an iOS app for guitarists that surfaces a new scale and chord every day, lets you search the full catalog, and saves your favorites for quick reference. Fretboard diagrams and chord shapes are rendered for every result so you can immediately see where to put your fingers.

---

## Features

- **Daily Tab** — A fresh scale and chord every day, deterministically chosen so the same date always shows the same result. Refreshes automatically at midnight.
- **Search Tab** — Pick any root note and scale or chord type to fetch full details instantly.
- **Fretboard View** — Expandable fretboard diagram on every scale card showing all note positions across all 6 strings, with root notes highlighted in teal.
- **Chord Diagrams** — Multiple voicings per chord (open position, barre shapes, CAGED positions, jazz voicings, etc.) with difficulty ratings and barre indicators.
- **Favorites** — Heart any scale or chord to save it. Favorites are split into separate scales and chords lists and persist between sessions.

---

## Requirements

- Xcode 16 or later
- iOS 17 or later
- An internet connection (the app fetches data from the [Guitar Theory API](https://www.guitartheory.com/how-to-use))

---

## Running the App

1. Clone or download the repository
2. Make sure you have Xcode editor downloaded on apple device
3. Open `Sustain.xcodeproj` in Xcode
4. Select a simulator or a connected device running iOS 17 or later
5. Press **⌘R** to build and run


---

## Project Structure

| File | Purpose |
|---|---|
| `ContentView.swift` | Main tab view (Daily, Search, Favorites) |
| `DailyView.swift` | Daily scale and chord UI |
| `SearchView.swift` | Search form with root note and type pickers |
| `FavoritesView.swift` | Saved scales and chords lists |
| `CardViews.swift` | Modular UI views used throughout the application |
| `Models.swift` | All data models and API response types |
| `GuitarTheoryService.swift` | Async networking layer wrapping the Guitar Theory API |
| `DailyStore.swift` | Observable store for the daily scale and chord |
| `FavoritesStore.swift` | Observable store for persisted favorites |

---

## Data Source

All music theory data is provided by the [Guitar Theory API](https://www.guitartheory.com/how-to-use).
