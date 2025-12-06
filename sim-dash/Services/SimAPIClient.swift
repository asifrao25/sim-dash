//
//  SimAPIClient.swift
//  sim-dash
//
//  Network layer for Simulation API
//

import Foundation
import SwiftUI

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case networkError(Error)
    case alreadyRunning(SimulationStatus)
    case notRunning

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .alreadyRunning:
            return "Simulation is already running"
        case .notRunning:
            return "No simulation is currently running"
        }
    }
}

// MARK: - API Client
@MainActor
class SimAPIClient: ObservableObject {
    static let shared = SimAPIClient()

    // Connection details from API doc
    private let baseURL = "http://100.113.137.34:3001"
    private let apiKey = "luddo_metrics_2024_secure_key"
    private let adminKey = "luddo_admin_master_2024"

    private init() {}

    // MARK: - Generic GET Request

    private func getRequest<T: Decodable>(
        endpoint: String,
        requiresAuth: Bool = true
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if requiresAuth {
            request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            // Debug: print raw response for games, stats, and costs endpoints
            if endpoint.contains("games") || endpoint.contains("stats") || endpoint.contains("costs") {
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("[SimDash API] Raw GET response for \(endpoint) (\(httpResponse.statusCode)): \(jsonString.prefix(1000))...")
                }
            }

            guard httpResponse.statusCode == 200 else {
                throw APIError.httpError(httpResponse.statusCode)
            }

            do {
                let decoder = JSONDecoder()
                return try decoder.decode(T.self, from: data)
            } catch {
                print("[SimDash API] GET Decoding error for \(endpoint): \(error)")
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    // MARK: - Generic POST Request

    private func postRequest<T: Decodable>(
        endpoint: String,
        body: [String: Any]? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if requiresAuth {
            request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        }

        if let body = body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } else {
            request.httpBody = "{}".data(using: .utf8)
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            // Debug: print raw response
            if let jsonString = String(data: data, encoding: .utf8) {
                print("[SimDash API] Raw response (\(httpResponse.statusCode)): \(jsonString)")
            }

            // Handle 409 Conflict (simulation already running)
            if httpResponse.statusCode == 409 {
                // Try to decode status from response
                if let status = try? JSONDecoder().decode(SimulationStatus.self, from: data) {
                    throw APIError.alreadyRunning(status)
                }
            }

            guard httpResponse.statusCode == 200 else {
                throw APIError.httpError(httpResponse.statusCode)
            }

            do {
                let decoder = JSONDecoder()
                return try decoder.decode(T.self, from: data)
            } catch {
                print("[SimDash API] Decoding error: \(error)")
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    // MARK: - Generic DELETE Request

    private func deleteRequest<T: Decodable>(endpoint: String) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        request.setValue(adminKey, forHTTPHeaderField: "X-Admin-Key")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                throw APIError.httpError(httpResponse.statusCode)
            }

            do {
                let decoder = JSONDecoder()
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    // MARK: - Simulation Endpoints

    /// POST /simulation/start - Start a new simulation
    func startSimulation(games: Int = 10, delayMs: Int = 500, provider: String = "mixed") async throws -> StartSimulationResponse {
        let body: [String: Any] = [
            "games": games,
            "delayMs": delayMs,
            "provider": provider
        ]
        return try await postRequest(endpoint: "/simulation/start", body: body)
    }

    /// POST /simulation/stop - Stop running simulation
    func stopSimulation() async throws -> StopSimulationResponse {
        print("[SimDash API] POST /simulation/stop")
        let response: StopSimulationResponse = try await postRequest(endpoint: "/simulation/stop")
        print("[SimDash API] Response: \(response)")
        return response
    }

    /// GET /simulation/status - Get current simulation status
    func simulationStatus() async throws -> SimulationStatus {
        try await getRequest(endpoint: "/simulation/status")
    }

    // MARK: - Health & Status Endpoints

    /// GET /health - Quick health check (no auth)
    func health() async throws -> HealthResponse {
        try await getRequest(endpoint: "/health", requiresAuth: false)
    }

    /// GET /status - Detailed server status
    func serverStatus() async throws -> ServerStatus {
        try await getRequest(endpoint: "/status", requiresAuth: false)
    }

    // MARK: - Live AI Stats Endpoints

    /// GET /liveai/stats - Aggregate AI performance statistics
    func liveAIStats(period: String = "all") async throws -> LiveAIStats {
        print("[SimDash API] GET /liveai/stats?period=\(period)")
        let response: LiveAIStats = try await getRequest(endpoint: "/liveai/stats?period=\(period)")
        print("[SimDash API] Stats response: totalGames=\(response.totalGames), completedGames=\(response.completedGames)")
        return response
    }

    /// GET /liveai/costs - Token usage and cost breakdown
    func liveAICosts(period: String = "month") async throws -> LiveAICosts {
        print("[SimDash API] GET /liveai/costs?period=\(period)")
        let response: LiveAICosts = try await getRequest(endpoint: "/liveai/costs?period=\(period)")
        print("[SimDash API] Costs response: totalTokens=\(response.totalTokens), estimatedCost=\(response.estimatedCost)")
        return response
    }

    /// GET /liveai/games/recent - Recent AI games
    func recentGames(limit: Int = 20, period: String = "all") async throws -> RecentGamesResponse {
        print("[SimDash API] GET /liveai/games/recent?limit=\(limit)&period=\(period)")
        let response: RecentGamesResponse = try await getRequest(endpoint: "/liveai/games/recent?limit=\(limit)&period=\(period)")
        print("[SimDash API] Games response: \(response.gamesArray.count) games")
        return response
    }

    // MARK: - AI Learning Endpoints

    /// GET /liveai/insights - Get current insights and tips
    func insights() async throws -> InsightsResponse {
        try await getRequest(endpoint: "/liveai/insights")
    }

    /// POST /liveai/insights/analyze - Trigger learning analysis
    func analyzeInsights(days: Int = 7) async throws -> AnalyzeResponse {
        try await postRequest(endpoint: "/liveai/insights/analyze?days=\(days)")
    }

    // MARK: - Custom Tips CRUD

    /// GET /liveai/tips - List all custom tips
    func listTips() async throws -> [CustomTip] {
        try await getRequest(endpoint: "/liveai/tips")
    }

    /// POST /liveai/tips - Create a new tip
    func createTip(text: String, category: String, priority: Int) async throws -> CustomTip {
        let body: [String: Any] = [
            "text": text,
            "category": category,
            "priority": priority
        ]
        return try await postRequest(endpoint: "/liveai/tips", body: body)
    }

    /// PUT /liveai/tips/:id - Update a tip
    func updateTip(id: Int, text: String? = nil, category: String? = nil, priority: Int? = nil, isActive: Bool? = nil) async throws -> CustomTip {
        guard let url = URL(string: baseURL + "/liveai/tips/\(id)") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")

        var body: [String: Any] = [:]
        if let text = text { body["text"] = text }
        if let category = category { body["category"] = category }
        if let priority = priority { body["priority"] = priority }
        if let isActive = isActive { body["isActive"] = isActive }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        return try JSONDecoder().decode(CustomTip.self, from: data)
    }

    /// DELETE /liveai/tips/:id - Delete a tip
    func deleteTip(id: Int) async throws {
        guard let url = URL(string: baseURL + "/liveai/tips/\(id)") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
    }

    /// POST /liveai/tips/:id/toggle - Toggle tip active status
    func toggleTip(id: Int) async throws -> CustomTip {
        try await postRequest(endpoint: "/liveai/tips/\(id)/toggle")
    }

    // MARK: - Admin Reset Endpoints

    /// DELETE /admin/reset/:type - Reset specific data type
    func reset(type: ResetType) async throws -> ResetResponse {
        try await deleteRequest(endpoint: "/admin/reset/\(type.rawValue)")
    }

    /// DELETE /admin/reset/all - Reset all data
    func resetAll() async throws -> ResetResponse {
        try await reset(type: .all)
    }
}
