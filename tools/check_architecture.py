"""Initial static hygiene gate (not a full dependency resolver)."""
import pathlib
import re
import subprocess
import sys

paths = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
errors = []
for name in filter(None, paths):
    path = pathlib.Path(name)
    if any(p in {".dub", "build", "bin"} for p in path.parts) or re.search(r"-test-|\.(o|obj|a|lib|so|dll|dylib|exe)$", name):
        errors.append(f"Generated artifact: {name}")
    if path.name in {"dub.sdl", "dub.json", "dub.selections.json"} or path.suffix == ".d":
        content = path.read_text(encoding="utf-8")
        if path.suffix == ".d":
            # Every source declaration belongs to its physical package path.
            if "source" in path.parts:
                relative = path.parts[path.parts.index("source") + 1:]
                expected = ".".join(relative[:-1] if path.name == "package.d"
                                    else (*relative[:-1], path.stem))
                declaration = re.search(r"\bmodule\s+([\w.]+)\s*;", content)
                if not declaration or declaration[1] != expected:
                    errors.append(f"Module path mismatch: {name}: expected {expected}")
            # Catch common imports, including selective and aliased imports.
            for statement in re.findall(r"\bimport\s+([^;]+);", content):
                if re.search(r"\b(vibe|neko)\b|\buim\.(?!foundation\b)", statement):
                    errors.append(f"Forbidden import: {name}: {statement}")
        elif re.search(r'["\x27](vibe[-.][^"\x27]*|uim-framework(?::[^"\x27]*)?|neko[-.][^"\x27]*)["\x27]', content):
            errors.append(f"Forbidden dependency: {name}")
if errors:
    print("\n".join(errors))
    sys.exit(1)
print("Static foundation hygiene check passed")
