//
//  LearningView.swift
//  sim-dash
//
//  Tab 5: AI Learning Insights & Custom Tips
//

import SwiftUI

struct LearningView: View {
    @StateObject private var viewModel = LearningViewModel()

    var body: some View {
        PageWithHeader(
            title: "Learning",
            subtitle: "AI Insights",
            color: .learningPurple
        ) {
            VStack(spacing: 16) {
                // Insights Summary
                insightsSummaryCard

                // Provider Insights
                if viewModel.openAIInsight != nil || viewModel.geminiInsight != nil {
                    providerInsightsCard
                }

                // Analyze Button
                analyzeButton

                // Success/Error Messages
                if let success = viewModel.successMessage {
                    messageCard(success, isError: false)
                }

                if let error = viewModel.error {
                    messageCard(error, isError: true)
                }

                // General Tips
                if !viewModel.generalTips.isEmpty {
                    SectionHeader("Learned Tips", icon: "lightbulb.fill")
                    generalTipsCard
                }

                // Custom Tips
                SectionHeader("Custom Tips", icon: "pencil.tip.crop.circle")
                customTipsSection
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
        .sheet(isPresented: $viewModel.isAddingTip) {
            addTipSheet
        }
    }

    // MARK: - Insights Summary Card

    private var insightsSummaryCard: some View {
        CardContainer {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "brain.head.profile")
                            .foregroundStyle(Color.learningPurple)
                        Text("Learning Status")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }

                    HStack(spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("v\(viewModel.version)")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Version")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Divider()
                            .frame(height: 40)

                        VStack(alignment: .leading) {
                            Text("\(viewModel.gamesAnalyzed)")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Games Analyzed")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Spacer()

                StatusBadge(
                    status: viewModel.isActive ? "Active" : "Inactive",
                    color: viewModel.isActive ? .success : .secondary
                )
            }
        }
    }

    // MARK: - Provider Insights Card

    private var providerInsightsCard: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "chart.bar.xaxis")
                        .foregroundStyle(Color.analyticsIndigo)
                    Text("Provider Performance")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }

                HStack(spacing: 12) {
                    // OpenAI
                    if let openai = viewModel.openAIInsight {
                        providerInsightColumn(
                            name: "OpenAI",
                            icon: "wand.and.stars",
                            color: .gamesOrange,
                            insight: openai
                        )
                    }

                    // Gemini
                    if let gemini = viewModel.geminiInsight {
                        providerInsightColumn(
                            name: "Gemini",
                            icon: "sparkles",
                            color: .analyticsIndigo,
                            insight: gemini
                        )
                    }
                }
            }
        }
    }

    private func providerInsightColumn(name: String, icon: String, color: Color, insight: ProviderInsight) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(name)
                .font(.caption)
                .fontWeight(.medium)

            VStack(spacing: 4) {
                insightRow("Decisions", value: insight.formattedDecisions)
                insightRow("Parse Rate", value: insight.formattedParseRate)
                insightRow("Response", value: insight.formattedResponseTime)
                insightRow("Win Rate", value: insight.formattedWinRate)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }

    private func insightRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption2)
                .fontWeight(.semibold)
        }
    }

    // MARK: - Analyze Button

    private var analyzeButton: some View {
        Button {
            Task {
                await viewModel.triggerAnalysis()
            }
        } label: {
            HStack {
                if viewModel.isAnalyzing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "sparkles.rectangle.stack")
                }
                Text(viewModel.isAnalyzing ? "Analyzing..." : "Run Analysis")
                    .fontWeight(.medium)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [.learningPurple, .learningPurple.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(12)
        }
        .disabled(viewModel.isAnalyzing)
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Message Card

    private func messageCard(_ message: String, isError: Bool) -> some View {
        HStack {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
            Text(message)
                .font(.caption)
        }
        .foregroundStyle(isError ? Color.error : Color.success)
        .padding()
        .frame(maxWidth: .infinity)
        .background((isError ? Color.error : Color.success).opacity(0.1))
        .cornerRadius(8)
    }

    // MARK: - General Tips Card

    private var generalTipsCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(viewModel.generalTips.prefix(5).enumerated()), id: \.offset) { index, tip in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 20)

                        Text(tip)
                            .font(.caption)
                            .foregroundStyle(.primary)
                    }

                    if index < min(viewModel.generalTips.count - 1, 4) {
                        Divider()
                    }
                }
            }
        }
    }

    // MARK: - Custom Tips Section

    private var customTipsSection: some View {
        VStack(spacing: 12) {
            // Add tip button
            Button {
                viewModel.isAddingTip = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Custom Tip")
                }
                .font(.subheadline)
                .foregroundStyle(Color.learningPurple)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.learningPurple.opacity(0.1))
                .cornerRadius(10)
            }

            // Tips list
            if viewModel.customTips.isEmpty {
                Text("No custom tips yet")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding()
            } else {
                ForEach(viewModel.customTips) { tip in
                    customTipRow(tip)
                }
            }
        }
    }

    private func customTipRow(_ tip: CustomTip) -> some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: TipCategory(rawValue: tip.category)?.icon ?? "lightbulb.fill")
                        .foregroundStyle(Color.learningPurple)

                    Text(tip.tipText)
                        .font(.subheadline)

                    Spacer()

                    // Toggle
                    Button {
                        Task {
                            await viewModel.toggleTip(tip)
                        }
                    } label: {
                        Image(systemName: tip.isActive ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(tip.isActive ? Color.success : Color.secondary)
                    }
                }

                HStack {
                    StatusBadge(status: tip.categoryDisplayName, color: Color.learningPurple.opacity(0.8))
                    Text("Priority: \(tip.priority)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)

                    Spacer()

                    // Delete button
                    Button {
                        Task {
                            await viewModel.deleteTip(tip)
                        }
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption)
                            .foregroundStyle(Color.error)
                    }
                }
            }
        }
    }

    // MARK: - Add Tip Sheet

    private var addTipSheet: some View {
        NavigationStack {
            Form {
                Section("Tip Text") {
                    TextField("Enter your tip", text: $viewModel.newTipText, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Category") {
                    Picker("Category", selection: $viewModel.newTipCategory) {
                        ForEach(TipCategory.allCases) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Priority") {
                    Stepper("Priority: \(viewModel.newTipPriority)", value: $viewModel.newTipPriority, in: 1...10)
                }
            }
            .navigationTitle("Add Custom Tip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.isAddingTip = false
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        Task {
                            await viewModel.createTip()
                        }
                    }
                    .disabled(viewModel.newTipText.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    LearningView()
}
