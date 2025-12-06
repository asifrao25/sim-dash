//
//  ControlView.swift
//  sim-dash
//
//  Tab 1: Simulation Control Center
//

import SwiftUI

struct ControlView: View {
    @StateObject private var viewModel = ControlViewModel()

    var body: some View {
        PageWithHeader(
            title: "Control",
            subtitle: "Simulation Command Center",
            color: .controlBlue
        ) {
            VStack(spacing: 16) {
                // Simulation Progress
                SimulationProgressCard(
                    isRunning: viewModel.isRunning,
                    currentGame: viewModel.currentGame,
                    totalGames: viewModel.totalGames,
                    currentTurn: viewModel.currentTurn,
                    startedAt: viewModel.startedAt
                )

                // Start/Stop Button
                SimulationControlButton(
                    isRunning: viewModel.isRunning,
                    isLoading: viewModel.isStarting || viewModel.isStopping,
                    onStart: {
                        Task {
                            await viewModel.startSimulation()
                        }
                    },
                    onStop: {
                        Task {
                            await viewModel.stopSimulation()
                        }
                    }
                )

                // Configuration
                SimulationConfigCard(
                    games: $viewModel.gamesToRun,
                    delayMs: $viewModel.delayMs,
                    provider: $viewModel.provider,
                    isRunning: viewModel.isRunning
                )

                // Token/Cost Summary
                if viewModel.isRunning || viewModel.tokensUsed > 0 {
                    TokenCostSummaryCard(
                        tokensUsed: viewModel.tokensUsed,
                        estimatedCost: viewModel.estimatedCost,
                        errors: viewModel.errors
                    )
                }

                // Winners
                if let winners = viewModel.winners, winners.total > 0 {
                    WinnerStatsCard(winners: winners)
                }

                // Provider Breakdown
                if !viewModel.providerBreakdown.isEmpty {
                    ProviderBreakdownCard(breakdown: viewModel.providerBreakdown)
                }

                // Rate Limits Section
                SectionHeader("Rate Limits", icon: "gauge.with.dots.needle.67percent")

                // OpenAI Rate Limits
                if let openAI = viewModel.openAIRateLimit {
                    ProviderRateLimitsCard(
                        provider: "OpenAI",
                        requestsUsed: openAI.usedRequests,
                        requestsLimit: openAI.limitRequests,
                        tokensUsed: openAI.usedTokens,
                        tokensLimit: openAI.limitTokens,
                        color: .gamesOrange,
                        resetTime: openAI.resetRequests
                    )
                }

                // Gemini Rate Limits
                if let gemini = viewModel.geminiRateLimit {
                    ProviderRateLimitsCard(
                        provider: "Gemini",
                        requestsUsed: gemini.requestsThisMinute,
                        requestsLimit: gemini.limitRpm,
                        tokensUsed: gemini.tokensThisMinute,
                        tokensLimit: gemini.limitTpm,
                        color: .analyticsIndigo,
                        resetTime: nil
                    )
                }

                // Daily Usage
                if let daily = viewModel.dailyUsage {
                    DailyUsageCard(
                        tokensToday: daily.tokensToday,
                        dailyLimit: daily.dailyLimit
                    )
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
                    .background(Color.error.opacity(0.1))
                    .cornerRadius(8)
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
}

#Preview {
    ControlView()
}
