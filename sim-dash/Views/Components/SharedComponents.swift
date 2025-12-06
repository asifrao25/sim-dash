//
//  SharedComponents.swift
//  sim-dash
//
//  Reusable UI components and design system
//

import SwiftUI

// MARK: - Color Extensions
extension Color {
    // Tab Colors
    static let controlBlue = Color(red: 0/255, green: 102/255, blue: 204/255)
    static let dashboardTeal = Color(red: 0/255, green: 166/255, blue: 147/255)
    static let gamesOrange = Color(red: 249/255, green: 115/255, blue: 22/255)
    static let analyticsIndigo = Color(red: 99/255, green: 102/255, blue: 241/255)
    static let learningPurple = Color(red: 139/255, green: 92/255, blue: 246/255)
    static let settingsPink = Color(red: 236/255, green: 72/255, blue: 153/255)

    // Status Colors
    static let success = Color(red: 34/255, green: 197/255, blue: 94/255)
    static let warning = Color(red: 245/255, green: 158/255, blue: 11/255)
    static let error = Color(red: 239/255, green: 68/255, blue: 68/255)

    // Background Colors
    static let cardBackground = Color(.systemGray6)
    static let darkCard = Color(.systemGray5)

    // Player Colors
    static let playerRed = Color.red
    static let playerBlue = Color.blue
    static let playerYellow = Color.yellow
    static let playerGreen = Color.green
}

// MARK: - Linear Gradient Extensions
extension LinearGradient {
    static let controlBlue = LinearGradient(
        colors: [Color.controlBlue, Color.controlBlue.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let dashboardTeal = LinearGradient(
        colors: [Color.dashboardTeal, Color.dashboardTeal.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let gamesOrange = LinearGradient(
        colors: [Color.gamesOrange, Color.gamesOrange.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let analyticsIndigo = LinearGradient(
        colors: [Color.analyticsIndigo, Color.analyticsIndigo.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let learningPurple = LinearGradient(
        colors: [Color.learningPurple, Color.learningPurple.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let settingsPink = LinearGradient(
        colors: [Color.settingsPink, Color.settingsPink.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Page Header
struct PageHeader: View {
    let title: String
    let subtitle: String?
    let color: Color
    let showLive: Bool

    init(title: String, subtitle: String? = nil, color: Color, showLive: Bool = true) {
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.showLive = showLive
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [color, color.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Decorative patterns
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.white.opacity(0.08))
                        .rotationEffect(.degrees(-15))
                        .offset(x: -20, y: 5)

                    Spacer()

                    Image(systemName: "cpu.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white.opacity(0.06))
                        .rotationEffect(.degrees(20))
                        .offset(x: 20, y: -5)
                }

                // Content
                HStack(spacing: 12) {
                    Color.clear.frame(width: 36, height: 36)

                    Spacer()

                    // Centered title
                    HStack(spacing: 8) {
                        Image(systemName: "cpu.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 1) {
                            Text(title)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)

                            if let subtitle = subtitle {
                                Text(subtitle)
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                        }
                    }

                    Spacer()

                    // Live indicator
                    if showLive {
                        LiveIndicator()
                            .scaleEffect(0.8)
                    } else {
                        Color.clear.frame(width: 36, height: 36)
                    }
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 56)
            .clipShape(RoundedCornerShape(corners: [.bottomLeft, .bottomRight], radius: 20))
            .shadow(color: color.opacity(0.25), radius: 8, x: 0, y: 4)
        }
        .background(
            color
                .ignoresSafeArea(edges: .top)
        )
    }
}

// MARK: - Rounded Corner Shape
struct RoundedCornerShape: Shape {
    var corners: UIRectCorner
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Page With Header
struct PageWithHeader<Content: View>: View {
    let title: String
    let subtitle: String?
    let color: Color
    let showLive: Bool
    @ViewBuilder let content: Content

    init(
        title: String,
        subtitle: String? = nil,
        color: Color,
        showLive: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.showLive = showLive
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(
                title: title,
                subtitle: subtitle,
                color: color,
                showLive: showLive
            )

            ScrollView {
                content
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 100)
            }
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let icon: String?

    init(_ title: String, icon: String? = nil) {
        self.title = title
        self.icon = icon
    }

    var body: some View {
        HStack(spacing: 8) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
}

// MARK: - Metric Card
struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let trend: Double?
    let subtitle: String?

    init(title: String, value: String, icon: String, color: Color, trend: Double? = nil, subtitle: String? = nil) {
        self.title = title
        self.value = value
        self.icon = icon
        self.color = color
        self.trend = trend
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)

                Spacer()

                if let trend = trend {
                    TrendBadge(value: trend)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)

                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .shadow(color: color.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Trend Badge
struct TrendBadge: View {
    let value: Double

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: value >= 0 ? "arrow.up.right" : "arrow.down.right")
                .font(.caption2)
            Text("\(abs(Int(value)))%")
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundStyle(value >= 0 ? Color.success : Color.error)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            (value >= 0 ? Color.success : Color.error).opacity(0.1)
        )
        .cornerRadius(8)
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let status: String
    let color: Color

    var body: some View {
        Text(status)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color)
            .cornerRadius(6)
    }
}

// MARK: - Live Indicator
struct LiveIndicator: View {
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.success)
                .frame(width: 8, height: 8)
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .animation(
                    .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                    value: isAnimating
                )

            Text("LIVE")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundStyle(Color.success)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.success.opacity(0.1))
        .cornerRadius(8)
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Loading View
struct LoadingView: View {
    let message: String

    init(_ message: String = "Loading...") {
        self.message = message
    }

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let retryAction: (() -> Void)?

    init(_ message: String, retryAction: (() -> Void)? = nil) {
        self.message = message
        self.retryAction = retryAction
    }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(Color.error)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if let retryAction = retryAction {
                Button(action: retryAction) {
                    Label("Retry", systemImage: "arrow.clockwise")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)

            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let label: String
    let value: String
    let icon: String?

    init(_ label: String, value: String, icon: String? = nil) {
        self.label = label
        self.value = value
        self.icon = icon
    }

    var body: some View {
        HStack {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(width: 24)
            }

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Card Container
struct CardContainer<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(16)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Gauge View
struct GaugeView: View {
    let value: Double
    let label: String
    let color: Color
    let maxValue: Double

    init(value: Double, label: String, color: Color, maxValue: Double = 100) {
        self.value = value
        self.label = label
        self.color = color
        self.maxValue = maxValue
    }

    var percentage: Double {
        min(value / maxValue, 1.0)
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 10)

                Circle()
                    .trim(from: 0, to: percentage)
                    .stroke(
                        color,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.8), value: percentage)

                VStack(spacing: 2) {
                    Text("\(Int(value))")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)

                    Text("%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 80, height: 80)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

// MARK: - Period Picker
struct PeriodPicker: View {
    @Binding var selected: GamePeriod
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            ForEach(GamePeriod.allCases) { period in
                Button {
                    selected = period
                    FeedbackManager.shared.selectionHaptic()
                } label: {
                    Text(period.displayName)
                        .font(.caption)
                        .fontWeight(selected == period ? .semibold : .regular)
                        .foregroundStyle(selected == period ? .white : .primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(selected == period ? color : Color.cardBackground)
                        .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - Preview
#Preview("Components") {
    ScrollView {
        VStack(spacing: 20) {
            PageHeader(
                title: "Control",
                subtitle: "Simulation Dashboard",
                color: .controlBlue
            )

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                MetricCard(title: "Games", value: "42", icon: "gamecontroller.fill", color: .gamesOrange, trend: 12.5)
                MetricCard(title: "Tokens", value: "156K", icon: "character.cursor.ibeam", color: .analyticsIndigo, trend: -5.2)
            }
            .padding(.horizontal)

            HStack {
                StatusBadge(status: "Running", color: Color.success)
                StatusBadge(status: "Idle", color: Color.secondary)
                LiveIndicator()
            }
            .padding(.horizontal)

            CardContainer {
                InfoRow("Status", value: "Running", icon: "play.circle.fill")
                Divider()
                InfoRow("Games", value: "5/10", icon: "gamecontroller.fill")
            }
            .padding(.horizontal)
        }
    }
}
