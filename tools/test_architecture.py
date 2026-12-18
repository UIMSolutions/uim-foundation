"""Regression tests for Foundation's static ownership gates."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

TOOLS = Path(__file__).resolve().parent


class OwnershipTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "tools").mkdir()
        for name in ("check_architecture.py", "check_dependency_graph.py"):
            shutil.copyfile(TOOLS / name, self.root / "tools" / name)
        self.write("dub.sdl", 'subPackage "a"\nsubPackage "b"\ndependency ":a"\ndependency ":b"\n')
        self.write("a/dub.sdl", 'name "a"\n')
        self.write("b/dub.sdl", 'name "b"\n')
        self.path = "a/source/uim/foundation/a/item.d"
        self.write(self.path, "module uim.foundation.a.item;\n")
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)
        subprocess.run(["git", "add", "."], cwd=self.root, check=True)

    def write(self, name, content):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def check(self, script, expected=None):
        result = subprocess.run([sys.executable, "tools/" + script],
                                cwd=self.root, capture_output=True, text=True)
        if expected is None:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(expected, result.stdout + result.stderr)

    def test_namespace_and_path(self):
        self.check("check_architecture.py")
        self.write(self.path, "module uim.foundation.b.item;\n")
        self.check("check_architecture.py", "Module path mismatch")
        self.write(self.path, "module uim.foundation.a.item;\nimport old = uim.core;\n")
        self.check("check_architecture.py", "Forbidden import")
        self.write(self.path, "module uim.foundation.a.item;\nimport uim.foundation.b;\n")
        self.check("check_architecture.py")

    def test_direct_dependencies(self):
        self.check("check_dependency_graph.py")
        self.write(self.path, "module uim.foundation.a.item;\nunittest { import uim.foundation.b : X; }\n")
        self.check("check_dependency_graph.py", "Undeclared direct dependency")
        self.write("a/dub.sdl", 'name "a"\ndependency "uim-foundation:b" path=".."\n')
        self.check("check_dependency_graph.py")
        self.write("b/dub.sdl", 'name "b"\ndependency "uim-foundation:a" path=".."\n')
        self.check("check_dependency_graph.py", "Dependency cycle")


if __name__ == "__main__":
    unittest.main()
