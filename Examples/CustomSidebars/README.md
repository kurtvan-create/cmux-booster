# Custom Sidebar Examples

These are vibe-coded cmux sidebars that run as interpreted SwiftUI-style files.
They do not need Xcode, signing, or a build step.

The examples intentionally keep their labels inline because interpreted
sidebars do not have a localization catalog yet.

Install one by copying it into your custom sidebar directory:

```bash
mkdir -p ~/.config/cmux/sidebars
cp Examples/CustomSidebars/status-board.swift ~/.config/cmux/sidebars/status-board.swift
cp Examples/CustomSidebars/finder.swift ~/.config/cmux/sidebars/finder.swift
cp Examples/CustomSidebars/booster.swift ~/.config/cmux/sidebars/booster.swift
```

Then enable **Settings -> Beta features -> Custom sidebars** and pick it from
the sidebar toggle button's right-click menu.

You can validate a copied sidebar with:

```bash
cmux sidebar validate status-board
cmux sidebar validate finder
cmux sidebar validate booster
```

## Included Sidebars

- `status-board.swift`: groups workspaces into urgent, review, progress,
  research, and done lanes using live PR, branch, progress, unread, and prompt
  signals.
- `finder.swift`: a macOS Finder-style workspace browser with a source list,
  selected workspace inspector, and tab list.
- `booster.swift`: a calm, group-preserving workspace manager with structured
  agent status, a global waiting count, Git context, and selected-workspace
  surface disclosure. It requires the additive context fields documented in
  [`docs/booster-sidebar.md`](../../docs/booster-sidebar.md).

See `docs/custom-sidebars.md` for the full authoring contract.
