import CmuxNotifications
import CmuxSidebar
import Foundation

extension Workspace {
    /// Projects live workspace state into the custom-sidebar interpreter input snapshot.
    func customSidebarWorkspaceSnapshot(
        index: Int,
        selectedId: UUID?,
        unreadSnapshot: SidebarUnreadSnapshot
    ) -> CustomSidebarWorkspaceSnapshot {
        let focusedPanelId = focusedPanelId
        let firstBranch = sidebarGitBranchesInDisplayOrder().first
        let progress = self.progress.map {
            CustomSidebarWorkspaceSnapshot.Progress(value: $0.value, label: $0.label)
        }
        let remote = remoteDisplayTarget.map { target in
            CustomSidebarWorkspaceSnapshot.Remote(
                target: target,
                stateRawValue: remoteConnectionState.rawValue,
                isConnected: remoteConnectionState == .connected
            )
        }
        return CustomSidebarWorkspaceSnapshot(
            id: id,
            title: customTitle ?? title,
            isSelected: id == selectedId,
            isPinned: isPinned,
            index: index,
            directory: presentedCurrentDirectory ?? "",
            listeningPorts: listeningPorts,
            unreadCount: unreadSnapshot.unreadCount(forWorkspaceId: id),
            isUnread: unreadSnapshot.workspaceIsUnread(forWorkspaceId: id),
            surfaces: customSidebarSurfaceSnapshots(
                focusedPanelId: focusedPanelId,
                unreadSnapshot: unreadSnapshot
            ),
            surfaceCount: bonsplitController.allPaneIds.reduce(0) {
                $0 + bonsplitController.tabs(inPane: $1).count
            },
            customDescription: customDescription,
            customColor: customColor,
            gitBranch: firstBranch?.branch,
            gitIsDirty: firstBranch?.isDirty ?? false,
            pullRequestValues: customSidebarPullRequestValues(),
            progress: progress,
            latestConversationMessage: latestConversationMessage,
            latestSubmittedMessage: latestSubmittedMessage,
            latestSubmittedAt: latestSubmittedAt,
            remote: remote,
            groupId: groupId,
            taskStatusRawValue: effectiveTaskStatus.rawValue,
            agents: customSidebarAgentSnapshots()
        )
    }

    private func customSidebarSurfaceSnapshots(
        focusedPanelId: UUID?,
        unreadSnapshot: SidebarUnreadSnapshot
    ) -> [CustomSidebarSurfaceSnapshot] {
        var surfaces: [CustomSidebarSurfaceSnapshot] = []
        for paneId in bonsplitController.allPaneIds {
            for tab in bonsplitController.tabs(inPane: paneId) {
                guard let panelId = panelIdFromSurfaceId(tab.id) else { continue }
                guard let panel = panels[panelId] else { continue }
                let git = reportedPanelGitBranch(panelId: panelId)
                surfaces.append(
                    CustomSidebarSurfaceSnapshot(
                        panelId: panelId,
                        title: tab.title,
                        isFocused: panelId == focusedPanelId,
                        isPinned: pinnedPanelIds.contains(panelId),
                        directory: reportedPanelDirectory(panelId: panelId),
                        gitBranch: git?.branch,
                        gitIsDirty: git?.isDirty ?? false,
                        listeningPorts: surfaceListeningPorts[panelId] ?? [],
                        kindRawValue: surfaceKind(for: panel),
                        unreadCount: unreadSnapshot.hasVisibleNotificationIndicator(
                            forWorkspaceId: id,
                            surfaceId: panelId
                        ) || manualUnreadPanelIds.contains(panelId) ? 1 : 0,
                        agents: customSidebarAgentSnapshots(panelId: panelId)
                    )
                )
            }
        }
        return surfaces
    }

    private func customSidebarAgentSnapshots(panelId requestedPanelId: UUID? = nil) -> [CustomSidebarAgentSnapshot] {
        let panelIds = requestedPanelId.map { [$0] } ?? sidebarOrderedPanelIds()
        var snapshots: [CustomSidebarAgentSnapshot] = []
        for panelId in panelIds where panels[panelId] != nil {
            let states = agentLifecycleStatesByPanelId[panelId] ?? [:]
            for key in states.keys.sorted() where AgentHibernationLifecycleStatusKeys.isAllowed(key) {
                guard let state = states[key] else { continue }
                let catalogId = key == "claude_code" ? "claude" : key
                let displayName = CmuxTaskManagerCodingAgentDefinition.builtIns
                    .first(where: { $0.id == catalogId })?.displayName
                    ?? RestorableAgentKind(rawValue: catalogId)?.displayName
                    ?? key
                snapshots.append(CustomSidebarAgentSnapshot(
                    key: key,
                    displayName: displayName,
                    stateRawValue: state.rawValue,
                    surfaceId: panelId
                ))
            }
        }
        return snapshots
    }
}
