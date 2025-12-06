//
//  AnalyticsView.swift
//  sim-dash
//
//  Tab 4: Token Usage & Cost Analytics
//

import SwiftUI

struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()

    var body: some View {
        PageWithHeader(
            title: "Analytics",
            subtitle: "Costs & Usage",
            color: .analyticsIndigo
        ) {
            VStack(spacing: 16) {
                // Period Picker
                PeriodPicker(selected: $viewModel.selectedPeriod, color: .analyticsIndigo)
                    .onChange(of: viewModel.selectedPeriod) { _, newValue in
                        viewModel.changePeriod(newValue)
                    }

                // Cost Summary
                costSummaryCard

                // Token Breakdown
                TokenBreakdownCard(
                    inputTokens: viewModel.inputTokens,
                    outputTokens: viewModel.outputTokens,
                    totalTokens: viewModel.totalTokens,
                    color: .analyticsIndigo
                )

                // Cost by Provider
                CostComparisonCard(
                    openAICost: viewModel.openAICost,
                    geminiCost: viewModel.geminiCost,
                    totalCost: viewModel.estimatedCost
                )

                // Provider Token Comparison
                providerTokensCard

                // Per-Decision Stats
                perDecisionCard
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

    // MARK: - Cost Summary Card

    private var costSummaryCard: some View {
        CardContainer {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Cost")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(format: "$%.2f", viewModel.estimatedCost))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.success)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Period")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Text(viewModel.selectedPeriod.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
        }
    }

    // MARK: - Provider Tokens Card

    private var providerTokensCard: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "arrow.left.arrow.right")
                        .foregroundStyle(Color.analyticsIndigo)
                    Text("Tokens by Provider")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                HStack(spacing: 16) {
                    // OpenAI
                    VStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                            .font(.title2)
                            .foregroundStyle(Color.gamesOrange)
                        Text(formatNumber(viewModel.openAITokens))
                            .font(.headline)
                            .fontWeight(.bold)
                        Text("OpenAI")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.gamesOrange.opacity(0.1))
                    .cornerRadius(12)

                    // Gemini
                    VStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(Color.analyticsIndigo)
                        Text(formatNumber(viewModel.geminiTokens))
                            .font(.headline)
                            .fontWeight(.bold)
                        Text("Gemini")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.analyticsIndigo.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
    }

    // MARK: - Per Decision Card

    private var perDecisionCard: some View {
        CardContainer {
            HStack {
                Image(systemName: "divide")
                    .font(.title3)
                    .foregroundStyle(Color.learningPurple)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Average Tokens")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(viewModel.avgTokensPerDecision) per decision")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }

                Spacer()
            }
        }
    }

    // MARK: - Helpers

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

#Preview {
    AnalyticsView()
}
