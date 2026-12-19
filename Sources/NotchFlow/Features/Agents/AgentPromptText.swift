import Foundation

/// What the island shows for an agent's command or status line.
enum AgentPromptText {
    /// The whole text of a permission prompt. Never shortened: the user is about to approve it.
    static func full(_ permission: AgentPermissionRequest) -> String {
        revealingInvisibles(permission.summary.isEmpty ? permission.toolName : permission.summary)
    }

    /// A status line may show just the file name, but only when the text is a lone path
    /// ("Write: /Users/me/app/main.swift"), never a command that merely contains one.
    static func status(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if isLonePath(trimmed) {
            return URL(fileURLWithPath: trimmed).lastPathComponent
        }
        if let separator = trimmed.range(of: ": ") {
            let path = String(trimmed[separator.upperBound...])
            if isLonePath(path) {
                return "\(trimmed[..<separator.lowerBound]): \(URL(fileURLWithPath: path).lastPathComponent)"
            }
        }
        return revealingInvisibles(trimmed)
    }

    private static func isLonePath(_ text: String) -> Bool {
        text.hasPrefix("/") && !text.contains(where: \.isWhitespace)
    }

    /// Writes control, zero-width and text-direction characters as ⟨U+XXXX⟩, so a command
    /// cannot look like a different one.
    private static func revealingInvisibles(_ text: String) -> String {
        var result = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            switch scalar.properties.generalCategory {
            case .control where scalar != "\n" && scalar != "\t", .format, .lineSeparator, .paragraphSeparator:
                result.append(contentsOf: String(format: "⟨U+%04X⟩", scalar.value).unicodeScalars)
            default:
                result.append(scalar)
            }
        }
        return String(result)
    }
}
