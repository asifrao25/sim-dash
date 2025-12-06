//
//  ControlViewModel.swift
//  sim-dash
//
//  ViewModel for simulation control
//

import Foundation
import Combine
import SwiftUI

@MainActor
class ControlViewModel: ObservableObject {
    // MARK: - Published State

    @Published var status: SimulationStatus?
    @Published var isLoading = false
    @Published var isStarting = false
    @Published var isStopping = false
    @Published var error: String?

    // Configuration
    @Published var gamesToRun: Int = 10
    @Published var delayMs: Int = 500
    @Published var provider: String = "mixed"

    // MARK: - Computed Properties

    var isRunning: Bool {
        status?.running ?? false
    }

    var currentGame: Int {
        status?.currentGame ?? 0
    }

    var totalGames: Int {
        status?.totalGames ?? 0
    }

    var currentTurn: Int {
        status?.currentTurn ?? 0
    }

    var tokensUsed: Int {
        status?.tokensUsed ?? 0
    }

    var estimatedCost: Double {
        status?.estimatedCost ?? 0
    }

    var errors: Int {
        status?.errors ?? 0
    }

    var winners: Winners? {
        status?.winners
    }

    var providerBreakdown: [String: Int] {
        status?.providerBreakdown ?? [:]
    }

    var openAIRateLimit: OpenAIRateLimit? {
        status?.rateLimit
    }

    var geminiRateLimit: GeminiRateLimit? {
        status?.geminiRateLimit
    }

    var dailyUsage: DailyUsage? {
        status?.dailyUsage
    }

    var startedAt: String? {
        status?.startedAt
    }

    // MARK: - Private

    private let api = SimAPIClient.shared
    private var refreshTimer: AnyCancellable?

    // MARK: - Lifecycle

    func startAutoRefresh() {
        // Initial refresh
        Task {
            await refresh()
        }

        // Set up timer - 2 seconds when running, 5 seconds when idle
        refreshTimer = Timer.publish(every: isRunning ? 2 : 5, on: .main, in: .common)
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
        do {
            let newStatus = try await api.simulationStatus()
            withAnimation(.easeInOut(duration: 0.3)) {
                self.status = newStatus
                self.error = nil
            }

            // Adjust refresh rate based on running status
            if isRunning {
                refreshTimer?.cancel()
                refreshTimer = Timer.publish(every: 2, on: .main, in: .common)
                    .autoconnect()
                    .sink { [weak self] _ in
                        Task { [weak self] in
                            await self?.refresh()
                        }
                    }
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func startSimulation() async {
        isStarting = true
        FeedbackManager.shared.simulationStartFeedback()

        do {
            let response = try await api.startSimulation(
                games: gamesToRun,
                delayMs: delayMs,
                provider: provider
            )

            if response.success {
                // Refresh status immediately
                await refresh()
                FeedbackManager.shared.successHaptic()
            } else {
                error = response.error ?? "Failed to start simulation"
                FeedbackManager.shared.errorHaptic()
            }
        } catch let apiError as APIError {
            switch apiError {
            case .alreadyRunning:
                error = "Simulation is already running"
            default:
                error = apiError.localizedDescription
            }
            FeedbackManager.shared.errorHaptic()
        } catch {
            self.error = error.localizedDescription
            FeedbackManager.shared.errorHaptic()
        }

        isStarting = false
    }

    func stopSimulation() async {
        isStopping = true
        FeedbackManager.shared.simulationStopFeedback()

        do {
            print("[SimDash] Sending stop request...")
            let response = try await api.stopSimulation()
            print("[SimDash] Stop response - success: \(response.success), status: \(response.status ?? "nil"), games: \(response.gamesCompleted ?? 0)")

            if response.success {
                // Give the server a moment to fully stop
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
                await refresh()
                FeedbackManager.shared.successHaptic()
            } else {
                error = response.error ?? "Failed to stop simulation"
                print("[SimDash] Stop failed: \(error ?? "unknown")")
                FeedbackManager.shared.errorHaptic()
            }
        } catch {
            print("[SimDash] Stop error: \(error)")
            self.error = error.localizedDescription
            FeedbackManager.shared.errorHaptic()
        }

        isStopping = false
    }
}
