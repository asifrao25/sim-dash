//
//  ResetModels.swift
//  sim-dash
//
//  Models for admin reset operations
//

import Foundation
import SwiftUI

// MARK: - Reset Response
struct ResetResponse: Codable {
    let success: Bool
    let message: String
    let deletedCount: Int?
}

// MARK: - Reset Type
enum ResetType: String, CaseIterable, Identifiable {
    case all = "all"
    case games = "games"
    case liveai = "liveai"
    case sessions = "sessions"
    case trends = "trends"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .all: return "All Data"
        case .games: return "Games"
        case .liveai: return "AI Data"
        case .sessions: return "Sessions"
        case .trends: return "Trends"
        }
    }

    var description: String {
        switch self {
        case .all: return "Reset all simulation and game data"
        case .games: return "Reset game history and statistics"
        case .liveai: return "Reset AI decisions and learning data"
        case .sessions: return "Reset session tracking data"
        case .trends: return "Reset hourly and daily trend data"
        }
    }

    var icon: String {
        switch self {
        case .all: return "trash.fill"
        case .games: return "gamecontroller.fill"
        case .liveai: return "brain.fill"
        case .sessions: return "person.2.fill"
        case .trends: return "chart.line.uptrend.xyaxis"
        }
    }

    var color: Color {
        switch self {
        case .all: return .error
        case .games: return .gamesOrange
        case .liveai: return .analyticsIndigo
        case .sessions: return .controlBlue
        case .trends: return .warning
        }
    }

    var isDestructive: Bool {
        self == .all
    }
}
