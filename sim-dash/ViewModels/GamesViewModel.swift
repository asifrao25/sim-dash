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

        // Fetch games
        do {
            let gamesResult = try await api.recentGames(limit: 50)
            withAnimation(.easeInOut(duration: 0.3)) {
                self.games = gamesResult.gamesArray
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
}
