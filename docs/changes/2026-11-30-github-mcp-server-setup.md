# Change: Setup Official github/github-mcp-server for GitHub Project #5 Management

- **ID:** `2026-11-30-github-mcp-server-setup`
- **Date:** 2026-11-30
- **Author:** Antigravity, for the project owner
- **Type:** configuration
- **Status:** completed

## Reason

Configure the official `github/github-mcp-server` via Homebrew with the `projects` toolset enabled so Antigravity, Claude Code, and VS Code / GitHub Copilot can manage GitHub Project #5, issues, and pull requests directly over MCP without storing plaintext tokens on disk.

## Acceptance criteria

- `github-mcp-server` is installed locally via Homebrew and verified via `--version`, `stdio --help`, and a live JSON-RPC `initialize` + `tools/list` smoke test exposing GitHub Projects tools.
- Non-secret launcher `scripts/run-github-mcp.sh` resolves `GITHUB_PERSONAL_ACCESS_TOKEN` dynamically from `gh auth token` and enables `projects` alongside `context`, `repos`, `issues`, and `pull_requests`.
- Antigravity global MCP configuration (`/Users/kays/.gemini/config/mcp_config.json`) and workspace adapters (`.mcp.json`, `.vscode/mcp.json`) are configured with zero hardcoded secrets.
- `grocery-github-project` skill, `AGENTS.md`, `docs/AGENT_WORKFLOW.md`, and `scripts/tests/test_agent_workflow_assets.py` document and test the MCP setup, and all validators/unit tests pass.

## Implementation Plan

1. Initialize this change record and create a tracking GitHub issue on Project #5 (`In progress`, `P1`, `S`).
2. Install `github-mcp-server` via Homebrew and inspect `--version` and `stdio --help` flags/toolsets.
3. Create `scripts/run-github-mcp.sh`, configure `/Users/kays/.gemini/config/mcp_config.json`, and add `.mcp.json` and `.vscode/mcp.json`.
4. Run an end-to-end MCP JSON-RPC `initialize` + `tools/list` smoke test over stdio and record exact exposed Projects tools.
5. Update `.agents/skills/grocery-github-project/SKILL.md`, `AGENTS.md`, `docs/AGENT_WORKFLOW.md`, and `scripts/tests/test_agent_workflow_assets.py`.
6. Finalize this record (`Status: completed`), run workflow tests and change-record coverage validation across both active records, and mark the tracking issue `Done` on Project #5.

## Changes

- **Installed `github/github-mcp-server` (`v2.3.0`):** Installed via `brew install github-mcp-server` (`/opt/homebrew/bin/github-mcp-server`, commit `c6b62954c062b3ad779f4e208716e09cb4a723e0`).
- **Created Non-Secret Stdio Launcher & Multi-Agent MCP Adapters:**
  - Added executable `scripts/run-github-mcp.sh` resolving `GITHUB_PERSONAL_ACCESS_TOKEN` dynamically from `gh auth token` (with `/opt/homebrew/bin` prepended to `PATH`) and defaulting `GITHUB_TOOLSETS="context,repos,issues,pull_requests,projects"`.
  - Configured machine-local Antigravity global MCP config at `/Users/kays/.gemini/config/mcp_config.json` (`mcpServers.github`) with dynamic `gh auth token` resolution and zero hardcoded secrets.
  - Added workspace MCP configs `.mcp.json` (Claude Code) and `.vscode/mcp.json` (VS Code / GitHub Copilot) backed by `scripts/run-github-mcp.sh`.
- **Updated Skill, Workflow Docs & Tests:**
  - Updated `.agents/skills/grocery-github-project/SKILL.md` with a **Tooling Priority** section prioritizing the `github` MCP server (`projects_get`, `projects_list`, `projects_write`) over the `gh` CLI fallback.
  - Updated `AGENTS.md` and `docs/AGENT_WORKFLOW.md` (added `### GitHub MCP Server Setup (\`github/github-mcp-server\`)` under Day-1 Developer Setup).
  - Extended `scripts/tests/test_agent_workflow_assets.py` to assert `scripts/run-github-mcp.sh` is executable and `.mcp.json` / `.vscode/mcp.json` are valid JSON with zero hardcoded token prefixes.
- **Tracked on GitHub Project #5:** Created `#44`, tracked it in `In progress`, and closed it as `Done` upon completion.

## Files

- `.agents/skills/grocery-github-project/SKILL.md`
- `.mcp.json`
- `.vscode/mcp.json`
- `AGENTS.md`
- `docs/AGENT_WORKFLOW.md`
- `docs/changes/2026-11-30-github-mcp-server-setup.md`
- `scripts/run-github-mcp.sh`
- `scripts/tests/test_agent_workflow_assets.py`

## Verification

- **Passed:** `brew install github-mcp-server` & `/opt/homebrew/bin/github-mcp-server --version` — installed `GitHub MCP Server Version: 2.3.0`.
- **Passed:** Stdio JSON-RPC `initialize` + `tools/list` smoke test against both `./scripts/run-github-mcp.sh` and `/Users/kays/.gemini/config/mcp_config.json` — both returned `serverInfo.name="github-mcp-server"`, `version="2.3.0"`, `46` tools including `projects_get`, `projects_list`, and `projects_write`.
- **Passed:** `bash -n scripts/run-github-mcp.sh` — exited 0.
- **Passed:** `python3 -m unittest discover -s scripts/tests -v` — Ran 18 tests, OK.
- **Passed:** `python3 scripts/validate_change_records.py --require-completed` — exited 0 (`3` change record files validated).
- **Passed:** Read-only `validate_diff_coverage` against all 17 modified/untracked paths from `git status --porcelain -uall` using both active change records (`2026-11-30-github-project-kanban-workflow.md` and `2026-11-30-github-mcp-server-setup.md`) — `is_valid=True`, `errors=[]` (`17/17` paths covered).
- **Passed:** `/Users/kays/.gemini/config/mcp_config.json` validated as JSON with zero literal token prefixes (`ghp_`, `gho_`, `github_pat_`).
- **Passed:** `git diff --check` — exited 0; `git diff --name-only lib/ test/` — empty output.
- **Not Run:** `flutter analyze` and `flutter test` — not run because zero Dart/Flutter source, test, or `pubspec.yaml` files were modified.

## Related artifacts

- GitHub Project #5: `https://github.com/users/KayesAshfaQ/projects/5`
- Tracking GitHub Issue: `#44` (`https://github.com/KayesAshfaQ/grocery_planner_app/issues/44`, `CLOSED`, Project #5 `Done`)
- Machine-local Antigravity MCP config (outside repository): `/Users/kays/.gemini/config/mcp_config.json`
- Companion uncommitted workflow record: `docs/changes/2026-11-30-github-project-kanban-workflow.md`

## Handoff

- Both `docs/changes/2026-11-30-github-project-kanban-workflow.md` and `docs/changes/2026-11-30-github-mcp-server-setup.md` jointly cover all 17 uncommitted files in the working tree on `master`.
- Reload or refresh MCP Servers in Antigravity (`Additional Options (...) > MCP Servers` or start a new session) to activate the `github` MCP server tools.
- Next action: stage and commit with both `Change-Record:` trailers (or commit each group separately):
  ```bash
  git add -A && git commit -m "docs(workflow): integrate GitHub Project #5 Kanban sync and GitHub MCP server setup" \
    -m "Change-Record: docs/changes/2026-11-30-github-project-kanban-workflow.md" \
    -m "Change-Record: docs/changes/2026-11-30-github-mcp-server-setup.md"
  ```
