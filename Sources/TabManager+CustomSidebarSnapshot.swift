import CmuxNotifications
import CmuxSidebar
import Foundation

extension TabManager {
    /// Projects the current window's live workspace hierarchy for an interpreted sidebar.
    func customSidebarContextSnapshot(
        now: Date,
        unreadSnapshot: SidebarUnreadSnapshot
    ) -> CustomSidebarContextSnapshot {
        let selectedId = selectedTabId
        let workspaceSnapshots = tabs.enumerated().map { index, workspace in
            workspace.customSidebarWorkspaceSnapshot(
                index: index,
                selectedId: selectedId,
                unreadSnapshot: unreadSnapshot
            )
        }
        let memberCountByGroupId = Dictionary(grouping: tabs.compactMap(\.groupId), by: { $0 })
            .mapValues { $0.count }
        let groupSnapshots = workspaceGroups.enumerated().map { index, group in
            CustomSidebarWorkspaceGroupSnapshot(
                id: group.id,
                name: group.name,
                isCollapsed: group.isCollapsed,
                isPinned: group.isPinned,
                anchorWorkspaceId: group.anchorWorkspaceId,
                customColor: group.customColor,
                iconSymbol: group.iconSymbol,
                index: index,
                memberCount: memberCountByGroupId[group.id] ?? 0
            )
        }
        let selectedWorkspace = tabs.first { $0.id == selectedId }
        return CustomSidebarContextSnapshot(
            workspaces: workspaceSnapshots,
            selectedWorkspaceId: selectedId,
            selectedWorkspaceTitle: selectedWorkspace?.customTitle ?? selectedWorkspace?.title ?? "",
            totalUnreadCount: unreadSnapshot.totalUnreadCount,
            now: now,
            groups: groupSnapshots
        )
    }
}
