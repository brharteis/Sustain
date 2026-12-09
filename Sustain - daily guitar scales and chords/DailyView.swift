import SwiftUI

struct DailyView: View {
    @State private var daily = DailyStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if daily.isLoading {
                        ProgressView("Loading today's picks…")
                            .padding(.top, 60)
                    } else if let error = daily.errorMessage {
                        ContentUnavailableView {
                            Label("Couldn't Load", systemImage: "wifi.slash")
                        } description: {
                            Text(error)
                        } actions: {
                            Button("Try Again") {
                                Task { await daily.reload() }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding(.top, 40)
                    } else {
                        // Header banner
                        DailyHeaderView()
                            .padding(.top, 8)

                        if let scale = daily.scale {
                            ScaleCardView(scale: scale)
                        }

                        if let chord = daily.chord {
                            ChordCardView(chord: chord)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await daily.reload() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(daily.isLoading)
                }
            }
            .task {
                await daily.loadIfNeeded()
            }
        }
    }
}

// MARK: - Daily Header

private struct DailyHeaderView: View {
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "guitars.fill")
                .font(.largeTitle)
                .foregroundStyle(.tint)
            VStack(alignment: .leading) {
                Text("Daily Practice")
                    .font(.headline)
                Text(Date.now.formatted(date: .complete, time: .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }
}
