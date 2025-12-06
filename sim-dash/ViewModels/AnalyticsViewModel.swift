//
//  AnalyticsViewModel.swift
//  sim-dash
//
//  ViewModel for token usage and cost analytics
//

import Foundation
import Combine
import SwiftUI

@MainActor
class AnalyticsViewModel: ObservableObject {
    // MARK: - Published State

    @Published var stats: LiveAIStats?
    @Published var costs: LiveAICosts?
    @Published var selectedPeriod: GamePeriod = .month
    @Published var isLoading = false
    @Published var error: String?

    // MARK: - Computed Properties

    var totalTokens: Int {
        costs?.totalTokens ?? 0
    }

    var inputTokens: Int {
        costs?.inputTokens ?? 0
    }

    var outputTokens: Int {
        costs?.outputTokens ?? 0
    }

    var estimatedCost: Double {
        costs?.estimatedCost ?? 0
    }

    var avgTokensPerDecision: Int {
        costs?.avgTokensPerDecision ?? 0
    }

    var openAICost: Double {
        costs?.openAICost?.cost ?? 0
    }

    var geminiCost: Double {
        costs?.geminiCost?.cost ?? 0
    }

    var openAITokens: Int {
        costs?.openAICost?.tokens ?? 0
    }

    var geminiTokens: Int {
        costs?.geminiCost?.tokens ?? 0
    }

    // MARK: - Private

    private let api = SimAPIClient.shared
    private var refreshTimer: AnyCancellable?

    // MARK: - Lifecycle

    func startAutoRefresh() {
        Task {
            await refresh()
        }

        refreshTimer = Timer.publish(every: 30, on: .main, in: .common)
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
            async let statsTask = api.liveAIStats(period: selectedPeriod.rawValue)
            async let costsTask = api.liveAICosts(period: selectedPeriod.rawValue)

            let (statsResult, costsResult) = try await (statsTask, costsTask)

            withAnimation(.easeInOut(duration: 0.3)) {
                self.stats = statsResult
                self.costs = costsResult
                self.error = nil
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func changePeriod(_ period: GamePeriod) {
        selectedPeriod = period
        Task {
            await refresh()
        }
    }
}
