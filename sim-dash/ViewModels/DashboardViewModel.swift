//
//  DashboardViewModel.swift
//  sim-dash
//
//  ViewModel for server health and dashboard
//

import Foundation
import Combine
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    // MARK: - Published State

    @Published var health: HealthResponse?
    @Published var serverStatus: ServerStatus?
    @Published var simulationStatus: SimulationStatus?
    @Published var isLoading = false
    @Published var error: String?

    // MARK: - Computed Properties

    var isHealthy: Bool {
        health?.isHealthy ?? false
    }

    var uptime: String {
        serverStatus?.formattedUptime ?? health?.formattedUptime ?? "N/A"
    }

    var version: String {
        serverStatus?.version ?? "N/A"
    }

    var memory: MemoryInfo? {
        serverStatus?.memory
    }

    var database: DatabaseInfo? {
        serverStatus?.database
    }

    var lifetime: LifetimeStats? {
        serverStatus?.lifetime
    }

    var isSimulationRunning: Bool {
        simulationStatus?.running ?? false
    }

    // MARK: - Private

    private let api = SimAPIClient.shared
    private var refreshTimer: AnyCancellable?

    // MARK: - Lifecycle

    func startAutoRefresh() {
        Task {
            await refresh()
        }

        refreshTimer = Timer.publish(every: 5, on: .main, in: .common)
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

        // Fetch health
        do {
            let healthResult = try await api.health()
            withAnimation(.easeInOut(duration: 0.3)) {
                self.health = healthResult
            }
        } catch {
            errors.append("Health: \(error.localizedDescription)")
        }

        // Fetch server status
        do {
            let statusResult = try await api.serverStatus()
            withAnimation(.easeInOut(duration: 0.3)) {
                self.serverStatus = statusResult
            }
        } catch {
            errors.append("Status: \(error.localizedDescription)")
        }

        // Fetch simulation status
        do {
            let simResult = try await api.simulationStatus()
            withAnimation(.easeInOut(duration: 0.3)) {
                self.simulationStatus = simResult
            }
        } catch {
            errors.append("Simulation: \(error.localizedDescription)")
        }

        // Update error state
        withAnimation(.easeInOut(duration: 0.3)) {
            self.error = errors.isEmpty ? nil : errors.joined(separator: "\n")
        }
    }
}
