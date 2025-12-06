//
//  GameRowComponents.swift
//  sim-dash
//
//  Game list row components
//

import SwiftUI

// MARK: - Game Row
struct GameRow: View {
    let game: SimulationGame

    var body: some View {
        HStack(spacing: 12) {
            // Winner indicator
            if let winnerColor = game.winnerColor {
                Circle()
                    .fill(winnerColor)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "trophy.fill")
                            .font(.caption)
                            .foregroundStyle(.white)
                    )
                    .shadow(color: winnerColor.opacity(0.3), radius: 3, x: 0, y: 2)
            } else {
                Circle()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 32, height: 32)
                    .overlay(
                        ProgressView()
                            .scaleEffect(0.6)
                    )
            }

            // Game info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text("Game")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    // Provider badge
                    if let winnerType = game.winnerType {
                        HStack(spacing: 2) {
                            Image(systemName: game.winnerProviderIcon)
                                .font(.caption2)
                            Text(winnerType.capitalized)
                                .font(.caption2)
                        }
                        .foregroundStyle(winnerType == "openai" ? Color.gamesOrange : Color.analyticsIndigo)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            (winnerType == "openai" ? Color.gamesOrange : Color.analyticsIndigo).opacity(0.1)
                        )
                        .cornerRadius(4)
                    }
                }

                HStack(spacing: 8) {
                    Label("\(game.totalTurns) turns", systemImage: "arrow.counterclockwise")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if game.durationMinutes != nil {
                        Text("•")
                            .foregroundStyle(.tertiary)
                        Text(game.formattedDuration)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            // Time
            VStack(alignment: .trailing, spacing: 2) {
                Text(game.formattedStartTime)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if game.winner != nil {
                    StatusBadge(status: "Complete", color: Color.success)
                } else {
                    StatusBadge(status: "Running", color: Color.warning)
                }
            }
        }
        .padding(12)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

// MARK: - Compact Game Row
struct CompactGameRow: View {
    let game: SimulationGame

    var body: some View {
        HStack(spacing: 10) {
            // Winner color dot
            if let winnerColor = game.winnerColor {
                Circle()
                    .fill(winnerColor)
                    .frame(width: 12, height: 12)
            } else {
                Circle()
                    .fill(Color.secondary.opacity(0.5))
                    .frame(width: 12, height: 12)
            }

            // Provider icon
            Image(systemName: game.winnerProviderIcon)
                .font(.caption)
                .foregroundStyle(game.winnerType == "openai" ? Color.gamesOrange : Color.analyticsIndigo)

            // Turns
            Text("\(game.totalTurns)t")
                .font(.caption)
                .foregroundStyle(.secondary)

            // Duration
            Text(game.formattedDuration)
                .font(.caption)
                .foregroundStyle(.tertiary)

            Spacer()

            // Time
            Text(game.formattedStartTime)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.cardBackground)
        .cornerRadius(8)
    }
}

// MARK: - Games List Card
struct GamesListCard: View {
    let games: [SimulationGame]
    let limit: Int

    init(games: [SimulationGame], limit: Int = 5) {
        self.games = games
        self.limit = limit
    }

    var displayedGames: [SimulationGame] {
        Array(games.prefix(limit))
    }

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundStyle(Color.gamesOrange)
                    Text("Recent Games")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Text("\(games.count) total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if games.isEmpty {
                    Text("No games yet")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                } else {
                    VStack(spacing: 8) {
                        ForEach(displayedGames) { game in
                            CompactGameRow(game: game)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Win Stats Summary
struct WinStatsSummary: View {
    let stats: LiveAIStats

    var body: some View {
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
                    StatItem(
                        title: "Total Games",
                        value: "\(stats.totalGames)",
                        icon: "gamecontroller.fill",
                        color: .gamesOrange
                    )

                    StatItem(
                        title: "Completion",
                        value: stats.formattedCompletionRate,
                        icon: "checkmark.circle.fill",
                        color: .success
                    )

                    StatItem(
                        title: "Decisions",
                        value: formatNumber(stats.totalDecisions),
                        icon: "brain.fill",
                        color: .learningPurple
                    )

                    StatItem(
                        title: "Avg Duration",
                        value: stats.formattedAvgDuration,
                        icon: "clock.fill",
                        color: .controlBlue
                    )
                }
            }
        }
    }

    private func formatNumber(_ num: Int) -> String {
        if num >= 1_000_000 {
            return String(format: "%.1fM", Double(num) / 1_000_000)
        } else if num >= 1_000 {
            return String(format: "%.1fK", Double(num) / 1_000)
        } else {
            return "\(num)"
        }
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.bold)
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(10)
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
}

// MARK: - Preview
#Preview("Game Rows") {
    ScrollView {
        VStack(spacing: 16) {
            GameRow(game: SimulationGame(
                id: "game_001",
                startedAt: "2025-12-06T10:00:00.000Z",
                endedAt: "2025-12-06T10:15:00.000Z",
                durationMinutes: 15,
                totalTurns: 156,
                winner: "blue",
                winnerType: "gemini",
                players: []
            ))

            GameRow(game: SimulationGame(
                id: "game_002",
                startedAt: "2025-12-06T10:20:00.000Z",
                endedAt: nil,
                durationMinutes: nil,
                totalTurns: 45,
                winner: nil,
                winnerType: nil,
                players: []
            ))

            GamesListCard(games: [
                SimulationGame(
                    id: "game_001",
                    startedAt: "2025-12-06T10:00:00.000Z",
                    endedAt: "2025-12-06T10:15:00.000Z",
                    durationMinutes: 15,
                    totalTurns: 156,
                    winner: "red",
                    winnerType: "openai",
                    players: []
                ),
                SimulationGame(
                    id: "game_002",
                    startedAt: "2025-12-06T10:20:00.000Z",
                    endedAt: "2025-12-06T10:32:00.000Z",
                    durationMinutes: 12,
                    totalTurns: 134,
                    winner: "green",
                    winnerType: "gemini",
                    players: []
                )
            ])
        }
        .padding()
    }
}
