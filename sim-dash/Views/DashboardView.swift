//
//  DashboardView.swift
//  sim-dash
//
//  Tab 2: Server Health & Overview
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        PageWithHeader(
            title: "Dashboard",
            subtitle: "Server Health",
            color: .dashboardTeal
        ) {
            if viewModel.isLoading && viewModel.health == nil {
                LoadingView("Loading server status...")
            } else if let error = viewModel.error, viewModel.health == nil {
                ErrorView(error) {
                    Task {
                        await viewModel.refresh()
                    }
                }
            } else {
                VStack(spacing: 16) {
                    // Server Status Card
                    serverStatusCard

                    // Simulation Status
                    simulationStatusCard

                    // Memory Usage
                    if let memory = viewModel.memory {
                        memoryCard(memory)
                    }

                    // Database Stats
                    if let database = viewModel.database {
                        databaseCard(database)
                    }

                    // Lifetime Stats
                    if let lifetime = viewModel.lifetime {
                        lifetimeCard(lifetime)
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

    // MARK: - Server Status Card

    private var serverStatusCard: some View {
        CardContainer {
            HStack(spacing: 16) {
                // Status icon
                ZStack {
                    Circle()
                        .fill(viewModel.isHealthy ? Color.success.opacity(0.2) : Color.error.opacity(0.2))
                        .frame(width: 50, height: 50)

                    Image(systemName: viewModel.isHealthy ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.title)
                        .foregroundStyle(viewModel.isHealthy ? Color.success : Color.error)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Server Status")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(viewModel.isHealthy ? "Healthy" : "Unhealthy")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(viewModel.isHealthy ? Color.success : Color.error)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Uptime")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Text(viewModel.uptime)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Simulation Status Card

    private var simulationStatusCard: some View {
        CardContainer {
            HStack {
                Image(systemName: viewModel.isSimulationRunning ? "play.circle.fill" : "pause.circle.fill")
                    .font(.title2)
                    .foregroundStyle(viewModel.isSimulationRunning ? Color.success : Color.secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Simulation")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.isSimulationRunning ? "Running" : "Idle")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                Spacer()

                if viewModel.isSimulationRunning {
                    LiveIndicator()
                }
            }
        }
    }

    // MARK: - Memory Card

    private func memoryCard(_ memory: MemoryInfo) -> some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "memorychip")
                        .foregroundStyle(Color.dashboardTeal)
                    Text("Memory Usage")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    memoryItem("Heap Used", value: memory.heapUsedMB)
                    memoryItem("Heap Total", value: memory.heapTotalMB)
                    memoryItem("RSS", value: memory.rssMB)
                    memoryItem("Usage", value: String(format: "%.1f%%", memory.heapUsagePercent))
                }
            }
        }
    }

    private func memoryItem(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Database Card

    private func databaseCard(_ database: DatabaseInfo) -> some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "cylinder.fill")
                        .foregroundStyle(Color.analyticsIndigo)
                    Text("Database")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Text(database.formattedSize)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.analyticsIndigo)
                }

                HStack {
                    Text("\(database.tableCount) tables")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
        }
    }

    // MARK: - Lifetime Card

    private func lifetimeCard(_ lifetime: LifetimeStats) -> some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "infinity")
                        .foregroundStyle(Color.learningPurple)
                    Text("Lifetime Statistics")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                HStack(spacing: 16) {
                    lifetimeStat("Games", value: lifetime.formattedGames, icon: "gamecontroller.fill")
                    lifetimeStat("Decisions", value: lifetime.formattedDecisions, icon: "brain.fill")
                    lifetimeStat("Tokens", value: lifetime.formattedTokens, icon: "character.cursor.ibeam")
                }
            }
        }
    }

    private func lifetimeStat(_ title: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DashboardView()
}
