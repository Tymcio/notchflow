import AppKit
import SwiftUI

@MainActor
struct AgentsTabView: View {
    @Bindable var appState: AppState

    /// Sessions waiting for you first, then running ones, then finished; newest first within each.
    private var sessions: [AgentSession] {
        AgentsTabView.ordered(appState.agentSessionManager.sessions)
    }

    static func ordered(_ sessions: [AgentSession]) -> [AgentSession] {
        func rank(_ session: AgentSession) -> Int {
            if session.needsAttention { return 0 }
            if session.phase == .running { return 1 }
            return 2
        }
        return sessions.enumerated()
            .sorted { lhs, rhs in
                let (l, r) = (rank(lhs.element), rank(rhs.element))
                return l == r ? lhs.offset < rhs.offset : l < r
            }
            .map(\.element)
    }

    private var accent: Color {
        appState.settings.selectedTheme.accent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !appState.hasAgentsAddon {
                lockedState
            } else {
                // Prompts waiting for you come first: below the usage cards they were often
                // pushed out of the island's height.
                if sessions.isEmpty {
                    emptyState
                } else {
                    sessionList
                }
                let _ = appState.agentUsageRevision
                if appState.settings.agentUsagePollingEnabled {
                    usageMeters
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .task(id: appState.hasAgentsAddon) {
            guard appState.hasAgentsAddon else { return }
            await appState.agentUsageMonitor.refresh(force: false)
        }
    }

    private var usageMeters: some View {
        AgentUsageMetersView(
            snapshots: appState.agentUsageMonitor.snapshots,
            isRefreshing: appState.agentUsageMonitor.isRefreshing
        ) {
            Task { await appState.agentUsageMonitor.refresh(force: true) }
        }
    }

    private var lockedState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(loc("Agents addon"), systemImage: "lock.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(IslandStyle.primaryText)
            Text(loc("Monitor Claude Code, Codex, Cursor, and more from the notch. One-time €14.90."))
                .font(.caption)
                .foregroundStyle(IslandStyle.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            AgentsIslandButton(
                title: loc("Open license activation"),
                systemImage: "key.fill",
                style: .accent(accent)
            ) {
                appState.openLicenseSettings()
            }
        }
        .padding(.top, 4)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(loc("No active agent sessions"))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(IslandStyle.primaryText)
            Text(loc("Connect agents in Settings → Integrations, then run Cursor Agent or Claude Code."))
                .font(.caption)
                .foregroundStyle(IslandStyle.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
            AgentsIslandButton(
                title: loc("Open Integrations"),
                systemImage: "puzzlepiece.extension.fill",
                style: .accent(accent)
            ) {
                appState.openIntegrationsSettings()
            }
        }
        .padding(.top, 4)
    }

    private var sessionList: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(loc("Active sessions"))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(IslandStyle.secondaryText)
                Spacer()
                Button {
                    appState.agentSessionManager.clearFinished()
                } label: {
                    Text(loc("Clear finished"))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(IslandStyle.secondaryText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.white.opacity(0.08))
                        )
                }
                .buttonStyle(.plain)
            }

            ForEach(sessions) { session in
                sessionRow(session)
            }
        }
    }

    @ViewBuilder
    private func sessionRow(_ session: AgentSession) -> some View {
        let needsAttention = session.needsAttention
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: session.agent.systemImage)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(needsAttention ? Color.orange : IslandStyle.primaryText)
                    .frame(width: 20, height: 20)

                VStack(alignment: .leading, spacing: 2) {
                    Text(session.agent.displayName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(IslandStyle.primaryText)
                        .lineLimit(1)
                    Text(phaseLabel(session.phase))
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(needsAttention ? Color.orange : IslandStyle.secondaryText)
                }

                Spacer(minLength: 0)

                Button {
                    appState.agentSessionManager.jump(to: session)
                } label: {
                    Image(systemName: "arrow.up.forward.app")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(IslandStyle.secondaryText)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
                .buttonStyle(.plain)
                .help(loc("Jump to agent"))
            }

            if let permission = session.permission {
                AgentPermissionPrompt(permission: permission) { decision in
                    appState.agentSessionManager.decidePermission(id: permission.id, decision: decision)
                }
                .id(permission.id)
            } else if let question = session.question {
                Text(question.prompt)
                    .font(.caption)
                    .foregroundStyle(IslandStyle.primaryText.opacity(0.9))
                    .lineLimit(3)
                FlowQuestionButtons(options: question.options, accent: accent) { optionID in
                    appState.agentSessionManager.answerQuestion(id: question.id, optionID: optionID)
                }
            } else if !session.detail.isEmpty {
                Text(AgentPromptText.status(session.detail))
                    .font(.caption2)
                    .foregroundStyle(IslandStyle.secondaryText)
                    .lineLimit(2)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(needsAttention ? 0.09 : 0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(needsAttention ? Color.orange.opacity(0.35) : Color.clear, lineWidth: 1)
        )
    }

    private func phaseLabel(_ phase: AgentSessionPhase) -> String {
        switch phase {
        case .running: loc("Running")
        case .waitingPermission: loc("Needs approval")
        case .waitingQuestion: loc("Waiting")
        case .done: loc("Done")
        case .error: loc("Error")
        }
    }
}

// MARK: - Permission prompt

/// The whole command with Deny / Allow. A long command scrolls, and Allow stays off until its
/// end has been on screen, so nothing is approved unseen.
private struct AgentPermissionPrompt: View {
    let permission: AgentPermissionRequest
    let onDecide: (AgentPermissionDecision) -> Void

    @State private var textHeight: CGFloat = 0
    @State private var hasSeenEnd = false

    private static let maxTextHeight: CGFloat = 150
    private static let scrollSpace = "agent-permission-text"

    private var overflows: Bool { textHeight > Self.maxTextHeight }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: permission.toolName)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(IslandStyle.secondaryText)
                ScrollView(.vertical, showsIndicators: overflows) {
                    Text(verbatim: AgentPromptText.full(permission))
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(IslandStyle.primaryText.opacity(0.95))
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background {
                            GeometryReader { proxy in
                                Color.clear.preference(
                                    key: PromptTextFrameKey.self,
                                    value: proxy.frame(in: .named(Self.scrollSpace))
                                )
                            }
                        }
                }
                .coordinateSpace(name: Self.scrollSpace)
                .frame(height: min(textHeight, Self.maxTextHeight))
                .onPreferenceChange(PromptTextFrameKey.self) { frame in
                    guard frame.height > 0 else { return }
                    textHeight = frame.height
                    if frame.maxY <= Self.maxTextHeight + 4 { hasSeenEnd = true }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.orange.opacity(0.12))
            )

            if !hasSeenEnd, overflows {
                Label(loc("Scroll to the end to allow"), systemImage: "arrow.down")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Color.orange)
            }

            HStack(spacing: 8) {
                AgentsIslandButton(
                    title: loc("Deny"),
                    systemImage: "xmark",
                    style: .destructive,
                    expands: true
                ) { onDecide(.deny) }
                AgentsIslandButton(
                    title: loc("Allow"),
                    systemImage: "checkmark",
                    style: .success,
                    expands: true
                ) { onDecide(.allow) }
                .disabled(!hasSeenEnd)
                .opacity(hasSeenEnd ? 1 : 0.4)
            }
        }
    }
}

private struct PromptTextFrameKey: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if next != .zero { value = next }
    }
}

// MARK: - Island buttons

private enum AgentsIslandButtonStyle {
    case accent(Color)
    case success
    case destructive
    case quiet

    var foreground: Color {
        switch self {
        case .accent, .success: Color.black.opacity(0.88)
        case .destructive: .white
        case .quiet: IslandStyle.primaryText
        }
    }

    @ViewBuilder
    var fill: some View {
        switch self {
        case .accent(let color):
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.95), color.opacity(0.75)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        case .success:
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.32, green: 0.82, blue: 0.48),
                            Color(red: 0.18, green: 0.68, blue: 0.36),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        case .destructive:
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.92, green: 0.34, blue: 0.34),
                            Color(red: 0.78, green: 0.18, blue: 0.22),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        case .quiet:
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.10))
        }
    }
}

private struct AgentsIslandButton: View {
    let title: String
    let systemImage: String
    let style: AgentsIslandButtonStyle
    var expands: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .bold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(style.foreground)
            .frame(maxWidth: expands ? .infinity : nil)
            .padding(.horizontal, expands ? 12 : 14)
            .padding(.vertical, 8)
            .background { style.fill }
        }
        .buttonStyle(.plain)
    }
}

private struct FlowQuestionButtons: View {
    let options: [AgentQuestionOption]
    let accent: Color
    let onSelect: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ForEach(Array(options.enumerated()), id: \.element.id) { index, option in
                Button {
                    onSelect(option.id)
                } label: {
                    HStack(spacing: 8) {
                        Text("\(index + 1)")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.black.opacity(0.85))
                            .frame(width: 18, height: 18)
                            .background(Circle().fill(accent.opacity(0.9)))
                        Text(option.label)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(IslandStyle.primaryText)
                            .lineLimit(2)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.white.opacity(0.08))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
