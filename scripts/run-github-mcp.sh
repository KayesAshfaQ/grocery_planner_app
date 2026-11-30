#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:${PATH}"

if ! command -v github-mcp-server >/dev/null 2>&1; then
  echo "Error: github-mcp-server not found on PATH. Install it with: brew install github-mcp-server" >&2
  exit 1
fi

if [ -z "${GITHUB_PERSONAL_ACCESS_TOKEN:-}" ]; then
  if ! command -v gh >/dev/null 2>&1; then
    echo "Error: gh CLI not found on PATH and GITHUB_PERSONAL_ACCESS_TOKEN is unset." >&2
    exit 1
  fi
  if ! GITHUB_PERSONAL_ACCESS_TOKEN="$(gh auth token 2>/dev/null)" || [ -z "${GITHUB_PERSONAL_ACCESS_TOKEN}" ]; then
    echo "Error: gh CLI is not authenticated. Run: gh auth login -s project" >&2
    exit 1
  fi
  export GITHUB_PERSONAL_ACCESS_TOKEN
fi

export GITHUB_TOOLSETS="${GITHUB_TOOLSETS:-context,repos,issues,pull_requests,projects}"

exec github-mcp-server stdio "$@"
