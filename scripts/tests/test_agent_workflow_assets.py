"""Unit tests for agent instructions, canonical skills, adapters, and workflow layout."""

from __future__ import annotations

import json
import os
import re
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]


class TestAgentWorkflowAssets(unittest.TestCase):
    def test_agents_md_exists_and_bounded(self) -> None:
        agents_md = REPO_ROOT / "AGENTS.md"
        self.assertTrue(agents_md.exists(), "Expected AGENTS.md to exist at repository root")
        content = agents_md.read_text(encoding="utf-8")
        lines = content.splitlines()
        self.assertLessEqual(
            len(lines), 160, f"AGENTS.md exceeds concise limit ({len(lines)} > 160 lines)"
        )

        for required in (
            "docs/changes/",
            "Change-Record:",
            "docs/superpowers/plans/",
            "Antigravity",
            "Clean Architecture",
            "Project #5",
            "Kanban",
        ):
            self.assertIn(required, content)

    def test_canonical_skills_exist_and_conform(self) -> None:
        canonical_skills = [
            "grocery-change-record",
            "grocery-feature-planning",
            "grocery-github-project",
            "grocery-debugging",
            "grocery-verification-handoff",
        ]
        skills_dir = REPO_ROOT / ".agents" / "skills"

        for skill_name in canonical_skills:
            skill_file = skills_dir / skill_name / "SKILL.md"
            self.assertTrue(skill_file.exists(), f"Skill file {skill_file} not found")

            content = skill_file.read_text(encoding="utf-8")
            lines = content.splitlines()
            self.assertLessEqual(
                len(lines), 160, f"Skill {skill_name} exceeds concise limit ({len(lines)} > 160 lines)"
            )

            self.assertEqual(lines[0].strip(), "---", f"Skill {skill_name} missing frontmatter start")
            fm_end = False
            fm_dict: dict[str, str] = {}
            for line in lines[1:]:
                if line.strip() == "---":
                    fm_end = True
                    break
                if ":" in line:
                    k, v = line.split(":", 1)
                    fm_dict[k.strip()] = v.strip().strip("'\"")

            self.assertTrue(fm_end, f"Skill {skill_name} missing frontmatter closing delimiter")
            self.assertEqual(fm_dict.get("name"), skill_name)
            description = fm_dict.get("description", "")
            self.assertGreater(len(description), 10, f"Skill {skill_name} missing valid description")

    def test_tool_adapters_exist_and_conform(self) -> None:
        # 1. CLAUDE.md
        claude_md = REPO_ROOT / "CLAUDE.md"
        self.assertTrue(claude_md.exists(), "CLAUDE.md does not exist")
        claude_content = claude_md.read_text(encoding="utf-8")
        self.assertIn("@AGENTS.md", claude_content)

        # 2. .claude/skills symlink
        claude_skills = REPO_ROOT / ".claude" / "skills"
        self.assertTrue(claude_skills.exists(), ".claude/skills does not exist")
        self.assertTrue(claude_skills.is_symlink(), ".claude/skills is not a symlink")
        self.assertEqual(claude_skills.resolve(), (REPO_ROOT / ".agents" / "skills").resolve())
        self.assertTrue((claude_skills / "grocery-change-record" / "SKILL.md").exists())

        # 3. opencode.json
        opencode_json = REPO_ROOT / "opencode.json"
        self.assertTrue(opencode_json.exists(), "opencode.json does not exist")
        data = json.loads(opencode_json.read_text(encoding="utf-8"))
        self.assertEqual(data.get("$schema"), "https://opencode.ai/config.json")
        instructions = data.get("instructions", [])
        self.assertIn("AGENTS.md", instructions)
        self.assertIn("docs/changes/README.md", instructions)

        # 4. .github/copilot-instructions.md
        copilot_md = REPO_ROOT / ".github" / "copilot-instructions.md"
        self.assertTrue(copilot_md.exists(), ".github/copilot-instructions.md does not exist")
        copilot_content = copilot_md.read_text(encoding="utf-8")
        self.assertIn("AGENTS.md", copilot_content)
        self.assertIn("docs/changes/", copilot_content)

    def test_antigravity_onboarding_resolves_canonical_skills(self) -> None:
        guide = REPO_ROOT / "docs" / "AGENT_WORKFLOW.md"
        self.assertTrue(guide.exists(), "docs/AGENT_WORKFLOW.md must exist")
        content = guide.read_text(encoding="utf-8")

        for required in (
            "Proportional Planning",
            "validate_change_records.py",
            "install-git-hooks.sh",
            "Project #5",
            "Kanban",
        ):
            self.assertIn(required, content)

        self.assertIn("### Antigravity CLI and IDE", content, "Missing Antigravity onboarding section")
        section = content.split("### Antigravity CLI and IDE", 1)[1].split("\n## ", 1)[0]
        skill_links = re.findall(r"\]\((\.\./\.agents/skills/[^)]+/SKILL\.md)\)", section)
        canonical = {path.resolve() for path in (REPO_ROOT / ".agents" / "skills").glob("*/SKILL.md")}
        self.assertEqual(len(canonical), 5)
        self.assertEqual({(guide.parent / link).resolve() for link in skill_links}, canonical)
        for link in skill_links:
            self.assertTrue((guide.parent / link).is_file(), f"Broken onboarding skill link: {link}")

    def test_conventions_ci_and_executable_scripts_exist(self) -> None:
        for rel in (
            "docs/changes/README.md",
            "docs/superpowers/specs/README.md",
            "docs/superpowers/plans/README.md",
            ".github/workflows/change-records-ci.yml",
        ):
            self.assertTrue((REPO_ROOT / rel).is_file(), f"Expected file {rel} to exist")

        for rel in (
            "scripts/validate_change_records.py",
            "scripts/install-git-hooks.sh",
            "scripts/hooks/pre-commit",
            "scripts/run-github-mcp.sh",
        ):
            path = REPO_ROOT / rel
            self.assertTrue(path.is_file(), f"Expected script {rel} to exist")
            self.assertTrue(os.access(path, os.X_OK), f"Expected {rel} to be executable")

    def test_github_mcp_configs_valid_and_secret_free(self) -> None:
        forbidden_prefixes = ("ghp_", "gho_", "github_pat_")
        launcher = (REPO_ROOT / "scripts" / "run-github-mcp.sh").read_text(encoding="utf-8")
        for prefix in forbidden_prefixes:
            self.assertNotIn(prefix, launcher)

        claude_mcp = REPO_ROOT / ".mcp.json"
        self.assertTrue(claude_mcp.is_file(), "Expected .mcp.json to exist")
        claude_raw = claude_mcp.read_text(encoding="utf-8")
        for prefix in forbidden_prefixes:
            self.assertNotIn(prefix, claude_raw)
        claude_data = json.loads(claude_raw)
        self.assertIn("run-github-mcp.sh", claude_data["mcpServers"]["github"]["command"])

        vscode_mcp = REPO_ROOT / ".vscode" / "mcp.json"
        self.assertTrue(vscode_mcp.is_file(), "Expected .vscode/mcp.json to exist")
        vscode_raw = vscode_mcp.read_text(encoding="utf-8")
        for prefix in forbidden_prefixes:
            self.assertNotIn(prefix, vscode_raw)
        vscode_data = json.loads(vscode_raw)
        self.assertIn("run-github-mcp.sh", vscode_data["servers"]["github"]["command"])


if __name__ == "__main__":
    unittest.main()
