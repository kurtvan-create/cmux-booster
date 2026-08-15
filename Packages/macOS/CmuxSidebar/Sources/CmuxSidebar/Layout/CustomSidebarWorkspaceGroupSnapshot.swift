public import Foundation

/// One real cmux workspace group projected into a custom sidebar.
public struct CustomSidebarWorkspaceGroupSnapshot: Sendable, Equatable {
    /// The group's stable identity.
    public let id: UUID
    /// The group header's display name.
    public let name: String
    /// Whether member workspace rows are collapsed.
    public let isCollapsed: Bool
    /// Whether the group occupies the pinned top-level tier.
    public let isPinned: Bool
    /// The real workspace represented by the group header.
    public let anchorWorkspaceId: UUID
    /// The group's explicit color, if set.
    public let customColor: String?
    /// The group's explicit SF Symbol, if set.
    public let iconSymbol: String?
    /// The group's position in cmux's authoritative group order.
    public let index: Int
    /// The number of workspaces in the group, including its anchor.
    public let memberCount: Int

    /// Creates a workspace-group projection.
    ///
    /// - Parameters:
    ///   - id: The group's stable identity.
    ///   - name: The group header's display name.
    ///   - isCollapsed: Whether member rows are collapsed.
    ///   - isPinned: Whether the group occupies the pinned tier.
    ///   - anchorWorkspaceId: The workspace represented by the header.
    ///   - customColor: The explicit group color, when set.
    ///   - iconSymbol: The explicit SF Symbol, when set.
    ///   - index: The authoritative group-order index.
    ///   - memberCount: The number of group workspaces, including the anchor.
    public init(
        id: UUID,
        name: String,
        isCollapsed: Bool,
        isPinned: Bool,
        anchorWorkspaceId: UUID,
        customColor: String?,
        iconSymbol: String?,
        index: Int,
        memberCount: Int
    ) {
        self.id = id
        self.name = name
        self.isCollapsed = isCollapsed
        self.isPinned = isPinned
        self.anchorWorkspaceId = anchorWorkspaceId
        self.customColor = customColor
        self.iconSymbol = iconSymbol
        self.index = index
        self.memberCount = memberCount
    }
}
