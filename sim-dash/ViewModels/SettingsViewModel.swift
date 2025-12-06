//
//  SettingsViewModel.swift
//  sim-dash
//
//  ViewModel for settings and admin reset operations
//

import Foundation
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    // MARK: - Published State

    @Published var isLoading = false
    @Published var error: String?
    @Published var successMessage: String?

    @Published var selectedResetType: ResetType?
    @Published var showConfirmation = false

    // MARK: - Private

    private let api = SimAPIClient.shared

    // MARK: - Reset Methods

    func selectReset(_ type: ResetType) {
        selectedResetType = type
        showConfirmation = true
        FeedbackManager.shared.warningHaptic()
    }

    func confirmReset() async {
        guard let type = selectedResetType else { return }

        isLoading = true

        do {
            let response = try await api.reset(type: type)

            if response.success {
                successMessage = response.message
                FeedbackManager.shared.successHaptic()
            } else {
                error = response.message
                FeedbackManager.shared.errorHaptic()
            }
        } catch {
            self.error = error.localizedDescription
            FeedbackManager.shared.errorHaptic()
        }

        isLoading = false
        selectedResetType = nil

        // Clear messages after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.successMessage = nil
            self.error = nil
        }
    }

    func cancelReset() {
        selectedResetType = nil
        showConfirmation = false
    }
}
