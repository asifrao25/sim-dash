//
//  GamesViewModel.swift
//  sim-dash
//
//  ViewModel for games list and statistics
//

import Foundation
import Combine
import SwiftUI

@MainActor
class GamesViewModel: ObservableObject {
    // MARK: - Published State

    @Published var stats: LiveAIStats?
    @Published var games: [SimulationGame] = []
    @Published var selectedPeriod: GamePeriod = .all
    @Published var isLoading = false
    @Published var error: String?

    // MARK: - Computed Properties

    var totalGames: Int {
        stats?.totalGames ?? 0
    }

    var completedGames: Int {
        stats?.completedGames ?? 0
    }

    var completionRate: String {
        stats?.formattedCompletionRate ?? "0%"
    }

    var avgDuration: String {
        stats?.formattedAvgDuration ?? "N/A"
    }

    var winsByColor: [(color: String, count: Int)] {
        // Calculate wins by color from the games data
        var wins: [String: Int] = ["Red": 0, "Blue": 0, "Yellow": 0, "Green": 0]
        for game in games {
            if let winner = game.winner {
                let color = winner.capitalized
                if wins.keys.contains(color) {
                    wins[color, default: 0] += 1
                }
            }
        }
        return [
            ("Red", wins["Red"] ?? 0),
            ("Blue", wins["Blue"] ?? 0),
            ("Yellow", wins["Yellow"] ?? 0),
            ("Green", wins["Green"] ?? 0)
        ]
    }

    // MARK: - Private

    private let api = SimAPIClient.shared
    private var refreshTimer: AnyCancellable?

    // Date formatters for parsing game dates
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")  // Required for fixed-format parsing
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()

    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    // MARK: - Lifecycle

    func startAutoRefresh() {
        Task {
            await refresh()
        }

        refreshTimer = Timer.publish(every: 10, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                Task { [weak self] in
                    await self?.refresh()
                }
            }
    }

    func stopAutoRefresh() {
        refreshTimer?.cancel()
        refreshTimer = nil
    }

    // MARK: - API Methods

    func refresh() async {
        var errors: [String] = []

        // Fetch stats
        do {
            let statsResult = try await api.liveAIStats(period: selectedPeriod.rawValue)
            withAnimation(.easeInOut(duration: 0.3)) {
                self.stats = statsResult
            }
        } catch {
            errors.append("Stats: \(error.localizedDescription)")
        }

        // Fetch games (backend doesn't filter by period, so we filter client-side)
        do {
            let gamesResult = try await api.recentGames(limit: 100, period: selectedPeriod.rawValue)
            let filteredGames = filterGames(gamesResult.gamesArray, by: selectedPeriod)
            withAnimation(.easeInOut(duration: 0.3)) {
                self.games = filteredGames
            }
        } catch {
            errors.append("Games: \(error.localizedDescription)")
        }

        withAnimation(.easeInOut(duration: 0.3)) {
            self.error = errors.isEmpty ? nil : errors.joined(separator: "\n")
        }
    }

    func changePeriod(_ period: GamePeriod) {
        selectedPeriod = period
        Task {
            await refresh()
        }
    }

    // MARK: - Private Helpers

    /// Filter games by period (client-side filtering since backend doesn't support it)
    private func filterGames(_ games: [SimulationGame], by period: GamePeriod) -> [SimulationGame] {
        guard period != .all else { return games }

        let now = Date()
        // Use UTC calendar since server timestamps are in UTC
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!

        let cutoffDate: Date
        switch period {
        case .today:
            cutoffDate = calendar.startOfDay(for: now)
        case .week:
            cutoffDate = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            cutoffDate = calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .all:
            return games
        }

        return games.filter { game in
            guard let gameDate = parseDate(game.startedAt) else { return false }
            return gameDate >= cutoffDate
        }
    }

    /// Parse date string from various formats
    private func parseDate(_ dateString: String) -> Date? {
        // Try "yyyy-MM-dd HH:mm:ss" format first
        if let date = Self.dateFormatter.date(from: dateString) {
            return date
        }

        // Try ISO8601 with fractional seconds
        if let date = Self.isoFormatter.date(from: dateString) {
            return date
        }

        // Try ISO8601 without fractional seconds
        let isoWithoutFrac = ISO8601DateFormatter()
        isoWithoutFrac.formatOptions = [.withInternetDateTime]
        if let date = isoWithoutFrac.date(from: dateString) {
            return date
        }

        return nil
    }
}
