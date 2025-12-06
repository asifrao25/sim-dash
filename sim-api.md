# Luddo AI Simulation API Documentation

Complete API reference for building an iOS simulation dashboard.

---

## Connection Details

### Tailscale Access (Remote)

| Property | Value |
|----------|-------|
| **Base URL** | `http://100.113.137.34:3001` |
| **Hostname** | `http://luddo:3001` |
| **Dashboard** | `http://100.113.137.34:3002` |

### Local Access

| Property | Value |
|----------|-------|
| **Base URL** | `http://localhost:3001` |
| **Dashboard** | `http://localhost:3002` |

---

## Authentication

### API Key (Required for most endpoints)

```
X-API-Key: luddo_metrics_2024_secure_key
```

Add this header to all authenticated requests:

```swift
var request = URLRequest(url: url)
request.setValue("luddo_metrics_2024_secure_key", forHTTPHeaderField: "X-API-Key")
```

### Admin Key (For reset operations)

```
X-Admin-Key: luddo_admin_master_2024
```

---

## AI Provider Keys

### OpenAI (GPT-4o-mini)

```
API Key: <YOUR_OPENAI_API_KEY>
Model: gpt-4o-mini
```

**Tier 2 Rate Limits:**
| Limit | Value |
|-------|-------|
| TPM (Tokens/Minute) | 2,000,000 |
| RPM (Requests/Minute) | 5,000 |
| TPD (Tokens/Day) | 20,000,000 |

### Gemini (gemini-2.0-flash)

```
API Key: <YOUR_GEMINI_API_KEY>
Model: gemini-2.0-flash
```

**Tier 1 Rate Limits:**
| Limit | Value |
|-------|-------|
| RPM (Requests/Minute) | 2,000 |
| TPM (Tokens/Minute) | 4,000,000 |
| RPD (Requests/Day) | Unlimited |

---

## Simulation Endpoints

### POST /simulation/start

Start a new AI vs AI simulation batch.

**URL:** `http://100.113.137.34:3001/simulation/start`

**Headers:**
```
Content-Type: application/json
X-API-Key: luddo_metrics_2024_secure_key
```

**Body:**
```json
{
  "games": 10,
  "delayMs": 500,
  "provider": "mixed"
}
```

| Parameter | Type | Default | Range | Description |
|-----------|------|---------|-------|-------------|
| `games` | number | 10 | 1-100 | Number of games to simulate |
| `delayMs` | number | 1000 | 50-2000 | Delay between turns (ms) |
| `provider` | string | "mixed" | openai/gemini/mixed | AI provider(s) to use |

**Provider Options:**
- `openai` - All 4 players use GPT-4o-mini
- `gemini` - All 4 players use Gemini 2.0 Flash
- `mixed` - GPT vs Gemini (Red/Yellow=GPT, Blue/Green=Gemini)

**Success Response (200):**
```json
{
  "success": true,
  "status": "started",
  "sessionId": "sim_62a7a049",
  "config": {
    "games": 10,
    "delayMs": 500,
    "provider": "mixed"
  }
}
```

**Already Running Response (409):**
```json
{
  "success": false,
  "error": "Simulation already running",
  "status": { /* current status object */ }
}
```

**Missing API Key Response (500):**
```json
{
  "success": false,
  "error": "OpenAI API key not configured (required for openai and mixed modes)"
}
```

---

### POST /simulation/stop

Stop the currently running simulation.

**URL:** `http://100.113.137.34:3001/simulation/stop`

**Headers:**
```
X-API-Key: luddo_metrics_2024_secure_key
```

**Success Response:**
```json
{
  "success": true,
  "status": "stopping",
  "gamesCompleted": 3
}
```

**Not Running Response:**
```json
{
  "success": true,
  "status": "not_running",
  "gamesCompleted": 0
}
```

---

### GET /simulation/status

Get current simulation status with rate limits and usage.

**URL:** `http://100.113.137.34:3001/simulation/status`

**Headers:**
```
X-API-Key: luddo_metrics_2024_secure_key
```

**Response:**
```json
{
  "success": true,
  "running": true,
  "currentGame": 2,
  "totalGames": 10,
  "currentTurn": 104,
  "tokensUsed": 158229,
  "estimatedCost": 0.118,
  "gamesCompleted": 1,
  "winners": {
    "red": 1,
    "blue": 0,
    "yellow": 0,
    "green": 0
  },
  "errors": 0,
  "startedAt": "2025-12-06T08:54:12.715Z",
  "provider": "mixed",
  "providerBreakdown": {
    "openai": 23,
    "gemini": 8
  },
  "rateLimit": {
    "limitRequests": 5000,
    "limitTokens": 2000000,
    "remainingRequests": 4999,
    "remainingTokens": 1999052,
    "resetRequests": "12ms",
    "resetTokens": "28ms",
    "lastUpdated": "2025-12-06T08:54:34.095Z"
  },
  "geminiRateLimit": {
    "requestsThisMinute": 8,
    "tokensThisMinute": 8490,
    "limitRpm": 2000,
    "limitTpm": 4000000,
    "minuteStartedAt": "2025-12-06T08:54:12.715Z",
    "lastUpdated": "2025-12-06T08:54:34.095Z"
  },
  "dailyUsage": {
    "requestsToday": 1234,
    "tokensToday": 456789,
    "dailyLimit": 20000000
  }
}
```

---

## Rate Limit Tracking Logic

### OpenAI Rate Limits

OpenAI exposes rate limits via response headers:
- `x-ratelimit-limit-requests` - Max requests per minute
- `x-ratelimit-limit-tokens` - Max tokens per minute
- `x-ratelimit-remaining-requests` - Remaining requests
- `x-ratelimit-remaining-tokens` - Remaining tokens
- `x-ratelimit-reset-requests` - Time until request limit resets
- `x-ratelimit-reset-tokens` - Time until token limit resets

**Daily Usage Calculation:**

```swift
// From dailyUsage in status response
let tokensUsedToday = status.dailyUsage.tokensToday
let dailyLimit = status.dailyUsage.dailyLimit  // 20,000,000
let percentage = (Double(tokensUsedToday) / Double(dailyLimit)) * 100
```

### Gemini Rate Limits

Gemini does NOT expose rate limit headers. We track locally:

**Per-Minute Tracking:**
```swift
// RPM (Requests Per Minute)
let rpmUsed = status.geminiRateLimit.requestsThisMinute
let rpmLimit = status.geminiRateLimit.limitRpm  // 2000
let rpmPercentage = (Double(rpmUsed) / Double(rpmLimit)) * 100

// TPM (Tokens Per Minute)
let tpmUsed = status.geminiRateLimit.tokensThisMinute
let tpmLimit = status.geminiRateLimit.limitTpm  // 4,000,000
let tpmPercentage = (Double(tpmUsed) / Double(tpmLimit)) * 100
```

**Minute Reset Logic:**
Counters reset when `(now - minuteStartedAt) >= 60 seconds`

### Color Coding

| Usage % | Color | Status |
|---------|-------|--------|
| 0-50% | Green | Healthy |
| 50-80% | Yellow | Moderate |
| 80-100% | Red | High |

```swift
func getStatusColor(percentage: Double) -> Color {
    if percentage < 50 { return .green }
    else if percentage < 80 { return .yellow }
    else { return .red }
}
```

---

## Health & Status Endpoints

### GET /health (No Auth)

Quick health check.

**URL:** `http://100.113.137.34:3001/health`

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2025-12-06T10:30:00.000Z",
  "uptime": 3600.5
}
```

### GET /status (No Auth)

Detailed server status with memory and database info.

**URL:** `http://100.113.137.34:3001/status`

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2025-12-06T10:30:00.000Z",
  "uptime": 3600.5,
  "version": "1.0.0",
  "memory": {
    "heapUsed": 45,
    "heapTotal": 67,
    "external": 2,
    "rss": 89
  },
  "database": {
    "sizeBytes": 5242880,
    "sizeMB": 5.0,
    "tables": ["sessions", "games", "liveai_decisions", "..."]
  },
  "lifetime": {
    "totalGames": 156,
    "totalDecisions": 12450,
    "totalTokens": 4567890
  }
}
```

---

## Live AI Stats Endpoints

### GET /liveai/stats

Get aggregate AI performance statistics.

**URL:** `http://100.113.137.34:3001/liveai/stats?period=all`

**Query Parameters:**
| Parameter | Type | Default | Options |
|-----------|------|---------|---------|
| `period` | string | "all" | all, today, week, month |

**Response:**
```json
{
  "totalGames": 156,
  "completedGames": 140,
  "completionRate": 89.7,
  "totalDecisions": 12450,
  "avgDecisionsPerGame": 89,
  "avgGameDuration": 245000,
  "winsByColor": {
    "red": 35,
    "blue": 38,
    "yellow": 32,
    "green": 35
  }
}
```

### GET /liveai/costs

Get token usage and cost breakdown.

**URL:** `http://100.113.137.34:3001/liveai/costs?period=month`

**Response:**
```json
{
  "period": "month",
  "totalTokens": 4567890,
  "inputTokens": 3456789,
  "outputTokens": 1111101,
  "estimatedCost": 3.42,
  "avgTokensPerDecision": 367,
  "byProvider": {
    "openai": {
      "tokens": 3456789,
      "cost": 2.59
    },
    "gemini": {
      "tokens": 1111101,
      "cost": 0.83
    }
  }
}
```

### GET /liveai/games/recent

Get recent AI games with outcomes.

**URL:** `http://100.113.137.34:3001/liveai/games/recent?limit=20`

**Response:**
```json
{
  "games": [
    {
      "id": "game_abc123",
      "startedAt": "2025-12-06T10:00:00.000Z",
      "endedAt": "2025-12-06T10:15:00.000Z",
      "duration": 900000,
      "totalTurns": 156,
      "winner": "blue",
      "winnerType": "gemini",
      "aiPlayers": ["red", "blue", "yellow", "green"],
      "isSimulation": true
    }
  ]
}
```

---

## AI Learning Endpoints

### GET /liveai/insights

Get current learned insights and custom tips.

**URL:** `http://100.113.137.34:3001/liveai/insights`

**Response:**
```json
{
  "status": "active",
  "insights": {
    "version": 15,
    "gamesAnalyzed": 140,
    "insights": {
      "generalTips": ["Prioritize getting tokens out of yard", "..."],
      "colorStrategies": {},
      "situationalTips": {}
    },
    "providerInsights": {
      "openai": {
        "decisions": 79705,
        "parseSuccessRate": 64,
        "avgResponseTimeMs": 437,
        "winRate": 89
      },
      "gemini": {
        "decisions": 709,
        "parseSuccessRate": 80,
        "avgResponseTimeMs": 287,
        "winRate": 0
      }
    }
  },
  "customTips": [
    {
      "id": 1,
      "tipText": "Always capture when possible",
      "category": "offense",
      "priority": 10,
      "isActive": true
    }
  ],
  "promptAddition": "/* Generated prompt text injected into AI */"
}
```

### POST /liveai/insights/analyze

Manually trigger learning analysis.

**URL:** `http://100.113.137.34:3001/liveai/insights/analyze?days=7`

**Response:**
```json
{
  "status": "success",
  "message": "Analysis complete. Analyzed 140 games from the last 7 days.",
  "insightId": 16,
  "version": 16,
  "gamesAnalyzed": 140,
  "tipsGenerated": 8
}
```

---

## Custom Tips Management

### GET /liveai/tips

List all custom tips.

**URL:** `http://100.113.137.34:3001/liveai/tips`

### POST /liveai/tips

Create a new tip.

**Body:**
```json
{
  "text": "Prioritize capturing opponent tokens near home",
  "category": "offense",
  "priority": 10
}
```

### PUT /liveai/tips/:id

Update a tip.

### DELETE /liveai/tips/:id

Delete a tip.

### POST /liveai/tips/:id/toggle

Toggle tip active status.

---

## Admin Reset Endpoints

**Note:** Requires `X-Admin-Key` header.

| Endpoint | Description |
|----------|-------------|
| `DELETE /admin/reset/all` | Reset all data |
| `DELETE /admin/reset/games` | Reset game data only |
| `DELETE /admin/reset/liveai` | Reset AI decisions/games |
| `DELETE /admin/reset/sessions` | Reset sessions |
| `DELETE /admin/reset/trends` | Reset hourly/daily stats |

---

## Swift Implementation Example

### SimulationAPI.swift

```swift
import Foundation

class SimulationAPI {
    private let baseURL = "http://100.113.137.34:3001"
    private let apiKey = "luddo_metrics_2024_secure_key"

    func getStatus() async throws -> SimulationStatus {
        var request = URLRequest(url: URL(string: "\(baseURL)/simulation/status")!)
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")

        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(SimulationStatus.self, from: data)
    }

    func startSimulation(games: Int, delayMs: Int, provider: String) async throws -> StartResponse {
        var request = URLRequest(url: URL(string: "\(baseURL)/simulation/start")!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["games": games, "delayMs": delayMs, "provider": provider] as [String : Any]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(StartResponse.self, from: data)
    }

    func stopSimulation() async throws -> StopResponse {
        var request = URLRequest(url: URL(string: "\(baseURL)/simulation/stop")!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")

        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(StopResponse.self, from: data)
    }
}
```

### Models.swift

```swift
struct SimulationStatus: Codable {
    let success: Bool
    let running: Bool
    let currentGame: Int?
    let totalGames: Int?
    let currentTurn: Int?
    let tokensUsed: Int?
    let estimatedCost: Double?
    let gamesCompleted: Int?
    let winners: [String: Int]?
    let errors: Int?
    let startedAt: String?
    let provider: String?
    let providerBreakdown: [String: Int]?
    let rateLimit: OpenAIRateLimit?
    let geminiRateLimit: GeminiRateLimit?
    let dailyUsage: DailyUsage?
}

struct OpenAIRateLimit: Codable {
    let limitRequests: Int
    let limitTokens: Int
    let remainingRequests: Int
    let remainingTokens: Int
    let resetRequests: String
    let resetTokens: String
    let lastUpdated: String?
}

struct GeminiRateLimit: Codable {
    let requestsThisMinute: Int
    let tokensThisMinute: Int
    let limitRpm: Int
    let limitTpm: Int
    let minuteStartedAt: String
    let lastUpdated: String?
}

struct DailyUsage: Codable {
    let requestsToday: Int
    let tokensToday: Int
    let dailyLimit: Int
}

struct StartResponse: Codable {
    let success: Bool
    let status: String?
    let sessionId: String?
    let error: String?
}

struct StopResponse: Codable {
    let success: Bool
    let status: String
    let gamesCompleted: Int
}
```

---

## Polling Strategy

For live updates, poll `/simulation/status` every 2-3 seconds while simulation is running:

```swift
class SimulationViewModel: ObservableObject {
    @Published var status: SimulationStatus?
    private var timer: Timer?

    func startPolling() {
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            Task {
                self.status = try? await SimulationAPI().getStatus()
            }
        }
    }

    func stopPolling() {
        timer?.invalidate()
    }
}
```

---

## Service Management

```bash
# Check API status
systemctl status luddo-api

# Restart API
systemctl restart luddo-api

# View logs
journalctl -u luddo-api -f

# Manual start with OpenAI key
cd /var/www/luddo/metrics-api
VITE_OPENAI_API_KEY="sk-..." node dist/server.js
```
