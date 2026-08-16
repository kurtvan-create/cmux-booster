public import Foundation

/// One surface (terminal/browser/etc. tab) projected for the custom-sidebar
/// interpreter context, in the order it appears inside its workspace.
///
/// The app builds this by walking a workspace's bonsplit panes; the
/// interpreter data-context builder maps it to the `tabs[i]` value object.
/// Optional fields are `nil` when absent so interpreted `if let` / ternary
/// truthiness behaves; `nil` and empty strings are both treated as absent.
public struct CustomSidebarSurfaceSnapshot: Sendable, Equatable {
    /// The panel identifier, projected to the interpreter `tabs[i].id` string.
    public let panelId: UUID
    /// The surface title (`tabs[i].title`).
    public let title: String
    /// Whether this surface is the workspace's focused panel (`tabs[i].focused`).
    public let isFocused: Bool
    /// Whether the surface's panel is pinned (`tabs[i].pinned`).
    public let isPinned: Bool
    /// The surface's working directory, or `nil`/empty when unknown
    /// (`tabs[i].directory`).
    public let directory: String?
    /// The surface's git branch name when known (`tabs[i].branch`).
    public let gitBranch: String?
    /// Whether the surface's git branch has uncommitted changes
    /// (`tabs[i].dirty`); meaningful only when ``gitBranch`` is non-nil.
    public let gitIsDirty: Bool
    /// The surface's listening ports, or empty when none (`tabs[i].ports`).
    public let listeningPorts: [Int]
    /// The real cmux surface kind (`tabs[i].kind`).
    public let kindRawValue: String
    /// Whether the surface carries unread attention (`tabs[i].unread`).
    public let unreadCount: Int
    /// Structured agent lifecycles owned by this surface (`tabs[i].agents`).
    public let agents: [CustomSidebarAgentSnapshot]

    /// Creates a surface snapshot from already-resolved leaf values.
    ///
    /// - Parameters:
    ///   - panelId: The real panel identifier.
    ///   - title: The surface title.
    ///   - isFocused: Whether this surface is focused.
    ///   - isPinned: Whether this surface is pinned.
    ///   - directory: The working directory, when known.
    ///   - gitBranch: The Git branch, when known.
    ///   - gitIsDirty: Whether that branch has uncommitted changes.
    ///   - listeningPorts: Ports attributed to this surface.
    ///   - kindRawValue: The real cmux surface kind.
    ///   - unreadCount: The projected unread indicator count.
    ///   - agents: Structured agent lifecycles owned by this surface.
    public init(
        panelId: UUID,
        title: String,
        isFocused: Bool,
        isPinned: Bool,
        directory: String?,
        gitBranch: String?,
        gitIsDirty: Bool,
        listeningPorts: [Int],
        kindRawValue: String = "unknown",
        unreadCount: Int = 0,
        agents: [CustomSidebarAgentSnapshot] = []
    ) {
        self.panelId = panelId
        self.title = title
        self.isFocused = isFocused
        self.isPinned = isPinned
        self.directory = directory
        self.gitBranch = gitBranch
        self.gitIsDirty = gitIsDirty
        self.listeningPorts = listeningPorts
        self.kindRawValue = kindRawValue
        self.unreadCount = unreadCount
        self.agents = agents
    }
}
