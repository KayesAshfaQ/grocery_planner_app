---
name: grocery-github-project
description: Sync GitHub Issues and the Project #5 Kanban board after planning, during implementation, on PR review, and upon task completion alongside docs/changes/.
---

# Grocery GitHub Project Kanban Skill

## When to Use

Use this skill for every planned feature, bug fix, refactor, issue, or documentation/workflow task:
- **Immediately after planning** (Tier 1, Tier 2, or Tier 3) before implementation begins.
- **When starting work** or opening a PR (`In progress` -> `In review`).
- **Upon task completion** alongside finalizing `docs/changes/YYYY-MM-DD-<slug>.md` and living docs.

## Tooling Priority

1. **Preferred — `github` MCP Server** (`github/github-mcp-server`, `v2.3.0+` with `context,repos,issues,pull_requests,projects` toolsets):
   - Use `projects_list`, `projects_get`, and `projects_write` (alongside issue/PR MCP tools) when the `github` MCP server is active.
   - Configured locally via `brew install github-mcp-server` and [`scripts/run-github-mcp.sh`](../../../scripts/run-github-mcp.sh) (dynamic `gh auth token`, zero stored secrets) for Antigravity (`~/.gemini/config/mcp_config.json`), Claude Code (`.mcp.json`), and VS Code (`.vscode/mcp.json`).
2. **Fallback — `gh` CLI:** Use the `gh issue` / `gh project` commands below when MCP tools are unavailable or not yet reloaded.
3. **Offline Fallback:** Record pending Kanban transitions under `## Handoff`.

## Project #5 Reference

- **Repository:** `KayesAshfaQ/grocery_planner_app`
- **Project #5:** `https://github.com/users/KayesAshfaQ/projects/5` (Owner: `KayesAshfaQ`, Project ID: `PVT_kwHOAxod_M4BC9SN`)
- **Fields & Option IDs:**
  - `Status` (`PVTSSF_lAHOAxod_M4BC9SNzg1BHrM`):
    - `Backlog`: `f75ad846`
    - `Ready`: `61e4505c`
    - `In progress`: `47fc9ee4`
    - `In review`: `df73e18b`
    - `Done`: `98236657`
  - `Priority` (`PVTSSF_lAHOAxod_M4BC9SNzg1BHzY`): `P0` (`79628723`), `P1` (`0a877460`), `P2` (`da944a9c`)
  - `Size` (`PVTSSF_lAHOAxod_M4BC9SNzg1BHzc`): `XS` (`6c6483d2`), `S` (`f784b110`), `M` (`7515a9f1`), `L` (`817d0097`), `XL` (`db339eb2`)

## Mandatory Lifecycle (`Plan -> Kanban -> Implement -> Change Docs & Done`)

### 1. After Planning (Before Editing Code)
1. **Find or create the GitHub Issue:**
   - Check open issues first (`gh issue list --repo KayesAshfaQ/grocery_planner_app --state open`).
   - If no matching issue exists, create one (`gh issue create --repo KayesAshfaQ/grocery_planner_app ...`) with concise scope and acceptance criteria.
2. **Ensure the issue is on Project #5:**
   - Check `gh project item-list 5 --owner KayesAshfaQ --limit 100 --format json` or add it via:
     `gh project item-add 5 --owner KayesAshfaQ --url <issue-url> --format json`
3. **Set Kanban status and metadata:**
   - Set `Status` to `Ready` (`61e4505c`) if queued for later, or `In progress` (`47fc9ee4`) if starting immediately.
   - Set `Priority` and `Size` on new cards (`gh project item-edit ...`).
4. **Link in repository docs:**
   - Record `#<number>` and its URL under `## Related artifacts` in `docs/changes/YYYY-MM-DD-<slug>.md` (and in Tier 3 spec/plan headers).

### 2. During Implementation & PR Review
- Keep the card in `In progress` (`47fc9ee4`) and the change record at `Status: in_progress`.
- When opening a Pull Request awaiting review, move the Project #5 card to `In review` (`df73e18b`).

### 3. On Task Completion
1. Complete quality gates, set `Status: completed` in `docs/changes/YYYY-MM-DD-<slug>.md`, and sync living docs (`CHANGELOG.md`, `docs/FEATURES.md`, `docs/ROADMAP.md`, `docs/ARCHITECTURE.md`).
2. Move the Project #5 card `Status` to `Done` (`98236657`):
   ```bash
   gh project item-edit --project-id PVT_kwHOAxod_M4BC9SN \
     --id <ITEM_ID> --field-id PVTSSF_lAHOAxod_M4BC9SNzg1BHrM \
     --single-select-option-id 98236657
   ```
3. Close the linked issue with a completion comment citing the change record (and close the Milestone when all milestone issues are closed):
   ```bash
   gh issue close <NUM> --repo KayesAshfaQ/grocery_planner_app \
     --comment "Completed. See docs/changes/YYYY-MM-DD-<slug>.md."
   ```

## Offline or Restricted-Environment Fallback

If `gh` CLI is unavailable, unauthenticated, or offline:
- **Never fabricate** GitHub Project #5 or issue updates.
- Document the exact pending Kanban transition (issue creation/link, `Ready`/`In progress`/`Done` move, issue close) in `docs/changes/YYYY-MM-DD-<slug>.md` under `## Handoff` so it can be synced once online.
