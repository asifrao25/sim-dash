//
//  LearningViewModel.swift
//  sim-dash
//
//  ViewModel for AI learning insights and custom tips
//

import Foundation
import Combine
import SwiftUI

@MainActor
class LearningViewModel: ObservableObject {
    // MARK: - Published State

    @Published var insights: InsightsResponse?
    @Published var isLoading = false
    @Published var isAnalyzing = false
    @Published var error: String?
    @Published var successMessage: String?

    // Tip editing
    @Published var isAddingTip = false
    @Published var newTipText = ""
    @Published var newTipCategory: TipCategory = .general
    @Published var newTipPriority: Int = 5

    // MARK: - Computed Properties

    var isActive: Bool {
        insights?.isActive ?? false
    }

    var learnedInsights: LearnedInsights? {
        insights?.insights
    }

    var version: Int {
        learnedInsights?.version ?? 0
    }

    var gamesAnalyzed: Int {
        learnedInsights?.gamesAnalyzed ?? 0
    }

    var generalTips: [String] {
        learnedInsights?.insights?.tipsArray ?? []
    }

    var customTips: [CustomTip] {
        insights?.tipsArray ?? []
    }

    var openAIInsight: ProviderInsight? {
        learnedInsights?.openAIInsight
    }

    var geminiInsight: ProviderInsight? {
        learnedInsights?.geminiInsight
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
            let result = try await api.insights()
            withAnimation(.easeInOut(duration: 0.3)) {
                self.insights = result
                self.error = nil
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func triggerAnalysis() async {
        isAnalyzing = true
        FeedbackManager.shared.buttonTapFeedback()

        do {
            let result = try await api.analyzeInsights(days: 7)
            if result.isSuccess {
                successMessage = result.message
                FeedbackManager.shared.successHaptic()
                await refresh()
            } else {
                error = result.message
                FeedbackManager.shared.errorHaptic()
            }
        } catch {
            self.error = error.localizedDescription
            FeedbackManager.shared.errorHaptic()
        }

        isAnalyzing = false

        // Clear success message after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.successMessage = nil
        }
    }

    // MARK: - Tip Management

    func createTip() async {
        guard !newTipText.isEmpty else { return }

        do {
            _ = try await api.createTip(
                text: newTipText,
                category: newTipCategory.rawValue,
                priority: newTipPriority
            )

            newTipText = ""
            newTipCategory = .general
            newTipPriority = 5
            isAddingTip = false

            FeedbackManager.shared.successHaptic()
            await refresh()
        } catch {
            self.error = error.localizedDescription
            FeedbackManager.shared.errorHaptic()
        }
    }

    func toggleTip(_ tip: CustomTip) async {
        do {
            _ = try await api.toggleTip(id: tip.id)
            FeedbackManager.shared.selectionHaptic()
            await refresh()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteTip(_ tip: CustomTip) async {
        do {
            try await api.deleteTip(id: tip.id)
            FeedbackManager.shared.successHaptic()
            await refresh()
        } catch {
            self.error = error.localizedDescription
            FeedbackManager.shared.errorHaptic()
        }
    }
}
