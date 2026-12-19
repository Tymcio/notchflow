import AppKit
import SwiftUI

/// What the right wing offers for an agent session.
enum IdleAgentControl: Equatable {
    /// The prompt is answered in the island: open it there, with the whole command.
    case review
    /// The prompt is answered in the agent app.
    case jump
    case status

    static func forSession(needsAttention: Bool, showsNotchApproval: Bool) -> IdleAgentControl {
        guard needsAttention else { return .status }
        return showsNotchApproval ? .review : .jump
    }
}

struct IdleAgentSessionView: View {
    let activity: AgentSessionActivity
    let accent: Color
    let wingLayout: IdleWingLayout
    /// Opens the prompt in the island, or the agent app when it keeps its own prompts.
    var onOpen: (() -> Void)?
    var usageHint: AgentUsageIdleHint?

    private var needsAttention: Bool { activity.needsAttention }
    private var control: IdleAgentControl {
        .forSession(needsAttention: needsAttention, showsNotchApproval: activity.showsNotchApproval)
    }

    var body: some View {
        IdleWingContainer(
            wingLayout: wingLayout,
            leading: {
                // Keep label in the visible petal — slot includes notch overlap on the trailing edge.
                HStack(spacing: 3) {
                    ZStack {
                        if needsAttention {
                            PulseHaloView(
                                color: Color.orange.opacity(0.32),
                                minDiameter: 13,
                                maxDiameter: 18,
                                duration: 0.7
                            )
                            .frame(width: 18, height: 18)
                        }
                        Image(systemName: activity.agent.systemImage)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(needsAttention ? Color.orange : accent)
                    }
                    .frame(width: 13, height: 13)

                    Text(activity.agent.compactDisplayName)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(IslandStyle.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .padding(.leading, 5)
                .padding(.trailing, NotchFlowConstants.idleWingInnerOverlap)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { onOpen?() }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(activity.agent.displayName)
                .accessibilityAddTraits(.isButton)
            },
            trailing: {
                Group {
                    if control == .review {
                        // No Allow / Deny here: the wing has no room for the command, and
                        // nobody should approve one they have not read.
                        attentionButton(systemImage: "eye.fill", label: loc("Review command"))
                    } else if control == .jump {
                        // Cursor-style: approve in the agent — offer an obvious jump control.
                        attentionButton(systemImage: "arrow.up.forward.app", label: loc("Jump to agent"))
                    } else if let hint = usageHint {
                        remainingBadge(hint)
                            .padding(.trailing, 10)
                    } else {
                        AgentTypingIndicator(color: accent)
                            .padding(.trailing, 10)
                            .accessibilityLabel(loc("Working…"))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { onOpen?() }
            }
        )
    }

    private func remainingBadge(_ hint: AgentUsageIdleHint) -> some View {
        let color: Color = {
            switch hint.tightness {
            case .normal: accent
            case .warning: Color.orange
            case .critical: Color.red
            }
        }()
        return Text(locFormat("%lld%%", hint.remainingPercent))
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                Capsule(style: .continuous)
                    .fill(color.opacity(0.16))
            )
            .accessibilityLabel(locFormat("%lld percent left", hint.remainingPercent))
    }

    private func attentionButton(systemImage: String, label: String) -> some View {
        Button {
            onOpen?()
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.orange)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Color.orange.opacity(0.18)))
        }
        .buttonStyle(.plain)
        .padding(.trailing, 10)
        .accessibilityLabel(label)
        .help(label)
    }
}

/// Compact “agent is thinking / typing” indicator — not a music equalizer.
/// Animated by Core Animation (render server), static under Reduce Motion.
private struct AgentTypingIndicator: View {
    let color: Color

    var body: some View {
        TypingDotsView(color: color)
            .frame(width: TypingDotsLayerView.intrinsicWidth, height: 10)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.08))
            )
    }
}

enum IdleAgentMetrics {
    /// Room for icon + "Cursor" / "Claude" without sliding under the cutout.
    @MainActor
    static var preferredLeftWingWidth: CGFloat { 72 }

    /// Right petal widens for the review or jump control.
    @MainActor
    static func preferredRightWingWidth(needsAttention: Bool) -> CGFloat? {
        guard needsAttention else { return nil }
        let total = NotchFlowConstants.idleWingInnerOverlap + 56
        return min(
            max(NotchFlowConstants.idleWingProtrusion, CGFloat(total)),
            NotchFlowConstants.maxIdleCallWingWidth
        )
    }
}
