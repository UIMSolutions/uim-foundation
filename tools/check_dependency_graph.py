"""Check the closed set of local DUB subpackages and reject dependency cycles."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
manifest = (root / "dub.sdl").read_text()
packages = re.findall(r'^\s*subPackage\s+"([^"]+)"', manifest, re.M)
root_deps = re.findall(r'^\s*dependency\s+":([^"]+)"', manifest, re.M)
if len(set(packages)) != len(packages) or set(packages) != set(root_deps):
    sys.exit("Root subpackage/dependency mismatch")
if set(packages) != {p.parent.name for p in root.glob("*/dub.sdl")}:
    sys.exit("Unregistered or missing subpackage manifest")
graph = {}
for name in packages:
    if not re.fullmatch(r"[a-z][a-z0-9-]*", name):
        sys.exit(f"Invalid package name: {name}")
    content = (root / name / "dub.sdl").read_text()
    if not re.search(r'^\s*name\s+"' + re.escape(name) + r'"', content, re.M):
        sys.exit(f"Manifest name mismatch: {name}")
    deps = []
    for line in content.splitlines():
        if not re.match(r"^\s*dependency\b", line):
            continue
        match = re.fullmatch(r'\s*dependency\s+"uim-foundation:([a-z0-9-]+)"\s+path="\.\."\s*', line)
        if not match or match[1] not in packages:
            sys.exit(f"Unreviewed dependency: {name}: {line}")
        deps.append(match[1])
    graph[name] = deps
# Include imports in unit tests: standalone package tests must not rely on
# undeclared transitive dependencies. This is a conservative static scan;
# DUB/compiler builds remain the definitive check.
for name in packages:
    for source in (root / name / "source").rglob("*.d"):
        content = source.read_text(encoding="utf-8")
        for statement in re.findall(r"\bimport\s+([^;]+);", content):
            for dependency in re.findall(r"\buim\.foundation\.([a-z][a-z0-9_]*)\b", statement):
                if dependency != name and dependency not in graph[name]:
                    sys.exit(f"Undeclared direct dependency: {source.relative_to(root)}: {dependency}")
visited, active = set(), set()
def visit(name):
    if name in active:
        sys.exit(f"Dependency cycle at {name}")
    if name in visited:
        return
    active.add(name)
    for dependency in graph[name]:
        visit(dependency)
    active.remove(name)
    visited.add(name)
for name in packages:
    visit(name)
print(f"Verified {len(packages)} local subpackages; dependency graph acyclic")
