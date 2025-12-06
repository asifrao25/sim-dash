//
//  ProgressBarComponents.swift
//  sim-dash
//
//  Progress bar components for rate limits and usage tracking
//

import SwiftUI

// MARK: - Rate Limit Progress Bar
struct RateLimitProgressBar: View {
    let title: String
    let current: Int
    let limit: Int
    let color: Color
    let showPercentage: Bool

    init(title: String, current: Int, limit: Int, color: Color, showPercentage: Bool = false) {
        self.title = title
        self.current = current
        self.limit = limit
        self.color = color
        self.showPercentage = showPercentage
    }

    var percentage: Double {
        guard limit > 0 else { return 0 }
        return Double(current) / Double(limit)
    }

    var statusColor: Color {
        if percentage < 0.5 { return .success }
        else if percentage < 0.8 { return .warning }
        else { return .error }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(formatNumber(current)) / \(formatNumber(limit))")
                    .font(.caption)
                    .fontWeight(.medium)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.2))

                    // Progress fill
                    RoundedRectangle(cornerRadius: 4)
                        .fill(statusColor)
                        .frame(width: geo.size.width * min(percentage, 1.0))
                        .animation(.easeInOut(duration: 0.5), value: percentage)
                }
            }
            .frame(height: 8)

            if showPercentage {
                Text("\(Int(percentage * 100))% used")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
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
}

// MARK: - Provider Rate Limits Card
struct ProviderRateLimitsCard: View {
    let provider: String
    let requestsUsed: Int
    let requestsLimit: Int
    let tokensUsed: Int
    let tokensLimit: Int
    let color: Color
    let resetTime: String?

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: provider == "OpenAI" ? "wand.and.stars" : "sparkles")
                        .font(.title3)
                        .foregroundStyle(color)

                    Text("\(provider) Rate Limits")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Spacer()

                    if let reset = resetTime {
                        Text("Reset: \(reset)")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }

                RateLimitProgressBar(
                    title: "Requests/min",
                    current: requestsUsed,
                    limit: requestsLimit,
                    color: color,
                    showPercentage: false
                )

                RateLimitProgressBar(
                    title: "Tokens/min",
                    current: tokensUsed,
                    limit: tokensLimit,
                    color: color,
                    showPercentage: false
                )
            }
        }
    }
}

// MARK: - Daily Usage Card
struct DailyUsageCard: View {
    let tokensToday: Int
    let dailyLimit: Int

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.title3)
                        .foregroundStyle(.orange)

                    Text("Daily Token Usage")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Spacer()

                    Text("OpenAI TPD")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }

                RateLimitProgressBar(
                    title: "Tokens Today",
                    current: tokensToday,
                    limit: dailyLimit,
                    color: .orange,
                    showPercentage: true
                )
            }
        }
    }
}

// MARK: - Compact Progress Bar
struct CompactProgressBar: View {
    let value: Double
    let color: Color
    let height: CGFloat

    init(value: Double, color: Color, height: CGFloat = 6) {
        self.value = value
        self.color = color
        self.height = height
    }

    var statusColor: Color {
        if value < 0.5 { return .success }
        else if value < 0.8 { return .warning }
        else { return .error }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(color.opacity(0.2))

                RoundedRectangle(cornerRadius: height / 2)
                    .fill(statusColor)
                    .frame(width: geo.size.width * min(value, 1.0))
                    .animation(.easeInOut(duration: 0.5), value: value)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Token Breakdown Card
struct TokenBreakdownCard: View {
    let inputTokens: Int
    let outputTokens: Int
    let totalTokens: Int
    let color: Color

    var inputPercentage: Double {
        guard totalTokens > 0 else { return 0 }
        return Double(inputTokens) / Double(totalTokens)
    }

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "character.cursor.ibeam")
                        .font(.title3)
                        .foregroundStyle(color)

                    Text("Token Breakdown")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Spacer()

                    Text(formatNumber(totalTokens) + " total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // Stacked bar
                GeometryReader { geo in
                    HStack(spacing: 0) {
                        // Input tokens
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.controlBlue)
                            .frame(width: geo.size.width * inputPercentage)

                        // Output tokens
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gamesOrange)
                    }
                }
                .frame(height: 12)

                // Legend
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.controlBlue)
                            .frame(width: 8, height: 8)
                        Text("Input: \(formatNumber(inputTokens))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.gamesOrange)
                            .frame(width: 8, height: 8)
                        Text("Output: \(formatNumber(outputTokens))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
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
}

// MARK: - Cost Comparison Card
struct CostComparisonCard: View {
    let openAICost: Double
    let geminiCost: Double
    let totalCost: Double

    var openAIPercentage: Double {
        guard totalCost > 0 else { return 0.5 }
        return openAICost / totalCost
    }

    var body: some View {
        CardContainer {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.green)

                    Text("Cost by Provider")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Spacer()

                    Text(String(format: "$%.2f", totalCost))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                }

                // Stacked bar
                GeometryReader { geo in
                    HStack(spacing: 2) {
                        // OpenAI
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gamesOrange)
                            .frame(width: max(geo.size.width * openAIPercentage - 1, 0))

                        // Gemini
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.analyticsIndigo)
                    }
                }
                .frame(height: 16)

                // Legend
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.gamesOrange)
                            .frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("OpenAI")
                                .font(.caption)
                                .fontWeight(.medium)
                            Text(String(format: "$%.2f", openAICost))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.analyticsIndigo)
                            .frame(width: 8, height: 8)
                        VStack(alignment: .trailing, spacing: 0) {
                            Text("Gemini")
                                .font(.caption)
                                .fontWeight(.medium)
                            Text(String(format: "$%.2f", geminiCost))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#Preview("Progress Bars") {
    ScrollView {
        VStack(spacing: 20) {
            ProviderRateLimitsCard(
                provider: "OpenAI",
                requestsUsed: 2500,
                requestsLimit: 5000,
                tokensUsed: 1_500_000,
                tokensLimit: 2_000_000,
                color: .gamesOrange,
                resetTime: "12ms"
            )

            ProviderRateLimitsCard(
                provider: "Gemini",
                requestsUsed: 150,
                requestsLimit: 2000,
                tokensUsed: 500_000,
                tokensLimit: 4_000_000,
                color: .analyticsIndigo,
                resetTime: nil
            )

            DailyUsageCard(
                tokensToday: 5_000_000,
                dailyLimit: 20_000_000
            )

            TokenBreakdownCard(
                inputTokens: 350_000,
                outputTokens: 110_000,
                totalTokens: 460_000,
                color: .analyticsIndigo
            )

            CostComparisonCard(
                openAICost: 2.59,
                geminiCost: 0.83,
                totalCost: 3.42
            )
        }
        .padding()
    }
}
