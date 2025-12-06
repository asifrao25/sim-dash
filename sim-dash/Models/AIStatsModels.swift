//
//  AIStatsModels.swift
//  sim-dash
//
//  Models for AI statistics and costs
//

import Foundation

// MARK: - Live AI Stats (matches actual API response)
struct LiveAIStats: Decodable {
    let timestamp: String?
    let period: String?
    let games: StatsGames?
    let apiUsage: StatsAPIUsage?
    let decisions: StatsDecisions?
    let outcomes: StatsOutcomes?

    enum CodingKeys: String, CodingKey {
        case timestamp, period, games, apiUsage, decisions, outcomes
    }

    // Computed properties for backward compatibility
    var totalGames: Int {
        games?.total ?? 0
    }

    var completedGames: Int {
        games?.completed ?? 0
    }

    var completionRate: Double {
        Double(games?.completionRate ?? 0)
    }

    var totalDecisions: Int {
        decisions?.total ?? 0
    }

    var avgDecisionsPerGame: Int? {
        guard totalGames > 0 else { return nil }
        return totalDecisions / totalGames
    }

    var avgGameDuration: Int? {
        guard let minutes = games?.avgDurationMinutes else { return nil }
        return minutes * 60 * 1000 // Convert to milliseconds
    }

    var winsByColor: [String: Int]? {
        // The API doesn't provide wins by color in stats endpoint
        nil
    }

    var formattedCompletionRate: String {
        String(format: "%.1f%%", completionRate)
    }

    var formattedAvgDuration: String {
        guard let minutes = games?.avgDurationMinutes else { return "N/A" }
        return "\(minutes)m"
    }

    var winsByColorArray: [(color: String, count: Int)] {
        // Return empty since API doesn't provide this
        []
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        timestamp = try container.decodeIfPresent(String.self, forKey: .timestamp)
        period = try container.decodeIfPresent(String.self, forKey: .period)
        games = try container.decodeIfPresent(StatsGames.self, forKey: .games)
        apiUsage = try container.decodeIfPresent(StatsAPIUsage.self, forKey: .apiUsage)
        decisions = try container.decodeIfPresent(StatsDecisions.self, forKey: .decisions)
        outcomes = try container.decodeIfPresent(StatsOutcomes.self, forKey: .outcomes)
    }
}

// MARK: - Stats Games
struct StatsGames: Decodable {
    let total: Int
    let completed: Int
    let abandoned: Int?
    let completionRate: Int
    let avgDurationMinutes: Int?
    let allAIGames: Int?
    let mixedGames: Int?

    enum CodingKeys: String, CodingKey {
        case total, completed, abandoned, completionRate, avgDurationMinutes, allAIGames, mixedGames
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        total = try container.decodeIfPresent(Int.self, forKey: .total) ?? 0
        completed = try container.decodeIfPresent(Int.self, forKey: .completed) ?? 0
        abandoned = try container.decodeIfPresent(Int.self, forKey: .abandoned)
        completionRate = try container.decodeIfPresent(Int.self, forKey: .completionRate) ?? 0
        avgDurationMinutes = try container.decodeIfPresent(Int.self, forKey: .avgDurationMinutes)
        allAIGames = try container.decodeIfPresent(Int.self, forKey: .allAIGames)
        mixedGames = try container.decodeIfPresent(Int.self, forKey: .mixedGames)
    }
}

// MARK: - Stats API Usage
struct StatsAPIUsage: Decodable {
    let totalCalls: Int
    let totalTokens: Int
    let avgTokensPerGame: Int?
    let avgTokensPerTurn: Int?
    let estimatedCostUSD: Double
    let avgResponseTimeMs: Int?

    enum CodingKeys: String, CodingKey {
        case totalCalls, totalTokens, avgTokensPerGame, avgTokensPerTurn, estimatedCostUSD, avgResponseTimeMs
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        totalCalls = try container.decodeIfPresent(Int.self, forKey: .totalCalls) ?? 0
        totalTokens = try container.decodeIfPresent(Int.self, forKey: .totalTokens) ?? 0
        avgTokensPerGame = try container.decodeIfPresent(Int.self, forKey: .avgTokensPerGame)
        avgTokensPerTurn = try container.decodeIfPresent(Int.self, forKey: .avgTokensPerTurn)
        estimatedCostUSD = try container.decodeIfPresent(Double.self, forKey: .estimatedCostUSD) ?? 0.0
        avgResponseTimeMs = try container.decodeIfPresent(Int.self, forKey: .avgResponseTimeMs)
    }
}

// MARK: - Stats Decisions
struct StatsDecisions: Decodable {
    let total: Int
    let avgConfidence: Double?
    let errorRate: Double?

    enum CodingKeys: String, CodingKey {
        case total, avgConfidence, errorRate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        total = try container.decodeIfPresent(Int.self, forKey: .total) ?? 0
        avgConfidence = try container.decodeIfPresent(Double.self, forKey: .avgConfidence)
        errorRate = try container.decodeIfPresent(Double.self, forKey: .errorRate)
    }
}

// MARK: - Stats Outcomes
struct StatsOutcomes: Decodable {
    let humanWins: Int
    let aiWins: Int
    let humanWinRate: Int?

    enum CodingKeys: String, CodingKey {
        case humanWins, aiWins, humanWinRate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        humanWins = try container.decodeIfPresent(Int.self, forKey: .humanWins) ?? 0
        aiWins = try container.decodeIfPresent(Int.self, forKey: .aiWins) ?? 0
        humanWinRate = try container.decodeIfPresent(Int.self, forKey: .humanWinRate)
    }
}

// MARK: - Live AI Costs (matches actual API response)
struct LiveAICosts: Decodable {
    let timestamp: String?
    let period: String?
    let model: String?
    let pricing: CostsPricing?
    let usage: CostsUsage?
    let costs: CostsBreakdown?
    let projections: CostsProjections?

    enum CodingKeys: String, CodingKey {
        case timestamp, period, model, pricing, usage, costs, projections
    }

    // Computed properties for backward compatibility
    var totalTokens: Int {
        (usage?.totalInputTokens ?? 0) + (usage?.totalOutputTokens ?? 0)
    }

    var inputTokens: Int {
        usage?.totalInputTokens ?? 0
    }

    var outputTokens: Int {
        usage?.totalOutputTokens ?? 0
    }

    var estimatedCost: Double {
        costs?.totalCostUSD ?? 0
    }

    var avgTokensPerDecision: Int? {
        guard let calls = usage?.totalCalls, calls > 0 else { return nil }
        return totalTokens / calls
    }

    var openAICost: ProviderCost? {
        // Single model API - return all costs as OpenAI if model is gpt
        if model?.contains("gpt") == true {
            return ProviderCost(tokens: totalTokens, cost: estimatedCost)
        }
        return nil
    }

    var geminiCost: ProviderCost? {
        // Single model API - return all costs as Gemini if model is gemini
        if model?.contains("gemini") == true {
            return ProviderCost(tokens: totalTokens, cost: estimatedCost)
        }
        return nil
    }

    var formattedCost: String {
        String(format: "$%.2f", estimatedCost)
    }

    var formattedTotalTokens: String {
        formatNumber(totalTokens)
    }

    var formattedInputTokens: String {
        formatNumber(inputTokens)
    }

    var formattedOutputTokens: String {
        formatNumber(outputTokens)
    }

    private func formatNumber(_ num: Int) -> String {
        if num >= 1_000_000 {
            return String(format: "%.1fM", Double(num) / 1_000_000)
        } else if num >= 1_000 {
            return String(format: "%.1fK", Double(num) / 1_000)
        } else {
            return "\(num)"
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        timestamp = try container.decodeIfPresent(String.self, forKey: .timestamp)
        period = try container.decodeIfPresent(String.self, forKey: .period)
        model = try container.decodeIfPresent(String.self, forKey: .model)
        pricing = try container.decodeIfPresent(CostsPricing.self, forKey: .pricing)
        usage = try container.decodeIfPresent(CostsUsage.self, forKey: .usage)
        costs = try container.decodeIfPresent(CostsBreakdown.self, forKey: .costs)
        projections = try container.decodeIfPresent(CostsProjections.self, forKey: .projections)
    }
}

// MARK: - Costs Pricing
struct CostsPricing: Decodable {
    let inputPer1kTokens: Double
    let outputPer1kTokens: Double

    enum CodingKeys: String, CodingKey {
        case inputPer1kTokens, outputPer1kTokens
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        inputPer1kTokens = try container.decodeIfPresent(Double.self, forKey: .inputPer1kTokens) ?? 0
        outputPer1kTokens = try container.decodeIfPresent(Double.self, forKey: .outputPer1kTokens) ?? 0
    }
}

// MARK: - Costs Usage
struct CostsUsage: Decodable {
    let totalInputTokens: Int
    let totalOutputTokens: Int
    let totalCalls: Int

    enum CodingKeys: String, CodingKey {
        case totalInputTokens, totalOutputTokens, totalCalls
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        totalInputTokens = try container.decodeIfPresent(Int.self, forKey: .totalInputTokens) ?? 0
        totalOutputTokens = try container.decodeIfPresent(Int.self, forKey: .totalOutputTokens) ?? 0
        totalCalls = try container.decodeIfPresent(Int.self, forKey: .totalCalls) ?? 0
    }
}

// MARK: - Costs Breakdown
struct CostsBreakdown: Decodable {
    let inputCostUSD: Double
    let outputCostUSD: Double
    let totalCostUSD: Double
    let avgCostPerGame: Double?
    let avgCostPerTurn: Double?

    enum CodingKeys: String, CodingKey {
        case inputCostUSD, outputCostUSD, totalCostUSD, avgCostPerGame, avgCostPerTurn
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        inputCostUSD = try container.decodeIfPresent(Double.self, forKey: .inputCostUSD) ?? 0
        outputCostUSD = try container.decodeIfPresent(Double.self, forKey: .outputCostUSD) ?? 0
        totalCostUSD = try container.decodeIfPresent(Double.self, forKey: .totalCostUSD) ?? 0
        avgCostPerGame = try container.decodeIfPresent(Double.self, forKey: .avgCostPerGame)
        avgCostPerTurn = try container.decodeIfPresent(Double.self, forKey: .avgCostPerTurn)
    }
}

// MARK: - Costs Projections
struct CostsProjections: Decodable {
    let dailyAvgGames: Int?
    let projectedMonthlyCost: Double?
    let projectedYearlyCost: Double?

    enum CodingKeys: String, CodingKey {
        case dailyAvgGames, projectedMonthlyCost, projectedYearlyCost
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        dailyAvgGames = try container.decodeIfPresent(Int.self, forKey: .dailyAvgGames)
        projectedMonthlyCost = try container.decodeIfPresent(Double.self, forKey: .projectedMonthlyCost)
        projectedYearlyCost = try container.decodeIfPresent(Double.self, forKey: .projectedYearlyCost)
    }
}

// MARK: - Provider Cost (for backward compatibility)
struct ProviderCost: Decodable {
    let tokens: Int
    let cost: Double

    enum CodingKeys: String, CodingKey {
        case tokens, cost
    }

    var formattedCost: String {
        String(format: "$%.2f", cost)
    }

    var formattedTokens: String {
        if tokens >= 1_000_000 {
            return String(format: "%.1fM", Double(tokens) / 1_000_000)
        } else if tokens >= 1_000 {
            return String(format: "%.1fK", Double(tokens) / 1_000)
        } else {
            return "\(tokens)"
        }
    }

    // For manual initialization
    init(tokens: Int, cost: Double) {
        self.tokens = tokens
        self.cost = cost
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tokens = try container.decodeIfPresent(Int.self, forKey: .tokens) ?? 0
        cost = try container.decodeIfPresent(Double.self, forKey: .cost) ?? 0.0
    }
}
