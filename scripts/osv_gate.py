#!/usr/bin/env python3
"""Fail CI when pubspec.lock has a vulnerability that already has a fix.

osv-scanner itself exits 1 for every finding, including ones with no patched
release. This gate keeps that scan blocking, then fails only when a remaining
finding has a fixed version. Findings listed in app/osv-scanner.toml are
dropped by osv-scanner before this script sees them.

Exit codes from osv-scanner at 127 and above are tool or database errors and
fail the job unchanged.
"""

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCKFILE = ROOT / "app" / "pubspec.lock"
CONFIG = ROOT / "app" / "osv-scanner.toml"


def has_fix(vulnerability: dict, package_name: str) -> bool:
    for affected in vulnerability.get("affected") or []:
        package = affected.get("package") or {}
        name = package.get("name")
        if name and name != package_name:
            continue
        for range_ in affected.get("ranges") or []:
            for event in range_.get("events") or []:
                if event.get("fixed"):
                    return True
    return False


def fixable_findings(report: dict) -> list[str]:
    found = []
    for result in report.get("results") or []:
        for package in result.get("packages") or []:
            info = package.get("package") or {}
            name = info.get("name", "")
            version = info.get("version", "")
            for vulnerability in package.get("vulnerabilities") or []:
                if not has_fix(vulnerability, name):
                    ident = vulnerability.get("id", "unknown")
                    print(
                        f"unfixed (does not fail CI): {name}@{version} {ident}",
                        file=sys.stderr,
                    )
                    continue
                ident = vulnerability.get("id", "unknown")
                found.append(f"{name}@{version} {ident}")
    return found


def main() -> int:
    report_path = Path("/tmp/osv-pubspec.json")
    command = [
        "osv-scanner",
        "scan",
        "source",
        f"--lockfile={LOCKFILE}",
        f"--config={CONFIG}",
        "--format=json",
        f"--output-file={report_path}",
    ]
    completed = subprocess.run(command, check=False)
    if completed.returncode >= 127:
        print(
            f"osv-scanner failed before producing a report (exit {completed.returncode})",
            file=sys.stderr,
        )
        return completed.returncode
    if completed.returncode not in (0, 1):
        print(
            f"osv-scanner returned unexpected exit {completed.returncode}",
            file=sys.stderr,
        )
        return completed.returncode or 1
    try:
        report = json.loads(report_path.read_text())
    except (OSError, json.JSONDecodeError) as err:
        print(f"osv-scanner did not write a readable report: {err}", file=sys.stderr)
        return 1
    findings = fixable_findings(report)
    if findings:
        print("Vulnerabilities with a fix available:", file=sys.stderr)
        for finding in findings:
            print(f"  {finding}", file=sys.stderr)
        print(
            "Add a triaged entry to app/osv-scanner.toml, or upgrade the package.",
            file=sys.stderr,
        )
        return 1
    print("No pubspec.lock vulnerabilities with a fix available.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
