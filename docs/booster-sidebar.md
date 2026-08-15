# Booster sidebar

Booster is a calm, group-preserving custom sidebar for coding-agent work. It
uses cmux's real groups, workspaces, order, pin/color state, surfaces, Git and
PR state, ports, unread state, and structured coding-agent lifecycle. It keeps
no parallel project or membership configuration.

The canonical source is
[`Examples/CustomSidebars/booster.swift`](../Examples/CustomSidebars/booster.swift).
The API audit and extension boundary are in
[`booster-sidebar-architecture.md`](booster-sidebar-architecture.md).

## Install

Booster needs the additive custom-sidebar projection included with this source
tree. cmux releases that predate the `groups` and structured `agents` context
fields can parse the file but cannot render its live hierarchy correctly.

Build this checkout with the normal development workflow, then install and
validate the interpreted file:

```bash
./scripts/setup.sh
./scripts/reload.sh --tag booster --launch
mkdir -p ~/.config/cmux/sidebars
cp Examples/CustomSidebars/booster.swift ~/.config/cmux/sidebars/booster.swift
CMUX_TAG=booster scripts/cmux-debug-cli.sh sidebar validate booster
CMUX_TAG=booster scripts/cmux-debug-cli.sh sidebar select booster
```

Custom sidebars are a beta feature. If Booster is not in the picker, enable
**Settings → Custom Sidebars**, then right-click the sidebar toggle and choose
**booster**. Saving the installed file hot-reloads the view.

## Return to the stock sidebar

Right-click the sidebar toggle and choose **Default Workspaces**. Disabling
**Settings → Custom Sidebars** also falls back to the stock sidebar while
preserving the Booster file and your selection for later.

## Phase 1 behavior

- Real group headers own collapse/expand, focus, pin, and new-workspace actions.
- The real anchor still determines group placement and focus, but Booster also
  renders it as a workspace row beneath the header so no task title is hidden.
- Workspace rows select real workspaces and use subtle color-tinted selection.
- Structured `needsInput` is warm and prominent; running, done, idle, unread,
  Git branch/dirty state, pins, PRs, and ports are progressively secondary.
- The compact header shows active agents and waiting workspaces. Its bell jumps
  to the next waiting workspace in current cmux order.
- Child surfaces appear only under the selected multi-surface workspace and
  focus the real surface when clicked.
- Directory paths stay available as hover help rather than permanent row text.
- Dragging uses cmux's existing `workspace.reorder` path and authoritative flat
  indices; no second ordering store is created.

## Known limitations

- Agent lifecycle currently has `unknown`, `running`, `idle`, and `needsInput`;
  it has no typed `error` or `completed` state. Booster only shows completion
  from cmux's existing workspace task status and does not infer errors.
- Browser surface kind is available, but the live browser URL is not exposed to
  interpreted sidebars. Browser rows therefore use the real surface title.
- Interpreted sidebars have no independent per-workspace disclosure state, so
  Booster discloses surfaces for the selected workspace only. Real group
  collapse state remains persisted by cmux.
- Context-menu creation exposes the reliable generic terminal/browser actions.
  Agent-specific creation, production URLs, and custom dev commands need later
  action/config work.
- Interpreted sidebar strings currently have no localization catalog. This is
  an existing platform limitation shared by the bundled examples.

## Roadmap

Phase 2 can add richer hover/context actions, agent workspace creation,
localhost/production/PR shortcuts, and small action presets. Phase 3 can add
richer typed agent state, team/subagent structure, templates, per-project
actions, and summaries. Phase 4 is the appropriate place for an Arc/Dia-style
global switcher and native command-palette/chrome changes; those are core UI
work rather than sidebar-only customization.
