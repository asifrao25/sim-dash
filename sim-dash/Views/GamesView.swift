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

                // Stats Summary
                if let stats = viewModel.stats {
                    WinStatsSummary(stats: stats)
                }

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
