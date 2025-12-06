//
//  GamesView.swift
//  sim-dash
//
//  Tab 3: Recent Games & Statistics
//

import SwiftUI

struct GamesView: View {
    @StateObject private var viewModel = GamesViewModel()

    var body: some View {
        PageWithHeader(
            title: "Games",
            subtitle: "History & Statistics",
            color: .gamesOrange
        ) {
            VStack(spacing: 16) {
                // Period Picker
                PeriodPicker(selected: $viewModel.selectedPeriod, color: .gamesOrange)
                    .onChange(of: viewModel.selectedPeriod) { _, newValue in
                        viewModel.changePeriod(newValue)
                    }

                // Stats Summary (uses local games count for accuracy)
                gameStatsSummary

                // Win Distribution
                if !viewModel.winsByColor.isEmpty {
                    winDistributionCard
                }

                // Error display
                if let error = viewModel.error {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.error)
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Color.error)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.error.opacity(0.1))
                    .cornerRadius(8)
                }

                // Recent Games
                SectionHeader("Recent Games", icon: "clock.arrow.circlepath")

                if viewModel.games.isEmpty && viewModel.error == nil {
                    EmptyStateView(
                        icon: "gamecontroller",
                        title: "No Games Yet",
                        message: "Start a simulation to see games here"
                    )
                } else if !viewModel.games.isEmpty {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.games) { game in
                            GameRow(game: game)
                        }
                    }
                }
            }
        }
        .refreshable {
            await viewModel.refresh()
        }
        .onAppear {
            viewModel.startAutoRefresh()
        }
        .onDisappear {
            viewModel.stopAutoRefresh()
        }
    }

    // MARK: - Game Stats Summary (uses local filtered games count)

    private var gameStatsSummary: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .foregroundStyle(Color.analyticsIndigo)
                    Text("Statistics")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    // Use local games count (accurate after filtering)
                    StatItem(
                        title: "Total Games",
                        value: "\(viewModel.games.count)",
                        icon: "gamecontroller.fill",
                        color: .gamesOrange
                    )

                    // Completion rate from API stats (or calculate locally)
                    StatItem(
                        title: "Completion",
                        value: completionRate,
                        icon: "checkmark.circle.fill",
                        color: .success
                    )

                    // Decisions from API stats
                    StatItem(
                        title: "Decisions",
                        value: formattedDecisions,
                        icon: "brain.fill",
                        color: .learningPurple
                    )

                    // Average duration from local games
                    StatItem(
                        title: "Avg Duration",
                        value: averageDuration,
                        icon: "clock.fill",
                        color: .controlBlue
                    )
                }
            }
        }
    }

    private var completionRate: String {
        let completed = viewModel.games.filter { $0.winner != nil }.count
        let total = viewModel.games.count
        guard total > 0 else { return "0%" }
        return "\(Int(Double(completed) / Double(total) * 100))%"
    }

    private var formattedDecisions: String {
        let total = viewModel.stats?.totalDecisions ?? 0
        if total >= 1_000_000 {
            return String(format: "%.1fM", Double(total) / 1_000_000)
        } else if total >= 1_000 {
            return String(format: "%.1fK", Double(total) / 1_000)
        } else {
            return "\(total)"
        }
    }

    private var averageDuration: String {
        let durations = viewModel.games.compactMap { $0.durationMinutes }
        guard !durations.isEmpty else { return "N/A" }
        let avg = durations.reduce(0, +) / durations.count
        return "\(avg)m"
    }

    // MARK: - Win Distribution Card

    private var winDistributionCard: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .foregroundStyle(Color.gamesOrange)
                    Text("Win Distribution")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                // Bar chart
                GeometryReader { geo in
                    HStack(spacing: 4) {
                        ForEach(viewModel.winsByColor, id: \.color) { item in
                            let total = viewModel.winsByColor.map(\.count).reduce(0, +)
                            let percentage = total > 0 ? Double(item.count) / Double(total) : 0

                            VStack(spacing: 4) {
                                // Bar
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(colorFor(item.color))
                                    .frame(height: max(geo.size.height * 0.6 * percentage, 8))
                                    .frame(maxHeight: .infinity, alignment: .bottom)

                                // Label
                                Text("\(item.count)")
                                    .font(.caption2)
                                    .fontWeight(.bold)

                                Circle()
                                    .fill(colorFor(item.color))
                                    .frame(width: 12, height: 12)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .frame(height: 100)
            }
        }
    }

    private func colorFor(_ colorName: String) -> Color {
        switch colorName.lowercased() {
        case "red": return .red
        case "blue": return .blue
        case "yellow": return .yellow
        case "green": return .green
        default: return .gray
        }
    }
}

#Preview {
    GamesView()
}
