//
//  HealthModels.swift
//  sim-dash
//
//  Models for health and server status
//

import Foundation

// MARK: - Health Response
struct HealthResponse: Codable {
    let status: String
    let timestamp: String?
    let uptime: Double?

    var isHealthy: Bool {
        status.lowercased() == "healthy"
    }

    var formattedUptime: String {
        guard let uptime = uptime else { return "N/A" }
        let hours = Int(uptime) / 3600
        let minutes = (Int(uptime) % 3600) / 60
        let seconds = Int(uptime) % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}

// MARK: - Server Status Response
struct ServerStatus: Codable {
    let status: String
    let timestamp: String?
    let uptime: Double?
    let version: String?
    let memory: MemoryInfo?
    let database: DatabaseInfo?
    let lifetime: LifetimeStats?

    var isHealthy: Bool {
        status.lowercased() == "healthy"
    }

    var formattedUptime: String {
        guard let uptime = uptime else { return "N/A" }
        let hours = Int(uptime) / 3600
        let minutes = (Int(uptime) % 3600) / 60

        if hours >= 24 {
            let days = hours / 24
            let remainingHours = hours % 24
            return "\(days)d \(remainingHours)h"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Memory Info
struct MemoryInfo: Codable {
    let heapUsed: Double
    let heapTotal: Double
    let external: Double
    let rss: Double

    var heapUsedMB: String {
        String(format: "%.1f MB", heapUsed)
    }

    var heapTotalMB: String {
        String(format: "%.1f MB", heapTotal)
    }

    var rssMB: String {
        String(format: "%.1f MB", rss)
    }

    var heapUsagePercent: Double {
        guard heapTotal > 0 else { return 0 }
        return (heapUsed / heapTotal) * 100
    }
}

// MARK: - Database Info
struct DatabaseInfo: Codable {
    let sizeBytes: Int
    let sizeMB: Double
    let tables: [String]

    var formattedSize: String {
        if sizeMB >= 1 {
            return String(format: "%.2f MB", sizeMB)
        } else {
            return "\(sizeBytes) bytes"
        }
    }

    var tableCount: Int {
        tables.count
    }
}

// MARK: - Lifetime Stats
struct LifetimeStats: Codable {
    let totalGames: Int
    let totalDecisions: Int
    let totalTokens: Int

    var formattedGames: String {
        formatNumber(totalGames)
    }

    var formattedDecisions: String {
        formatNumber(totalDecisions)
    }

    var formattedTokens: String {
        formatNumber(totalTokens)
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
