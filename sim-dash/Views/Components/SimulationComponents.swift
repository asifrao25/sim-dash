//
//  SimulationComponents.swift
//  sim-dash
//
//  Simulation-specific UI components
//

import SwiftUI

// MARK: - Simulation Progress Card
struct SimulationProgressCard: View {
    let isRunning: Bool
    let currentGame: Int
    let totalGames: Int
    let currentTurn: Int
    let startedAt: String?

    var progress: Double {
        guard totalGames > 0 else { return 0 }
        return Double(currentGame) / Double(totalGames)
    }

    var body: some View {
        CardContainer {
            VStack(spacing: 16) {
                // Header
                HStack {
                    Image(systemName: isRunning ? "play.circle.fill" : "pause.circle.fill")
                        .font(.title2)
                        .foregroundStyle(isRunning ? Color.success : Color.secondary)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(isRunning ? "Simulation Running" : "Simulation Idle")
                            .font(.headline)

                        if let started = startedAt {
                            Text("Started: \(formatTime(started))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    if isRunning {
                        LiveIndicator()
                    }
                }

                if isRunning {
                    // Progress section
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Game \(currentGame) of \(totalGames)")
                                .font(.subheadline)
                                .fontWeight(.medium)

                            Spacer()

                            Text("Turn \(currentTurn)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.success.opacity(0.2))

                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.success)
                                    .frame(width: geo.size.width * progress)
                                    .animation(.easeInOut(duration: 0.3), value: progress)
                            }
                        }
                        .frame(height: 12)

                        Text("\(Int(progress * 100))% complete")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
    }

    private func formatTime(_ isoString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        if let date = formatter.date(from: isoString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "HH:mm:ss"
            return displayFormatter.string(from: date)
        }

        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: isoString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "HH:mm:ss"
            return displayFormatter.string(from: date)
        }

        return isoString
    }
}

// MARK: - Winner Stats Card
struct WinnerStatsCard: View {
    let winners: Winners

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "trophy.fill")
                        .foregroundStyle(.orange)
                    Text("Winners")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Text("\(winners.total) games")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 16) {
                    WinnerPill(color: "Red", count: winners.red, total: winners.total)
                    WinnerPill(color: "Blue", count: winners.blue, total: winners.total)
                    WinnerPill(color: "Yellow", count: winners.yellow, total: winners.total)
                    WinnerPill(color: "Green", count: winners.green, total: winners.total)
                }
            }
        }
    }
}

// MARK: - Winner Pill
struct WinnerPill: View {
    let color: String
    let count: Int
    let total: Int

    var playerColor: Color {
        switch color {
        case "Red": return .red
        case "Blue": return .blue
        case "Yellow": return .yellow
        case "Green": return .green
        default: return .gray
        }
    }

    var percentage: String {
        guard total > 0 else { return "0%" }
        return "\(Int(Double(count) / Double(total) * 100))%"
    }

    var body: some View {
        VStack(spacing: 4) {
            Circle()
                .fill(playerColor)
                .frame(width: 24, height: 24)
                .shadow(color: playerColor.opacity(0.3), radius: 3, x: 0, y: 2)

            Text("\(count)")
                .font(.caption)
                .fontWeight(.bold)

            Text(percentage)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Simulation Config Card
struct SimulationConfigCard: View {
    @Binding var games: Int
    @Binding var delayMs: Int
    @Binding var provider: String
    let isRunning: Bool

    let providers = ["mixed", "openai", "gemini"]

    var body: some View {
        CardContainer {
            VStack(spacing: 16) {
                // Header
                HStack {
                    Image(systemName: "gearshape.fill")
                        .foregroundStyle(.secondary)
                    Text("Configuration")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                // Games slider
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Games")
                            .font(.subheadline)
                        Spacer()
                        Text("\(games)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.controlBlue)
                    }
                    Slider(value: Binding(
                        get: { Double(games) },
                        set: { games = Int($0) }
                    ), in: 1...100, step: 1)
                    .tint(.controlBlue)
                    .disabled(isRunning)
                }

                // Delay slider
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Turn Delay")
                            .font(.subheadline)
                        Spacer()
                        Text("\(delayMs)ms")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.controlBlue)
                    }
                    Slider(value: Binding(
                        get: { Double(delayMs) },
                        set: { delayMs = Int($0) }
                    ), in: 50...2000, step: 50)
                    .tint(.controlBlue)
                    .disabled(isRunning)
                }

                // Provider picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("AI Provider")
                        .font(.subheadline)

                    HStack(spacing: 8) {
                        ForEach(providers, id: \.self) { p in
                            Button {
                                provider = p
                                FeedbackManager.shared.selectionHaptic()
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: providerIcon(p))
                                        .font(.title3)
                                    Text(p.capitalized)
                                        .font(.caption)
                                        .fontWeight(provider == p ? .semibold : .regular)
                                }
                                .foregroundStyle(provider == p ? .white : .primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(provider == p ? Color.controlBlue : Color.darkCard)
                                .cornerRadius(10)
                            }
                            .buttonStyle(.plain)
                            .disabled(isRunning)
                        }
                    }
                }
            }
        }
        .opacity(isRunning ? 0.6 : 1.0)
    }

    private func providerIcon(_ provider: String) -> String {
        switch provider {
        case "openai": return "wand.and.stars"
        case "gemini": return "sparkles"
        case "mixed": return "arrow.triangle.2.circlepath"
        default: return "questionmark"
        }
    }
}

// MARK: - Start/Stop Button
struct SimulationControlButton: View {
    let isRunning: Bool
    let isLoading: Bool
    let onStart: () -> Void
    let onStop: () -> Void

    var body: some View {
        Button {
            if isRunning {
                onStop()
            } else {
                onStart()
            }
            FeedbackManager.shared.buttonTapFeedback()
        } label: {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: isRunning ? "stop.fill" : "play.fill")
                        .font(.title2)
                }

                Text(isLoading ? "Please wait..." : (isRunning ? "Stop Simulation" : "Start Simulation"))
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: isRunning ? [.error, .error.opacity(0.8)] : [.success, .success.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(color: (isRunning ? Color.error : Color.success).opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .disabled(isLoading)
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Token Cost Summary Card
struct TokenCostSummaryCard: View {
    let tokensUsed: Int
    let estimatedCost: Double
    let errors: Int

    var body: some View {
        HStack(spacing: 12) {
            // Tokens
            VStack(spacing: 4) {
                Image(systemName: "character.cursor.ibeam")
                    .font(.title3)
                    .foregroundStyle(Color.analyticsIndigo)
                Text(formatNumber(tokensUsed))
                    .font(.headline)
                    .fontWeight(.bold)
                Text("Tokens")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.cardBackground)
            .cornerRadius(12)

            // Cost
            VStack(spacing: 4) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.success)
                Text(String(format: "$%.3f", estimatedCost))
                    .font(.headline)
                    .fontWeight(.bold)
                Text("Cost")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.cardBackground)
            .cornerRadius(12)

            // Errors
            VStack(spacing: 4) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title3)
                    .foregroundStyle(errors > 0 ? Color.error : Color.secondary)
                Text("\(errors)")
                    .font(.headline)
                    .fontWeight(.bold)
                Text("Errors")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.cardBackground)
            .cornerRadius(12)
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

// MARK: - Provider Breakdown Card
struct ProviderBreakdownCard: View {
    let breakdown: [String: Int]

    var total: Int {
        breakdown.values.reduce(0, +)
    }

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "chart.pie.fill")
                        .foregroundStyle(Color.learningPurple)
                    Text("Provider Usage")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Text("\(total) turns")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 16) {
                    // OpenAI
                    if let openai = breakdown["openai"] {
                        VStack(spacing: 4) {
                            Image(systemName: "wand.and.stars")
                                .font(.title2)
                                .foregroundStyle(Color.gamesOrange)
                            Text("\(openai)")
                                .font(.headline)
                                .fontWeight(.bold)
                            Text("OpenAI")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Gemini
                    if let gemini = breakdown["gemini"] {
                        VStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.title2)
                                .foregroundStyle(Color.analyticsIndigo)
                            Text("\(gemini)")
                                .font(.headline)
                                .fontWeight(.bold)
                            Text("Gemini")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#Preview("Simulation Components") {
    ScrollView {
        VStack(spacing: 20) {
            SimulationProgressCard(
                isRunning: true,
                currentGame: 3,
                totalGames: 10,
                currentTurn: 156,
                startedAt: "2025-12-06T10:00:00.000Z"
            )

            SimulationProgressCard(
                isRunning: false,
                currentGame: 0,
                totalGames: 0,
                currentTurn: 0,
                startedAt: nil
            )

            WinnerStatsCard(winners: Winners(red: 3, blue: 2, yellow: 1, green: 4))

            SimulationControlButton(
                isRunning: false,
                isLoading: false,
                onStart: {},
                onStop: {}
            )

            SimulationControlButton(
                isRunning: true,
                isLoading: false,
                onStart: {},
                onStop: {}
            )

            TokenCostSummaryCard(
                tokensUsed: 158229,
                estimatedCost: 0.118,
                errors: 2
            )

            ProviderBreakdownCard(breakdown: ["openai": 23, "gemini": 8])
        }
        .padding()
    }
}
