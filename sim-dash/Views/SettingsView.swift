//
//  SettingsView.swift
//  sim-dash
//
//  Tab 6: Settings & Admin Reset Operations
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        PageWithHeader(
            title: "Settings",
            subtitle: "Configuration & Reset",
            color: .settingsPink,
            showLive: false
        ) {
            VStack(spacing: 20) {
                // App Info
                appInfoCard

                // Reset Operations
                SectionHeader("Reset Data", icon: "arrow.counterclockwise")

                // Warning
                warningCard

                // Reset Options Grid
                resetOptionsGrid

                // Messages
                if let success = viewModel.successMessage {
                    messageCard(success, isError: false)
                }

                if let error = viewModel.error {
                    messageCard(error, isError: true)
                }

                // Connection Info
                SectionHeader("Connection", icon: "network")
                connectionCard
            }
        }
        .confirmationDialog(
            "Reset \(viewModel.selectedResetType?.displayName ?? "Data")?",
            isPresented: $viewModel.showConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset", role: .destructive) {
                Task {
                    await viewModel.confirmReset()
                }
            }
            Button("Cancel", role: .cancel) {
                viewModel.cancelReset()
            }
        } message: {
            Text("This action cannot be undone. All \(viewModel.selectedResetType?.displayName.lowercased() ?? "selected") data will be permanently deleted.")
        }
    }

    // MARK: - App Info Card

    private var appInfoCard: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    // App icon placeholder
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [.controlBlue, .controlBlue.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)

                        Image(systemName: "cpu.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("sim-dash")
                            .font(.headline)
                            .fontWeight(.bold)

                        Text("AI Simulation Dashboard")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing) {
                        Text("v1.0.0")
                            .font(.caption)
                            .fontWeight(.medium)
                        Text("Build 1")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
    }

    // MARK: - Warning Card

    private var warningCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(Color.warning)

            VStack(alignment: .leading, spacing: 2) {
                Text("Caution")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text("Reset operations cannot be undone. All selected data will be permanently deleted.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color.warning.opacity(0.1))
        .cornerRadius(12)
    }

    // MARK: - Reset Options Grid

    private var resetOptionsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(ResetType.allCases) { type in
                resetOptionButton(type)
            }
        }
    }

    private func resetOptionButton(_ type: ResetType) -> some View {
        Button {
            viewModel.selectReset(type)
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(type.color.opacity(0.12))
                        .frame(width: 50, height: 50)

                    Image(systemName: type.icon)
                        .font(.system(size: 22))
                        .foregroundStyle(type.color)
                }

                Text(type.displayName)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(type.description)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 8)
            .background(Color.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(type.color.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(viewModel.isLoading)
    }

    // MARK: - Message Card

    private func messageCard(_ message: String, isError: Bool) -> some View {
        HStack {
            Image(systemName: isError ? "xmark.circle.fill" : "checkmark.circle.fill")
            Text(message)
                .font(.caption)
        }
        .foregroundStyle(isError ? Color.error : Color.success)
        .padding()
        .frame(maxWidth: .infinity)
        .background((isError ? Color.error : Color.success).opacity(0.1))
        .cornerRadius(8)
    }

    // MARK: - Connection Card

    private var connectionCard: some View {
        CardContainer {
            VStack(spacing: 8) {
                InfoRow("Base URL", value: "100.113.137.34:3001", icon: "link")
                Divider()
                InfoRow("Protocol", value: "HTTP", icon: "lock.open")
                Divider()
                InfoRow("Network", value: "Tailscale", icon: "network")
            }
        }
    }
}

#Preview {
    SettingsView()
}
