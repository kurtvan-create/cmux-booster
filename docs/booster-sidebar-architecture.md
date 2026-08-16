# Booster sidebar architecture

Audit baseline: cmux `main` at `8033c260b7825fa2934caabbde61928a63bf0a1d`
(2026-08-14).

Booster keeps cmux's existing model authoritative:

```text
WorkspaceGroup
  -> Workspace.groupId
    -> Bonsplit panes / surfaces
```

It adds no project taxonomy, membership file, pin store, or color store.

## Repository audit

| Concern | Current source of truth | Custom-sidebar status before Booster patch |
| --- | --- | --- |
| Groups | `TabManager.workspaceGroups` / `CmuxWorkspaces.WorkspaceGroup` | Not exposed |
| Membership | `Workspace.groupId` | Not exposed |
| Collapse | `WorkspaceGroup.isCollapsed`; persisted in the session; `workspace.group.collapse` / `.expand` | Command available, state not exposed |
| Ordering | `TabManager.tabs`; group runs are normalized anchor-first and contiguous | Flat `workspaces[].index`; `workspace.reorder` is available |
| Group ordering | Anchor position plus `workspaceGroups` order; `workspace.group.move` | Command available, state not exposed |
| Colors | `Workspace.customColor`; `WorkspaceGroup.customColor` (with built-in config fallback) | Workspace color only |
| Pinning | Independent `Workspace.isPinned` and `WorkspaceGroup.isPinned`; pinned top-level tier first | Workspace pin only |
| Selection | `TabManager.selectedTabId` | `selectedId` and `workspaces[].selected` |
| Surfaces | Bonsplit pane/tab order mapped back to real panel IDs | ID, title, focused, pinned, directory, git, ports; no kind or unread |
| Agent state | Structured hook lifecycle in `Workspace.agentLifecycleStatesByPanelId`: `unknown`, `running`, `idle`, `needsInput` | Not exposed |
| Needs input | Structured `.needsInput` lifecycle; agent notification categories feed unread/attention; task inference prioritizes needs-input | Unread count only; no reliable agent distinction |
| Latest prompt/message | `latestSubmittedMessage`, `latestSubmittedAt`, `latestConversationMessage` | Exposed |
| Git | Per-panel branches/dirty state ordered through `sidebarGitBranchesInDisplayOrder()` | Workspace first branch + dirty and per-surface branch + dirty |
| Pull requests | Per-panel PRs ordered through `sidebarPullRequestsInDisplayOrder()` | First PR plus all PR value objects |
| Ports | `surfaceListeningPorts` plus agent/remote ports aggregated into `listeningPorts` | Exposed per workspace and per surface |
| Browser surfaces | `BrowserPanel` / `PanelType.browser`; current URL is live panel state | Surface title only; kind and URL are not exposed |
| Actions | Interpreted `cmux(...)` routes through the real v2 command dispatcher | Any existing method can be invoked; string and integer params are reliable |

The public compiled `CmuxExtensionKit` snapshot is richer for surface kind and
surface unread state, and provides typed actions. It still does not expose
workspace groups, structured agent lifecycle, workspace dirty state, or browser
URLs. Moving directly to ExtensionKit would therefore not solve the hierarchy
requirement without the same host data work.

## Sidebar-only

The interpreted renderer can implement these without a compiled extension:

- native SwiftUI-style layout, semantic light/dark colors, SF Symbols, rounded
  selection backgrounds, tooltips, context menus, and hot reload;
- live workspace selection, workspace color/pin/unread state, directory tooltip,
  Git branch/dirty state, PR links, ports, progress, and latest prompt/message;
- real surface focusing through `surface.focus`;
- persisted workspace reorder through `Reorderable(..., move:
  "workspace.reorder")` when the rendered data stays in authoritative flat
  workspace order;
- group collapse/expand, group focus, and pin actions through existing
  `workspace.group.*` commands once group IDs and state are projected;
- a global attention count and "next waiting workspace" action once structured
  agent lifecycle is projected.

Booster deliberately renders the selected workspace's child surfaces instead
of maintaining a second disclosure-state database. Group collapse remains the
real cmux state.

## Extension required

A compiled ExtensionKit sidebar is appropriate for:

- independent `@State` disclosure for every workspace, input controls, popovers,
  sheets, richer hover behavior, keyboard shortcuts, and custom animation;
- fully custom drag/drop semantics and drop indicators rather than the
  interpreter's index-based `Reorderable` primitive;
- typed action results and visible failure handling;
- sandboxed helper processes or private persisted presentation preferences.

ExtensionKit still needs host/API additions before it can render cmux groups or
structured agent lifecycle. Phase 1 does not need a compiled extension.

## Core patch required

Current interpreted custom sidebars cannot faithfully preserve the existing
group hierarchy or distinguish a working agent from one waiting for input. The
small Phase 1 host patch is additive and projects existing values only:

- `groups[]` with ID, name, anchor, collapse, pin, order, color, and icon;
- `workspaces[].groupId` and effective cmux task status;
- structured `agents[]` per workspace and per surface, using cmux hook keys and
  lifecycle values;
- surface kind and unread state;
- aggregate active-agent and waiting-workspace counts.

The patch changes no persistence, membership, ordering, notification, Git, port,
or agent-detection logic. Existing `workspace.group.*`, `workspace.reorder`,
`workspace.select`, and `surface.focus` actions remain the mutation paths.

Still outside Phase 1 because cmux does not expose a clean source yet:

- a typed agent `error` lifecycle (the current lifecycle has no error case);
- a distinct agent `completed` lifecycle (Booster may show the existing
  workspace task status `done`, but does not invent agent completion);
- browser current URLs in interpreted sidebar surface data;
- a needs-input-specific native jump command (Booster cycles by selecting the
  next workspace whose projected lifecycle is `needsInput`);
- native command-palette layout customization. The existing palette already
  provides workspace navigation; an Arc/Dia-style visual rewrite is a later
  core UI project.

## Phase 1 implementation shape

`Examples/CustomSidebars/booster.swift` is the reviewable canonical source and
is installed as `~/.config/cmux/sidebars/booster.swift`. It renders the flat
authoritative workspace array once so `workspace.reorder` keeps global indices.
At each real anchor position it inserts the group header, then renders every
member—including the anchor workspace—as a child row unless the real group is
collapsed. This preserves cmux's anchor ordering without hiding a task title or
duplicating hierarchy state.

Status priority is:

```text
agent needsInput / workspace needs-attention
  -> workspace done
    -> agent running
      -> agent idle / ordinary workspace context
```

There is no text-title process guessing. Agent names come from structured cmux
lifecycle keys; unknown supported keys fall back to a readable key label.
