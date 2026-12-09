#!/usr/bin/env python3
"""Parse t68k-fish-helix test output and append a Markdown summary to $GITHUB_STEP_SUMMARY."""

import os
import re
import sys


ANSI_RE = re.compile(r"\x1b(?:\[[0-9;]*[A-Za-z]|\(B)")
SECTION_RE = re.compile(r"^---\s*Testing\s+(.+?)\s*---\s*$")
PASS_RE = re.compile(r"^\s*✓\s*PASS:\s*(.+)$")
FAIL_RE = re.compile(r"^\s*✗\s*FAIL:\s*(.+)$")
SKIP_RE = re.compile(r"^\s*SKIP:\s*(.+)$")
RESULTS_RE = re.compile(r"^Results:\s*(\d+)\s+Passed,\s*(\d+)\s+Failed\s*$")


def parse_log(log_path: str) -> dict:
    sections = []
    current_section = None
    failures = []
    skips = []
    active_failure = None
    reported_passed = None
    reported_failed = None
    counted_passed = 0
    counted_failed = 0
    raw_lines = []

    if log_path and os.path.exists(log_path):
        with open(log_path, "r", encoding="utf-8", errors="replace") as f:
            for line in f:
                clean = ANSI_RE.sub("", line.rstrip("\r\n"))
                raw_lines.append(clean)

                m_sec = SECTION_RE.match(clean)
                if m_sec:
                    active_failure = None
                    current_section = {
                        "name": m_sec.group(1),
                        "passed": 0,
                        "failed": 0,
                        "skipped": 0,
                    }
                    sections.append(current_section)
                    continue

                m_pass = PASS_RE.match(clean)
                if m_pass:
                    active_failure = None
                    counted_passed += 1
                    if current_section is not None:
                        current_section["passed"] += 1
                    continue

                m_fail = FAIL_RE.match(clean)
                if m_fail:
                    counted_failed += 1
                    if current_section is not None:
                        current_section["failed"] += 1
                    active_failure = {
                        "section": current_section["name"] if current_section else "General",
                        "message": m_fail.group(1),
                        "details": [],
                    }
                    failures.append(active_failure)
                    continue

                m_skip = SKIP_RE.match(clean)
                if m_skip:
                    active_failure = None
                    if current_section is not None:
                        current_section["skipped"] += 1
                    skips.append(m_skip.group(1))
                    continue

                m_res = RESULTS_RE.match(clean)
                if m_res:
                    active_failure = None
                    reported_passed = int(m_res.group(1))
                    reported_failed = int(m_res.group(2))
                    continue

                if active_failure is not None:
                    if clean.startswith("    ") and clean.strip():
                        active_failure["details"].append(clean.strip())
                    else:
                        active_failure = None

    passed = reported_passed if reported_passed is not None else counted_passed
    failed = reported_failed if reported_failed is not None else counted_failed

    return {
        "sections": sections,
        "failures": failures,
        "skips": skips,
        "passed": passed,
        "failed": failed,
        "total": passed + failed,
        "raw_lines": raw_lines,
    }


def render_markdown(parsed: dict, meta: dict) -> str:
    passed = parsed["passed"]
    failed = parsed["failed"]
    total = parsed["total"]
    skips = parsed["skips"]
    sections = parsed["sections"]
    failures = parsed["failures"]
    raw_lines = parsed["raw_lines"]

    exit_code = meta["exit_code"]
    outcome = meta["outcome"]
    success = (outcome == "success") and (exit_code == "0") and (failed == 0)
    status_icon = "✅ Passed" if success else "❌ Failed"

    md = [
        f"## {status_icon} — `t68k-fish-helix` ({meta['runner_label']})",
        "",
        "| Metric | Value |",
        "|---|---|",
        f"| **Status** | {status_icon} |",
        f"| **Fish Shell** | `{meta['fish_version']}` |",
        f"| **Python** | `{meta['python_version']}` |",
        f"| **Assertions** | **{passed} passed**, **{failed} failed** ({total} total) |",
    ]
    if skips:
        md.append(f"| **Skipped Blocks** | {len(skips)} |")
    md.extend([
        f"| **Duration** | {meta['duration']}s |",
        "",
    ])

    if sections:
        md.extend([
            "### Section Breakdown",
            "",
            "| Section | Passed | Failed | Status |",
            "|---|---:|---:|:---:|",
        ])
        for sec in sections:
            sec_name = sec["name"].replace("|", "\\|")
            if sec["failed"] > 0:
                sec_status = "❌"
            elif sec["skipped"] > 0:
                sec_status = "⚠️ Skipped"
            else:
                sec_status = "✅"
            md.append(f"| {sec_name} | {sec['passed']} | {sec['failed']} | {sec_status} |")
        md.append("")

    if skips:
        md.extend(["### Skipped Tests", ""])
        for item in skips:
            md.append(f"- `{item}`")
        md.append("")

    if failures:
        md.extend(["### Failed Assertions", ""])
        for idx, fail in enumerate(failures, start=1):
            md.append(f"{idx}. **[{fail['section']}]** {fail['message']}")
            if fail["details"]:
                md.append("   ```text")
                for detail in fail["details"]:
                    md.append(f"   {detail}")
                md.append("   ```")
        md.append("")
    elif not success:
        md.extend([
            "### Execution Error",
            "",
            f"Test runner exited with status `{exit_code or outcome}` without structured failure lines.",
        ])
        if raw_lines:
            tail = raw_lines[-40:]
            md.extend([
                "",
                "<details>",
                "<summary>Last 40 lines of output</summary>",
                "",
                "```text",
                *tail,
                "```",
                "</details>",
            ])
        md.append("")

    return "\n".join(md) + "\n"


def main() -> int:
    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if not summary_path:
        return 0

    parsed = parse_log(os.environ.get("TEST_LOG", ""))
    meta = {
        "runner_label": os.environ.get("RUNNER_LABEL", "unknown"),
        "fish_version": os.environ.get("FISH_VERSION", "unknown"),
        "python_version": os.environ.get("PYTHON_VERSION", "unknown"),
        "duration": os.environ.get("TEST_DURATION", "?"),
        "exit_code": os.environ.get("TEST_EXIT_CODE", ""),
        "outcome": os.environ.get("TEST_OUTCOME", "unknown"),
    }

    markdown = render_markdown(parsed, meta)
    with open(summary_path, "a", encoding="utf-8") as out:
        out.write(markdown)

    return 0


if __name__ == "__main__":
    sys.exit(main())
