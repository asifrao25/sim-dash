//
//  InsightsModels.swift
//  sim-dash
//
//  Models for AI learning insights and custom tips
//

import Foundation

// MARK: - Insights Response
struct InsightsResponse: Codable {
    let status: String
    let insights: LearnedInsights?
    let customTips: [CustomTip]?
    let promptAddition: String?

    var isActive: Bool {
        status.lowercased() == "active"
    }

    var tipsArray: [CustomTip] {
        customTips ?? []
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        status = try container.decodeIfPresent(String.self, forKey: .status) ?? "inactive"
        insights = try container.decodeIfPresent(LearnedInsights.self, forKey: .insights)
        customTips = try container.decodeIfPresent([CustomTip].self, forKey: .customTips)
        promptAddition = try container.decodeIfPresent(String.self, forKey: .promptAddition)
    }
}

// MARK: - Learned Insights
struct LearnedInsights: Codable {
    let version: Int
    let gamesAnalyzed: Int
    let insights: InsightDetails?
    let providerInsights: [String: ProviderInsight]?

    var openAIInsight: ProviderInsight? {
        providerInsights?["openai"]
    }

    var geminiInsight: ProviderInsight? {
        providerInsights?["gemini"]
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 0
        gamesAnalyzed = try container.decodeIfPresent(Int.self, forKey: .gamesAnalyzed) ?? 0
        insights = try container.decodeIfPresent(InsightDetails.self, forKey: .insights)
        providerInsights = try container.decodeIfPresent([String: ProviderInsight].self, forKey: .providerInsights)
    }
}

// MARK: - Insight Details
struct InsightDetails: Codable {
    let generalTips: [String]?
    let colorStrategies: [String: String]?
    let situationalTips: [String: String]?

    var tipsArray: [String] {
        generalTips ?? []
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        generalTips = try container.decodeIfPresent([String].self, forKey: .generalTips)
        colorStrategies = try container.decodeIfPresent([String: String].self, forKey: .colorStrategies)
        situationalTips = try container.decodeIfPresent([String: String].self, forKey: .situationalTips)
    }
}

// MARK: - Provider Insight
struct ProviderInsight: Codable {
    let decisions: Int
    let parseSuccessRate: Int
    let avgResponseTimeMs: Int
    let winRate: Int

    var formattedDecisions: String {
        if decisions >= 1_000 {
            return String(format: "%.1fK", Double(decisions) / 1_000)
        }
        return "\(decisions)"
    }

    var formattedResponseTime: String {
        "\(avgResponseTimeMs)ms"
    }

    var formattedParseRate: String {
        "\(parseSuccessRate)%"
    }

    var formattedWinRate: String {
        "\(winRate)%"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        decisions = try container.decodeIfPresent(Int.self, forKey: .decisions) ?? 0
        parseSuccessRate = try container.decodeIfPresent(Int.self, forKey: .parseSuccessRate) ?? 0
        avgResponseTimeMs = try container.decodeIfPresent(Int.self, forKey: .avgResponseTimeMs) ?? 0
        winRate = try container.decodeIfPresent(Int.self, forKey: .winRate) ?? 0
    }
}

// MARK: - Custom Tip
struct CustomTip: Codable, Identifiable {
    let id: Int
    let tipText: String
    let category: String
    let priority: Int
    let isActive: Bool

    var categoryDisplayName: String {
        category.capitalized
    }

    var priorityStars: String {
        String(repeating: "★", count: min(priority / 3, 5))
    }
}

// MARK: - Create Tip Request
struct CreateTipRequest: Encodable {
    let text: String
    let category: String
    let priority: Int
}

// MARK: - Update Tip Request
struct UpdateTipRequest: Encodable {
    let text: String?
    let category: String?
    let priority: Int?
    let isActive: Bool?
}

// MARK: - Analyze Response
struct AnalyzeResponse: Codable {
    let status: String
    let message: String
    let insightId: Int?
    let version: Int?
    let gamesAnalyzed: Int?
    let tipsGenerated: Int?

    var isSuccess: Bool {
        status.lowercased() == "success"
    }
}

// MARK: - Tip Category
enum TipCategory: String, CaseIterable, Identifiable {
    case offense = "offense"
    case defense = "defense"
    case general = "general"
    case strategy = "strategy"

    var id: String { rawValue }

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .offense: return "flame.fill"
        case .defense: return "shield.fill"
        case .general: return "lightbulb.fill"
        case .strategy: return "brain.head.profile"
        }
    }
}
