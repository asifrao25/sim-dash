//
//  SimulationModels.swift
//  sim-dash
//
//  Models for simulation control and status
//

import Foundation

// MARK: - Start Simulation Response
struct StartSimulationResponse: Codable {
    let success: Bool
    let status: String?
    let sessionId: String?
    let error: String?
    let config: SimulationConfig?
}

// MARK: - Simulation Config
struct SimulationConfig: Codable {
    let games: Int
    let delayMs: Int
    let provider: String
}

// MARK: - Stop Simulation Response
struct StopSimulationResponse: Codable {
    let success: Bool
    let status: String?
    let gamesCompleted: Int?
    let error: String?

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        success = try container.decodeIfPresent(Bool.self, forKey: .success) ?? false
        status = try container.decodeIfPresent(String.self, forKey: .status)
        gamesCompleted = try container.decodeIfPresent(Int.self, forKey: .gamesCompleted)
        error = try container.decodeIfPresent(String.self, forKey: .error)
    }
}

// MARK: - Simulation Status
struct SimulationStatus: Codable {
    let success: Bool
    let running: Bool
    let currentGame: Int?
    let totalGames: Int?
    let currentTurn: Int?
    let tokensUsed: Int?
    let estimatedCost: Double?
    let gamesCompleted: Int?
    let winners: Winners?
    let errors: Int?
    let startedAt: String?
    let provider: String?
    let providerBreakdown: [String: Int]?
    let rateLimit: OpenAIRateLimit?
    let geminiRateLimit: GeminiRateLimit?
    let dailyUsage: DailyUsage?

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        success = try container.decodeIfPresent(Bool.self, forKey: .success) ?? false
        running = try container.decodeIfPresent(Bool.self, forKey: .running) ?? false
        currentGame = try container.decodeIfPresent(Int.self, forKey: .currentGame)
        totalGames = try container.decodeIfPresent(Int.self, forKey: .totalGames)
        currentTurn = try container.decodeIfPresent(Int.self, forKey: .currentTurn)
        tokensUsed = try container.decodeIfPresent(Int.self, forKey: .tokensUsed)
        estimatedCost = try container.decodeIfPresent(Double.self, forKey: .estimatedCost)
        gamesCompleted = try container.decodeIfPresent(Int.self, forKey: .gamesCompleted)
        winners = try container.decodeIfPresent(Winners.self, forKey: .winners)
        errors = try container.decodeIfPresent(Int.self, forKey: .errors)
        startedAt = try container.decodeIfPresent(String.self, forKey: .startedAt)
        provider = try container.decodeIfPresent(String.self, forKey: .provider)
        providerBreakdown = try container.decodeIfPresent([String: Int].self, forKey: .providerBreakdown)
        rateLimit = try container.decodeIfPresent(OpenAIRateLimit.self, forKey: .rateLimit)
        geminiRateLimit = try container.decodeIfPresent(GeminiRateLimit.self, forKey: .geminiRateLimit)
        dailyUsage = try container.decodeIfPresent(DailyUsage.self, forKey: .dailyUsage)
    }
}

// MARK: - Winners
struct Winners: Codable {
    let red: Int
    let blue: Int
    let yellow: Int
    let green: Int

    var total: Int {
        red + blue + yellow + green
    }

    var asArray: [(color: String, count: Int)] {
        [
            ("Red", red),
            ("Blue", blue),
            ("Yellow", yellow),
            ("Green", green)
        ]
    }

    init(red: Int = 0, blue: Int = 0, yellow: Int = 0, green: Int = 0) {
        self.red = red
        self.blue = blue
        self.yellow = yellow
        self.green = green
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        red = try container.decodeIfPresent(Int.self, forKey: .red) ?? 0
        blue = try container.decodeIfPresent(Int.self, forKey: .blue) ?? 0
        yellow = try container.decodeIfPresent(Int.self, forKey: .yellow) ?? 0
        green = try container.decodeIfPresent(Int.self, forKey: .green) ?? 0
    }
}

// MARK: - OpenAI Rate Limit
struct OpenAIRateLimit: Codable {
    let limitRequests: Int
    let limitTokens: Int
    let remainingRequests: Int
    let remainingTokens: Int
    let resetRequests: String?
    let resetTokens: String?
    let lastUpdated: String?

    var usedRequests: Int {
        limitRequests - remainingRequests
    }

    var usedTokens: Int {
        limitTokens - remainingTokens
    }

    var requestsUsagePercent: Double {
        guard limitRequests > 0 else { return 0 }
        return Double(usedRequests) / Double(limitRequests)
    }

    var tokensUsagePercent: Double {
        guard limitTokens > 0 else { return 0 }
        return Double(usedTokens) / Double(limitTokens)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        limitRequests = try container.decodeIfPresent(Int.self, forKey: .limitRequests) ?? 5000
        limitTokens = try container.decodeIfPresent(Int.self, forKey: .limitTokens) ?? 2000000
        remainingRequests = try container.decodeIfPresent(Int.self, forKey: .remainingRequests) ?? 5000
        remainingTokens = try container.decodeIfPresent(Int.self, forKey: .remainingTokens) ?? 2000000
        resetRequests = try container.decodeIfPresent(String.self, forKey: .resetRequests)
        resetTokens = try container.decodeIfPresent(String.self, forKey: .resetTokens)
        lastUpdated = try container.decodeIfPresent(String.self, forKey: .lastUpdated)
    }
}

// MARK: - Gemini Rate Limit
struct GeminiRateLimit: Codable {
    let requestsThisMinute: Int
    let tokensThisMinute: Int
    let limitRpm: Int
    let limitTpm: Int
    let minuteStartedAt: String?
    let lastUpdated: String?

    var rpmUsagePercent: Double {
        guard limitRpm > 0 else { return 0 }
        return Double(requestsThisMinute) / Double(limitRpm)
    }

    var tpmUsagePercent: Double {
        guard limitTpm > 0 else { return 0 }
        return Double(tokensThisMinute) / Double(limitTpm)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        requestsThisMinute = try container.decodeIfPresent(Int.self, forKey: .requestsThisMinute) ?? 0
        tokensThisMinute = try container.decodeIfPresent(Int.self, forKey: .tokensThisMinute) ?? 0
        limitRpm = try container.decodeIfPresent(Int.self, forKey: .limitRpm) ?? 2000
        limitTpm = try container.decodeIfPresent(Int.self, forKey: .limitTpm) ?? 4000000
        minuteStartedAt = try container.decodeIfPresent(String.self, forKey: .minuteStartedAt)
        lastUpdated = try container.decodeIfPresent(String.self, forKey: .lastUpdated)
    }
}

// MARK: - Daily Usage
struct DailyUsage: Codable {
    let requestsToday: Int
    let tokensToday: Int
    let dailyLimit: Int

    var usagePercent: Double {
        guard dailyLimit > 0 else { return 0 }
        return Double(tokensToday) / Double(dailyLimit)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        requestsToday = try container.decodeIfPresent(Int.self, forKey: .requestsToday) ?? 0
        tokensToday = try container.decodeIfPresent(Int.self, forKey: .tokensToday) ?? 0
        dailyLimit = try container.decodeIfPresent(Int.self, forKey: .dailyLimit) ?? 20000000
    }
}
