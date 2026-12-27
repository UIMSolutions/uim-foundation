"""Guard the explicit DUB build/test commands in Foundation CI.

This intentionally checks the repository's current literal shell-command
convention, not arbitrary YAML or shell execution. CI remains authoritative.
"""
from collections import Counter
from pathlib import Path
import re
import sys


def check_coverage(manifest: str, workflow: str) -> list[str]:
    packages = re.findall(r'^\s*subPackage\s+"([a-z][a-z0-9-]*)"\s*$', manifest, re.M)
    expected = {(action, package) for action in ("build", "test")
                for package in ["", *packages]}
    actual = Counter()
    for line in workflow.splitlines():
        match = re.fullmatch(r'\s+dub\s+(build|test)(?:\s+:([a-z][a-z0-9-]*))?\s+--compiler="\$DC"\s*', line)
        if match:
            actual[match[1], match[2] or ""] += 1
    errors = []
    for action, package in sorted(expected | set(actual)):
        label = f"dub {action}" + (f" :{package}" if package else " (root)")
        count = actual[action, package]
        if (action, package) not in expected:
            errors.append(f"Unexpected CI command: {label}")
        elif count != 1:
            errors.append(f"Expected exactly one CI command: {label}; found {count}")
    return errors


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    errors = check_coverage(
        (root / "dub.sdl").read_text(encoding="utf-8"),
        (root / ".github/workflows/ci.yml").read_text(encoding="utf-8"),
    )
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("Verified explicit CI build/test coverage of registered DUB packages")
    return 0


if __name__ == "__main__":
    sys.exit(main())
