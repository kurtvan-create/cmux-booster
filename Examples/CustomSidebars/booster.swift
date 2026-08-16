func hasBranch(_ w) -> Bool {
  return w.branch != nil && w.branch != ""
}

func hasPR(_ w) -> Bool {
  return w.pr != nil && w.pr.url != nil && w.pr.url != ""
}

func workspaceTint(_ w) -> String {
  if w.color != nil && w.color != "" { return w.color }
  return "#777C86"
}

func groupTint(_ g) -> String {
  if g.color != nil && g.color != "" { return g.color }
  return "#7B8089"
}

func groupIcon(_ g) -> String {
  if g.icon != nil && g.icon != "" { return g.icon }
  return "folder"
}

func primaryAgentLabel(_ w) -> String {
  let waiting = w.agents.filter { $0.state == "needsInput" }
  if waiting.count > 0 { return waiting.first.label }
  let running = w.agents.filter { $0.state == "running" }
  if running.count > 0 { return running.first.label }
  let idle = w.agents.filter { $0.state == "idle" }
  if idle.count > 0 { return idle.first.label }
  if w.agents.count > 0 { return w.agents.first.label }
  return ""
}

func primaryAgentState(_ w) -> String {
  if w.agents.filter { $0.state == "needsInput" }.count > 0 { return "needsInput" }
  if w.agents.filter { $0.state == "running" }.count > 0 { return "running" }
  if w.agents.filter { $0.state == "idle" }.count > 0 { return "idle" }
  return "unknown"
}

func workspaceNeedsAttention(_ w) -> Bool {
  return w.needsInput || w.taskStatus == "needs-attention"
}

func workspaceIsDone(_ w) -> Bool {
  return w.taskStatus == "done"
}

func workspaceStatusText(_ w) -> String {
  let agent = primaryAgentLabel(w)
  let state = primaryAgentState(w)
  if w.needsInput && agent != "" { return "\(agent) · needs input" }
  if workspaceNeedsAttention(w) { return "Needs attention" }
  if workspaceIsDone(w) { return agent != "" ? "\(agent) · completed" : "Completed" }
  if state == "running" { return "\(agent) · working" }
  if state == "idle" { return "\(agent) · idle" }
  if hasBranch(w) && w.dirty == true { return "\(w.branch) · modified" }
  if hasBranch(w) { return w.branch }
  if w.portCount > 0 { return "localhost:\(w.ports.first)" }
  if w.tabCount == 1 { return "1 surface" }
  return "\(w.tabCount) surfaces"
}

func workspaceStatusColor(_ w) -> String {
  if workspaceNeedsAttention(w) { return "#D68146" }
  if workspaceIsDone(w) { return "#789184" }
  if primaryAgentState(w) == "running" { return "#65958A" }
  return "#8A8D94"
}

func workspaceStatusIcon(_ w) -> String {
  if workspaceNeedsAttention(w) { return "bell.fill" }
  if workspaceIsDone(w) { return "checkmark.circle.fill" }
  if primaryAgentState(w) == "running" { return "sparkles" }
  if primaryAgentLabel(w) != "" { return "circle" }
  if w.tabCount > 0 && w.tabs.first.kind == "browser" { return "globe" }
  return "terminal"
}

func rowFill(_ w) -> String {
  if w.selected { return workspaceTint(w) }
  if workspaceNeedsAttention(w) { return "#D68146" }
  return "#8A8D94"
}

func rowFillOpacity(_ w) -> Double {
  if w.selected { return 0.16 }
  if workspaceNeedsAttention(w) { return 0.08 }
  return 0.0
}

func selectedWorkspaceIndex(_ ws) -> Int {
  let selected = ws.filter { $0.selected }
  if selected.count > 0 { return selected.first.index }
  return -1
}

func nextAttentionId(_ waiting, _ currentIndex) -> String {
  let afterCurrent = waiting.filter { $0.index > currentIndex }
  if afterCurrent.count > 0 { return afterCurrent.first.id }
  if waiting.count > 0 { return waiting.first.id }
  return ""
}

func globalSummary(_ active, _ waiting, _ workspaceTotal) -> String {
  if waiting > 0 { return "\(active) active  ·  \(waiting) waiting" }
  if active > 0 { return "\(active) active" }
  if workspaceTotal == 1 { return "1 workspace" }
  return "\(workspaceTotal) workspaces"
}

func surfaceIcon(_ t) -> String {
  if t.kind == "browser" { return "globe" }
  if t.kind == "agentSession" { return "sparkles" }
  if t.kind == "markdown" { return "doc.richtext" }
  if t.kind == "project" { return "folder" }
  if t.kind == "terminal" { return "terminal" }
  return "rectangle.on.rectangle"
}

func surfaceAgentLabel(_ t) -> String {
  let waiting = t.agents.filter { $0.state == "needsInput" }
  if waiting.count > 0 { return "\(waiting.first.label) · needs input" }
  let running = t.agents.filter { $0.state == "running" }
  if running.count > 0 { return "\(running.first.label) · working" }
  let idle = t.agents.filter { $0.state == "idle" }
  if idle.count > 0 { return "\(idle.first.label) · idle" }
  return ""
}

func surfaceSubtitle(_ t) -> String {
  let agent = surfaceAgentLabel(t)
  if agent != "" { return agent }
  if t.branch != nil && t.branch != "" && t.dirty == true { return "\(t.branch) · modified" }
  if t.branch != nil && t.branch != "" { return t.branch }
  if t.ports.count > 0 { return "localhost:\(t.ports.first)" }
  if t.kind == "browser" { return "Browser" }
  if t.kind == "terminal" { return "Terminal" }
  return t.kind
}

func surfaceRow(_ t) -> some View {
  Button(action: { cmux("surface.focus", surface_id: t.id) }) {
    HStack(spacing: 7) {
      Spacer().frame(width: 22)
      Image(systemName: surfaceIcon(t))
        .font(.system(size: 10))
        .foregroundColor(t.needsInput ? "#D68146" : (t.focused ? "#6E8E88" : .tertiary))
        .frame(width: 14)
      VStack(alignment: .leading, spacing: 1) {
        Text(t.title)
          .font(.system(size: 11))
          .fontWeight(t.focused ? .semibold : .regular)
          .foregroundColor(t.focused ? .primary : .secondary)
          .lineLimit(1)
          .truncationMode(.tail)
        Text(surfaceSubtitle(t))
          .font(.system(size: 9))
          .foregroundColor(t.needsInput ? "#D68146" : .tertiary)
          .lineLimit(1)
          .truncationMode(.middle)
      }
      Spacer()
      if t.unread > 0 {
        Circle().frame(width: 5, height: 5).foregroundColor("#D68146")
      }
    }
    .padding(5)
    .background {
      RoundedRectangle(cornerRadius: 7)
        .foregroundColor("#7F858F")
        .opacity(t.focused ? 0.08 : 0.0)
    }
  }
  .help(t.directory != nil && t.directory != "" ? t.directory : t.title)
}

func workspaceRow(_ w, _ isGrouped) -> some View {
  Button(action: { cmux("workspace.select", workspace_id: w.id) }) {
    HStack(spacing: 8) {
      if isGrouped { Spacer().frame(width: 10) }
      Capsule()
        .frame(width: 2, height: 28)
        .foregroundColor(workspaceNeedsAttention(w) ? "#D68146" : workspaceTint(w))
        .opacity(w.selected || workspaceNeedsAttention(w) ? 0.95 : 0.38)
      Image(systemName: workspaceStatusIcon(w))
        .font(.system(size: 11))
        .foregroundColor(workspaceStatusColor(w))
        .frame(width: 15)
      VStack(alignment: .leading, spacing: 2) {
        Text(w.title)
          .font(.system(size: 12))
          .fontWeight(w.selected || workspaceNeedsAttention(w) ? .semibold : .regular)
          .foregroundColor(.primary)
          .lineLimit(1)
          .truncationMode(.tail)
        Text(workspaceStatusText(w))
          .font(.system(size: 9))
          .foregroundColor(workspaceStatusColor(w))
          .lineLimit(1)
          .truncationMode(.middle)
      }
      Spacer()
      if w.pinned {
        Image(systemName: "pin.fill").font(.system(size: 8)).foregroundColor(.tertiary)
      }
      if workspaceNeedsAttention(w) {
        Image(systemName: "bell.fill").font(.system(size: 10)).foregroundColor("#D68146")
      } else if workspaceIsDone(w) {
        Image(systemName: "checkmark").font(.system(size: 9)).foregroundColor("#789184")
      } else if w.isUnread {
        if w.unread > 0 {
          Text("\(w.unread)")
            .font(.system(size: 9, design: .monospaced))
            .fontWeight(.semibold)
            .foregroundColor("#D68146")
        } else {
          Circle().frame(width: 5, height: 5).foregroundColor("#D68146")
        }
      }
    }
    .padding(7)
    .background {
      RoundedRectangle(cornerRadius: 9)
        .foregroundColor(rowFill(w))
        .opacity(rowFillOpacity(w))
    }
  }
  .help(w.directory != "" ? w.directory : w.title)
  .contextMenu {
    Button("Select workspace") { cmux("workspace.select", workspace_id: w.id) }
    if w.pinned {
      Button("Unpin") { cmux("workspace.action", workspace_id: w.id, action: "unpin") }
    } else {
      Button("Pin") { cmux("workspace.action", workspace_id: w.id, action: "pin") }
    }
    Divider()
    Button("New Terminal") { cmux("surface.create", workspace_id: w.id, type: "terminal") }
    Button("New Browser") { cmux("surface.create", workspace_id: w.id, type: "browser") }
    if w.portCount > 0 {
      Button("Open localhost:\(w.ports.first)") { openURL("http://localhost:\(w.ports.first)") }
    }
    if hasPR(w) {
      Button("Open \(w.pr.label)") { openURL(w.pr.url) }
    }
  }
}

func workspaceBlock(_ w, _ isGrouped) -> some View {
  VStack(alignment: .leading, spacing: 1) {
    workspaceRow(w, isGrouped)
    if w.selected && w.tabCount > 1 {
      ForEach(w.tabs.prefix(8)) { tab in
        surfaceRow(tab)
      }
      if w.tabCount > 8 {
        Text("+\(w.tabCount - 8) more surfaces")
          .font(.system(size: 9))
          .foregroundColor(.tertiary)
          .padding(5)
      }
    }
  }
}

func groupHeader(_ g, _ allWorkspaces) -> some View {
  let members = allWorkspaces.filter { $0.groupId == g.id }
  let waiting = members.filter { workspaceNeedsAttention($0) }
  let active = members.filter { $0.activeAgentCount > 0 }
  let unread = members.filter { $0.isUnread }
  let selected = members.filter { $0.selected }
  HStack(spacing: 5) {
    if g.collapsed {
      Button(action: { cmux("workspace.group.expand", group_id: g.id) }) {
        Image(systemName: "chevron.right")
          .font(.system(size: 8))
          .foregroundColor(.tertiary)
          .frame(width: 12)
      }
    } else {
      Button(action: { cmux("workspace.group.collapse", group_id: g.id) }) {
        Image(systemName: "chevron.down")
          .font(.system(size: 8))
          .foregroundColor(.tertiary)
          .frame(width: 12)
      }
    }
    Button(action: { cmux("workspace.select", workspace_id: g.anchorWorkspaceId) }) {
      HStack(spacing: 7) {
        Image(systemName: groupIcon(g))
          .font(.system(size: 10))
          .foregroundColor(groupTint(g))
          .frame(width: 14)
        Text(g.name)
          .font(.system(size: 11))
          .fontWeight(.semibold)
          .foregroundColor(.secondary)
          .lineLimit(1)
          .truncationMode(.tail)
        Spacer()
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    if g.pinned {
      Image(systemName: "pin.fill").font(.system(size: 8)).foregroundColor(.tertiary)
    }
    if waiting.count > 0 {
      HStack(spacing: 3) {
        Image(systemName: "bell.fill").font(.system(size: 8))
        Text("\(waiting.count)").font(.system(size: 9, design: .monospaced))
      }
      .foregroundColor("#D68146")
    } else {
      if active.count > 0 {
        HStack(spacing: 3) {
          Image(systemName: "sparkles").font(.system(size: 8))
          Text("\(active.count)").font(.system(size: 9, design: .monospaced))
        }
        .foregroundColor("#65958A")
      }
      if unread.count > 0 {
        Circle()
          .frame(width: 5, height: 5)
          .foregroundColor("#D68146")
      }
    }
  }
  .padding(6)
  .background {
    RoundedRectangle(cornerRadius: 8)
      .foregroundColor(groupTint(g))
      .opacity(selected.count > 0 ? 0.10 : 0.0)
  }
  .help("\(g.name) · \(g.memberCount) workspaces")
  .contextMenu {
    Button("Focus group") { cmux("workspace.group.focus", group_id: g.id) }
    if g.collapsed {
      Button("Expand") { cmux("workspace.group.expand", group_id: g.id) }
    } else {
      Button("Collapse") { cmux("workspace.group.collapse", group_id: g.id) }
    }
    if g.pinned {
      Button("Unpin group") { cmux("workspace.group.unpin", group_id: g.id) }
    } else {
      Button("Pin group") { cmux("workspace.group.pin", group_id: g.id) }
    }
    Divider()
    Button("New workspace in group") { cmux("workspace.group.new_workspace", group_id: g.id) }
  }
}

VStack(alignment: .leading, spacing: 0) {
  let boundedWorkspaces = workspaces.prefix(80)
  let waitingWorkspaces = boundedWorkspaces.filter { workspaceNeedsAttention($0) }
  let currentIndex = selectedWorkspaceIndex(boundedWorkspaces)

  HStack(spacing: 8) {
    VStack(alignment: .leading, spacing: 2) {
      Text("Workspaces")
        .font(.system(size: 13))
        .fontWeight(.semibold)
      Text(globalSummary(activeAgentCount, waitingWorkspaces.count, workspaceCount))
        .font(.system(size: 9))
        .foregroundColor(waitingWorkspaceCount > 0 ? "#D68146" : .tertiary)
    }
    Spacer()
    if waitingWorkspaces.count > 0 {
      Button(action: {
        cmux("workspace.select", workspace_id: nextAttentionId(waitingWorkspaces, currentIndex))
      }) {
        HStack(spacing: 4) {
          Image(systemName: "bell.fill").font(.system(size: 10))
          Text("\(waitingWorkspaces.count)")
            .font(.system(size: 9, design: .monospaced))
            .fontWeight(.semibold)
        }
        .foregroundColor("#D68146")
        .padding(5)
        .background {
          RoundedRectangle(cornerRadius: 7)
            .foregroundColor("#D68146")
            .opacity(0.10)
        }
      }
      .help("Jump to the next workspace waiting for input")
    }
  }
  .padding(9)

  Divider().opacity(0.45)

  if boundedWorkspaces.count == 0 {
    VStack(spacing: 7) {
      Image(systemName: "rectangle.stack.badge.plus")
        .font(.system(size: 20))
        .foregroundColor(.tertiary)
      Text("No workspaces")
        .font(.system(size: 11))
        .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity)
    .padding(24)
  } else {
    ScrollView {
      LazyVStack(alignment: .leading, spacing: 2) {
        Reorderable(boundedWorkspaces, move: "workspace.reorder") { w in
          let matchingGroups = groups.filter { $0.id == w.groupId }
          if matchingGroups.count > 0 {
            let group = matchingGroups.first
            if group.anchorWorkspaceId == w.id {
              VStack(alignment: .leading, spacing: 1) {
                groupHeader(group, boundedWorkspaces)
                if !group.collapsed {
                  workspaceBlock(w, true)
                }
              }
            } else if !group.collapsed {
              workspaceBlock(w, true)
            } else {
              EmptyView()
            }
          } else {
            workspaceBlock(w, false)
          }
        }
      }
      .padding(6)
    }
  }
}
