# Change records

Every intentional Grocery Planner App repository change and fix receives a
Markdown record in this directory. Create the record before implementation and
commit it with the corresponding changes. Code, tests, documentation,
dependencies, configuration, and agent tooling all require coverage.

These conventions adapt the approved agentic documentation workflow for this
Flutter Clean Architecture repository. Automated validation is enforced locally
via `scripts/validate_change_records.py`, opt-in Git pre-commit hooks
(`scripts/install-git-hooks.sh`), and GitHub Actions CI
(`.github/workflows/change-records-ci.yml`). For the complete end-to-end
developer and agent guide, see [`docs/AGENT_WORKFLOW.md`](../AGENT_WORKFLOW.md).

## Identity and scope

Name records `YYYY-MM-DD-<descriptive-slug>.md`. The filename stem is the stable
ID. Use the date in Asia/Dhaka and add a descriptive suffix if an independent
change would reuse an existing ID.

Use one record per logical change. Related implementation, tests, documentation,
and the record itself belong together. A record may span several commits and
sessions; update it in every corresponding implementation commit. Independent
follow-ups get their own records linked to earlier work.

Do not create a record for each individual editor action. Cover intentional
changes and consequential decisions, including work left unfinished or abandoned.

## Required format

Start with a descriptive heading and these single-line metadata labels:

- **ID:** filename stem, enclosed in backticks.
- **Date:** date in `YYYY-MM-DD` format.
- **Author:** responsible human or agent.
- **Type:** `feature`, `fix`, `refactor`, `documentation`, `configuration`,
  `dependency`, or `operations`.
- **Status:** `proposed`, `in_progress`, `completed`, or `abandoned`.

Include these exact second-level headings:

| Heading | Content |
|---|---|
| Reason | Request or symptom, relevant requirement, and intended outcome |
| Acceptance criteria | Observable completion conditions |
| Changes | Resulting changes, decisions, and deviations |
| Files | Exact repository-relative paths as backtick-enclosed list items |
| Verification | Actual commands or inspections and their outcomes |
| Related artifacts | Applicable specs, plans, tracked GitHub Issue `#<num>` / Project #5 Kanban link, or an explicit statement that none apply |
| Handoff | Remaining work, next action, and relevant limitations or rollback guidance |

For Tier 2 (multi-file / feature component) changes, also include a structured
`## Implementation Plan` section broken into bite-sized TDD steps inside the
change record.

Keep records proportional to the work. Documentation-only work can explain why
Flutter application tests were not run. Distinguish passed, failed, skipped, and
not-run checks. Never fabricate evidence or include credentials or sensitive
personal data.

## File and commit coverage

List every changed path, including the record itself, under `## Files` as
backtick-enclosed bullet items (`- \`path/to/file\``). List deleted paths under
their old names and both names for renamed files. Several records may jointly
cover a commit or PR. Include a commit-message trailer for each applicable
record:

```text
Change-Record: docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md
```

Git establishes the commit relationship; records do not embed their own commit
hashes. Ordinary merges use the PR's records. Conflict-resolution changes that
alter intended content require their own coverage.

## Updates and handoffs

Update scope and progress during the task and before handing it off. An
in-progress record identifies what works, remaining failures, and the next
action. If work is abandoned, preserve the reason and the disposition of any
changes still present.

Complete a record when its acceptance criteria and applicable verification are
satisfied. State whether follow-up is needed, confirm living docs
(`CHANGELOG.md`, `docs/FEATURES.md`, `docs/ROADMAP.md`, `docs/ARCHITECTURE.md`)
are synced when behavior or structure changes, and move the linked GitHub
Project #5 Kanban card to `Done` (or `In review` for open PRs) and close the
issue per `grocery-github-project` (or document pending sync under `## Handoff`
if offline). Preserve completed outcomes; correct an inaccurate statement using
a dated correction, and use a linked new record for independent implementation
work.

Commit a completed implementation and its record together when committing is
authorized. If work is handed off without a commit, explicitly identify the
uncommitted changes and required commit step.

## Finding earlier work

The directory and Git history form the index. Search by ID, symptom, affected
file, or feature using `rg`. For example:

```bash
rg -n 'purchase_list|Migration' docs/changes
rg -n -F 'lib/core/db/app_database.dart' docs/changes
git log --all --fixed-strings --grep='Change-Record: docs/changes/2026-11-30-agent-workflow-and-doc-conventions.md'
```

Start with relevant records and follow their links. Commits up to the historical
baseline (`c5bc5a1008f52825d0686c192356acc864612287`) and existing sprint docs
(such as `docs/SPRINT_3_PLAN.md`, `docs/SPRINT_3_IMPLEMENTATION_PLAN.md`, and
`docs/SPRINT_3_WALKTHROUGH.md`) remain historical evidence without retroactive
change records.
