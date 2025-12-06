//
//  GamesModels.swift
//  sim-dash
//
//  Models for games and recent games list
//

import Foundation
import SwiftUI

// MARK: - Recent Games Response
struct RecentGamesResponse: Decodable {
    let timestamp: String?
    let count: Int?
    let games: [SimulationGame]?

    var gamesArray: [SimulationGame] {
        games ?? []
    }

    enum CodingKeys: String, CodingKey {
        case timestamp, count, games
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        timestamp = try container.decodeIfPresent(String.self, forKey: .timestamp)
        count = try container.decodeIfPresent(Int.self, forKey: .count)
        games = try container.decodeIfPresent([SimulationGame].self, forKey: .games)
    }
}

// MARK: - Simulation Game
struct SimulationGame: Decodable, Identifiable {
    let id: String
    let startedAt: String
    let endedAt: String?
    let durationMinutes: Int?
    let status: String?
    let playerCount: Int?
    let players: [GamePlayer]?
    let winner: String? // Extracted winner color
    let winnerName: String?
    let winnerType: String?
    let totalTurns: Int
    let aiTurns: Int?
    let totalTokensUsed: Int?
    let totalAPICalls: Int?
    let totalErrors: Int?
    let estimatedCostUSD: Double?

    var playersArray: [GamePlayer] {
        players ?? []
    }

    // Custom coding keys
    enum CodingKeys: String, CodingKey {
        case id, gameId, _id
        case startedAt, started_at
        case endedAt, ended_at
        case durationMinutes, duration
        case status
        case playerCount
        case players
        case winner
        case winnerColor = "winner_color"
        case winnerName = "winner_name"
        case winnerType
        case totalTurns, total_turns
        case aiTurns
        case totalTokensUsed
        case totalAPICalls
        case totalErrors
        case estimatedCostUSD
        case aiPlayers, ai_players
        case isSimulation, is_simulation
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // Try multiple field names for id
        if let idValue = try container.decodeIfPresent(String.self, forKey: .id) {
            id = idValue
        } else if let idValue = try container.decodeIfPresent(String.self, forKey: .gameId) {
            id = idValue
        } else if let idValue = try container.decodeIfPresent(String.self, forKey: ._id) {
            id = idValue
        } else if let idInt = try container.decodeIfPresent(Int.self, forKey: .id) {
            id = String(idInt)
        } else {
            id = UUID().uuidString
        }

        // Try multiple field names for startedAt
        let startedAtValue = try container.decodeIfPresent(String.self, forKey: .startedAt)
        let startedAtAlt = try container.decodeIfPresent(String.self, forKey: .started_at)
        startedAt = startedAtValue ?? startedAtAlt ?? ""

        // Try multiple field names for endedAt
        let endedAtValue = try container.decodeIfPresent(String.self, forKey: .endedAt)
        let endedAtAlt = try container.decodeIfPresent(String.self, forKey: .ended_at)
        endedAt = endedAtValue ?? endedAtAlt

        // Duration can be in minutes (durationMinutes) or milliseconds (duration)
        if let minutes = try container.decodeIfPresent(Int.self, forKey: .durationMinutes) {
            durationMinutes = minutes
        } else if let ms = try container.decodeIfPresent(Int.self, forKey: .duration) {
            durationMinutes = ms / 60000 // Convert ms to minutes
        } else {
            durationMinutes = nil
        }

        status = try container.decodeIfPresent(String.self, forKey: .status)
        playerCount = try container.decodeIfPresent(Int.self, forKey: .playerCount)
        players = try container.decodeIfPresent([GamePlayer].self, forKey: .players)

        // Handle winner field - can be null, string, or dictionary
        // First try winner_color (explicit color field)
        if let winnerColorValue = try container.decodeIfPresent(String.self, forKey: .winnerColor) {
            winner = winnerColorValue
        } else {
            // Try to decode winner as string first
            if let winnerString = try? container.decodeIfPresent(String.self, forKey: .winner) {
                winner = winnerString
            } else if let winnerDict = try? container.decodeIfPresent(WinnerObject.self, forKey: .winner) {
                // If it's a dictionary, extract the color
                winner = winnerDict.color
            } else {
                winner = nil
            }
        }

        // Winner name and type
        winnerName = try container.decodeIfPresent(String.self, forKey: .winnerName)
        winnerType = try container.decodeIfPresent(String.self, forKey: .winnerType)

        // Try multiple field names for totalTurns
        let totalTurnsValue = try container.decodeIfPresent(Int.self, forKey: .totalTurns)
        let totalTurnsAlt = try container.decodeIfPresent(Int.self, forKey: .total_turns)
        totalTurns = totalTurnsValue ?? totalTurnsAlt ?? 0

        aiTurns = try container.decodeIfPresent(Int.self, forKey: .aiTurns)
        totalTokensUsed = try container.decodeIfPresent(Int.self, forKey: .totalTokensUsed)
        totalAPICalls = try container.decodeIfPresent(Int.self, forKey: .totalAPICalls)
        totalErrors = try container.decodeIfPresent(Int.self, forKey: .totalErrors)
        estimatedCostUSD = try container.decodeIfPresent(Double.self, forKey: .estimatedCostUSD)
    }

    // For previews
    init(id: String, startedAt: String, endedAt: String?, durationMinutes: Int?, totalTurns: Int, winner: String?, winnerType: String?, players: [GamePlayer]) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.durationMinutes = durationMinutes
        self.status = "completed"
        self.playerCount = players.count
        self.players = players
        self.winner = winner
        self.winnerName = nil
        self.winnerType = winnerType
        self.totalTurns = totalTurns
        self.aiTurns = nil
        self.totalTokensUsed = nil
        self.totalAPICalls = nil
        self.totalErrors = nil
        self.estimatedCostUSD = nil
    }

    var formattedDuration: String {
        guard let minutes = durationMinutes else { return "In Progress" }
        if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "<1m"
        }
    }

    var winnerColor: Color? {
        guard let winner = winner else { return nil }
        switch winner.lowercased() {
        case "red": return .red
        case "blue": return .blue
        case "yellow": return .yellow
        case "green": return .green
        default: return nil
        }
    }

    var winnerProviderIcon: String {
        switch winnerType?.lowercased() {
        case "openai": return "wand.and.stars"
        case "gemini": return "sparkles"
        default: return "questionmark"
        }
    }

    var formattedStartTime: String {
        formatTime(startedAt)
    }

    var formattedEndTime: String {
        guard let endedAt = endedAt else { return "Running" }
        return formatTime(endedAt)
    }

    private func formatTime(_ dateString: String) -> String {
        // Try parsing "2025-12-06 11:23:00" format first
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "HH:mm:ss"
            return displayFormatter.string(from: date)
        }

        // Try ISO8601 format
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        if let date = isoFormatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "HH:mm:ss"
            return displayFormatter.string(from: date)
        }

        // Try without fractional seconds
        isoFormatter.formatOptions = [.withInternetDateTime]
        if let date = isoFormatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "HH:mm:ss"
            return displayFormatter.string(from: date)
        }

        return dateString
    }
}

// MARK: - Winner Object (when winner is a dictionary)
struct WinnerObject: Decodable {
    let color: String?
    let name: String?
    let type: String?

    enum CodingKeys: String, CodingKey {
        case color, name, type
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        color = try container.decodeIfPresent(String.self, forKey: .color)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        type = try container.decodeIfPresent(String.self, forKey: .type)
    }
}

// MARK: - Game Player
struct GamePlayer: Decodable, Identifiable {
    var id: String { "\(color)-\(name)" }
    let color: String
    let name: String
    let type: String

    enum CodingKeys: String, CodingKey {
        case color, name, type
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        color = try container.decodeIfPresent(String.self, forKey: .color) ?? ""
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        type = try container.decodeIfPresent(String.self, forKey: .type) ?? ""
    }

    var playerColor: Color {
        switch color.lowercased() {
        case "red": return .red
        case "blue": return .blue
        case "yellow": return .yellow
        case "green": return .green
        default: return .gray
        }
    }

    var providerIcon: String {
        switch type.lowercased() {
        case "openai": return "wand.and.stars"
        case "gemini": return "sparkles"
        default: return "person.fill"
        }
    }
}

// MARK: - Game Period
enum GamePeriod: String, CaseIterable, Identifiable {
    case today = "today"
    case week = "week"
    case month = "month"
    case all = "all"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .today: return "Today"
        case .week: return "Week"
        case .month: return "Month"
        case .all: return "All Time"
        }
    }
}
