public import Foundation

/// One structured coding-agent lifecycle projected into a custom sidebar.
///
/// Values come from cmux's agent hook registry, not terminal-title matching.
/// `stateRawValue` is one of `unknown`, `running`, `idle`, or `needsInput`.
public struct CustomSidebarAgentSnapshot: Sendable, Equatable {
    /// The stable cmux lifecycle key, such as `claude_code` or `codex`.
    public let key: String
    /// The user-facing agent name from cmux's coding-agent catalog.
    public let displayName: String
    /// The raw structured lifecycle value.
    public let stateRawValue: String
    /// The real surface that owns this lifecycle record.
    public let surfaceId: UUID

    /// Creates a structured agent projection.
    ///
    /// - Parameters:
    ///   - key: The stable cmux lifecycle key.
    ///   - displayName: The catalog-backed user-facing agent name.
    ///   - stateRawValue: The structured lifecycle raw value.
    ///   - surfaceId: The surface that owns the lifecycle record.
    public init(key: String, displayName: String, stateRawValue: String, surfaceId: UUID) {
        self.key = key
        self.displayName = displayName
        self.stateRawValue = stateRawValue
        self.surfaceId = surfaceId
    }
}
