"""Unit tests for change record validation script (scripts/validate_change_records.py)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

SCRIPTS_DIR = Path(__file__).resolve().parents[1]
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

from validate_change_records import (  # noqa: E402
    ChangeRecordMetadata,
    parse_change_record,
    validate_change_record_content,
    validate_commit_trailer,
    validate_diff_coverage,
)


class TestValidateChangeRecords(unittest.TestCase):
    def test_parse_valid_change_record(self) -> None:
        content = """# Change: Example change title

- **ID:** `2026-11-30-example-change`
- **Date:** 2026-11-30
- **Author:** Tester
- **Type:** documentation
- **Status:** completed

## Reason

Detailed reason for the change.

## Acceptance criteria

- First criterion
- Second criterion

## Changes

List of changes made.

## Files

- `docs/changes/2026-11-30-example-change.md`
- `lib/main.dart`

## Verification

- `flutter test`: passed all unit tests.

## Related artifacts

- [Design Spec](../superpowers/specs/2026-11-30-example-design.md)

## Handoff

Handoff details and next steps.
"""
        record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-example-change.md"))
        self.assertEqual(errors, [])
        self.assertIsNotNone(record)
        assert record is not None
        self.assertEqual(record.id, "2026-11-30-example-change")
        self.assertEqual(record.date, "2026-11-30")
        self.assertEqual(record.author, "Tester")
        self.assertEqual(record.type, "documentation")
        self.assertEqual(record.status, "completed")
        self.assertIn("docs/changes/2026-11-30-example-change.md", record.files)
        self.assertIn("lib/main.dart", record.files)

    def test_parse_yaml_frontmatter_record(self) -> None:
        content = """---
id: 2026-11-30-yaml-change
title: Example YAML change
date: 2026-11-30
author: Tester
type: feature
status: in_progress
---

## Reason

Detailed reason.

## Acceptance criteria

- Criterion

## Changes

Changes made.

## Files

- `docs/changes/2026-11-30-yaml-change.md`

## Verification

Unit tests passed.

## Related artifacts

None.

## Handoff

Continuing work.
"""
        record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-yaml-change.md"))
        self.assertEqual(errors, [])
        self.assertIsNotNone(record)
        assert record is not None
        self.assertEqual(record.id, "2026-11-30-yaml-change")
        self.assertEqual(record.status, "in_progress")

    def test_reject_id_mismatch_with_filename(self) -> None:
        content = """# Change: Mismatched ID

- **ID:** `2026-11-30-wrong-id`
- **Date:** 2026-11-30
- **Author:** Tester
- **Type:** fix
- **Status:** completed

## Reason
Reason text.
## Acceptance criteria
Criteria text.
## Changes
Changes text.
## Files
- `docs/changes/2026-11-30-correct-id.md`
## Verification
Tests passed.
## Related artifacts
None.
## Handoff
Done.
"""
        _record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-correct-id.md"))
        self.assertTrue(any("does not match filename stem" in err for err in errors))

    def test_reject_invalid_status_and_type(self) -> None:
        content = """# Change: Invalid status and type

- **ID:** `2026-11-30-invalid-meta`
- **Date:** 2026-11-30
- **Author:** Tester
- **Type:** unknown_type
- **Status:** ready_for_review

## Reason
Reason text.
## Acceptance criteria
Criteria text.
## Changes
Changes text.
## Files
- `docs/changes/2026-11-30-invalid-meta.md`
## Verification
Tests passed.
## Related artifacts
None.
## Handoff
Done.
"""
        _record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-invalid-meta.md"))
        self.assertTrue(any("Invalid Type 'unknown_type'" in err for err in errors))
        self.assertTrue(any("Invalid Status 'ready_for_review'" in err for err in errors))

    def test_reject_missing_required_section(self) -> None:
        content = """# Change: Missing Section

- **ID:** `2026-11-30-missing-section`
- **Date:** 2026-11-30
- **Author:** Tester
- **Type:** refactor
- **Status:** completed

## Reason
Reason text.
## Changes
Changes text.
## Files
- `docs/changes/2026-11-30-missing-section.md`
## Verification
Tests passed.
## Related artifacts
None.
## Handoff
Done.
"""
        _record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-missing-section.md"))
        self.assertTrue(any("Missing required section 'Acceptance criteria'" in err for err in errors))

    def test_reject_empty_or_placeholder_section(self) -> None:
        content = """# Change: Placeholder Section

- **ID:** `2026-11-30-placeholder`
- **Date:** 2026-11-30
- **Author:** Tester
- **Type:** refactor
- **Status:** completed

## Reason
TODO: write reason
## Acceptance criteria
TBD
## Changes
Some changes.
## Files
- `docs/changes/2026-11-30-placeholder.md`
## Verification
Tests passed.
## Related artifacts
None.
## Handoff
Done.
"""
        _record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-placeholder.md"))
        self.assertTrue(any("Section 'Reason' contains unfinished placeholder" in err for err in errors))
        self.assertTrue(any("Section 'Acceptance criteria' contains unfinished placeholder" in err for err in errors))

    def test_reject_unbulleted_files_list(self) -> None:
        content = """# Change: Unbulleted Files

- **ID:** `2026-11-30-unbulleted-files`
- **Date:** 2026-11-30
- **Author:** Tester
- **Type:** refactor
- **Status:** completed

## Reason
Reason text.
## Acceptance criteria
Criteria text.
## Changes
Some changes.
## Files
`docs/changes/2026-11-30-unbulleted-files.md`
`lib/main.dart`
## Verification
Tests passed.
## Related artifacts
None.
## Handoff
Done.
"""
        _record, errors = parse_change_record(content, Path("docs/changes/2026-11-30-unbulleted-files.md"))
        self.assertTrue(any("must be a bullet list item" in err for err in errors))

    def test_require_completed_status(self) -> None:
        metadata = ChangeRecordMetadata(
            id="2026-11-30-in-progress",
            date="2026-11-30",
            author="Tester",
            type="feature",
            status="in_progress",
            title="In progress change",
            files=["docs/changes/2026-11-30-in-progress.md"],
        )
        result = validate_change_record_content(metadata, require_completed=True)
        self.assertFalse(result.is_valid)
        self.assertTrue(any("Status must be 'completed'" in err for err in result.errors))

    def test_validate_diff_coverage_success(self) -> None:
        changed_files = [
            "lib/main.dart",
            "docs/changes/2026-11-30-sample.md",
        ]
        records = [
            ChangeRecordMetadata(
                id="2026-11-30-sample",
                date="2026-11-30",
                author="Tester",
                type="feature",
                status="completed",
                title="Sample",
                files=["lib/main.dart", "docs/changes/2026-11-30-sample.md"],
            )
        ]
        result = validate_diff_coverage(changed_files, records)
        self.assertTrue(result.is_valid)
        self.assertEqual(result.errors, [])

    def test_validate_diff_coverage_missing_record(self) -> None:
        changed_files = ["lib/main.dart"]
        records: list[ChangeRecordMetadata] = []
        result = validate_diff_coverage(changed_files, records)
        self.assertFalse(result.is_valid)
        self.assertTrue(any("No change record in docs/changes/ was modified" in err for err in result.errors))

    def test_validate_diff_coverage_unlisted_file(self) -> None:
        changed_files = [
            "lib/main.dart",
            "lib/unlisted.dart",
            "docs/changes/2026-11-30-sample.md",
        ]
        records = [
            ChangeRecordMetadata(
                id="2026-11-30-sample",
                date="2026-11-30",
                author="Tester",
                type="feature",
                status="completed",
                title="Sample",
                files=["lib/main.dart", "docs/changes/2026-11-30-sample.md"],
            )
        ]
        result = validate_diff_coverage(changed_files, records)
        self.assertFalse(result.is_valid)
        self.assertTrue(any("lib/unlisted.dart" in err for err in result.errors))

    def test_validate_commit_trailer(self) -> None:
        valid_commit_msg = """feat: add new feature

Detailed explanation of the feature.

Change-Record: docs/changes/2026-11-30-sample.md
"""
        result = validate_commit_trailer(valid_commit_msg, valid_records=["docs/changes/2026-11-30-sample.md"])
        self.assertTrue(result.is_valid)
        self.assertEqual(result.errors, [])

        missing_trailer = "feat: add feature without trailer\n"
        res_missing = validate_commit_trailer(missing_trailer, valid_records=["docs/changes/2026-11-30-sample.md"])
        self.assertFalse(res_missing.is_valid)
        self.assertTrue(any("Missing 'Change-Record:' trailer" in err for err in res_missing.errors))

        wrong_trailer = "feat: add feature\n\nChange-Record: docs/changes/non-existent.md\n"
        res_wrong = validate_commit_trailer(wrong_trailer, valid_records=["docs/changes/2026-11-30-sample.md"])
        self.assertFalse(res_wrong.is_valid)
        self.assertTrue(any("does not point to an existing valid change record" in err for err in res_wrong.errors))


if __name__ == "__main__":
    unittest.main()
