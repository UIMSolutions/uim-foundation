"""Regression tests for the CI package coverage guard."""
import unittest

from check_ci_coverage import check_coverage


class CoverageTests(unittest.TestCase):
    manifest = 'subPackage "a"\nsubPackage "b"\n'
    workflow = """          dub build --compiler="$DC"
          dub test --compiler="$DC"
          dub build :a --compiler="$DC"
          dub test :a --compiler="$DC"
          dub build :b --compiler="$DC"
          dub test :b --compiler="$DC"
"""

    def test_complete(self):
        self.assertEqual(check_coverage(self.manifest, self.workflow), [])

    def test_new_package(self):
        errors = check_coverage(self.manifest + 'subPackage "c"\n', self.workflow)
        self.assertEqual(len(errors), 2)
        self.assertIn("dub build :c", errors[0])
        self.assertIn("dub test :c", errors[1])

    def test_commented_command(self):
        errors = check_coverage(self.manifest, self.workflow.replace(
            "dub test :b", "# dub test :b"))
        self.assertEqual(len(errors), 1)
        self.assertIn("dub test :b; found 0", errors[0])

    def test_missing_root(self):
        errors = check_coverage(self.manifest, self.workflow.replace(
            'dub build --compiler="$DC"', 'echo skipped'))
        self.assertEqual(len(errors), 1)
        self.assertIn("dub build (root); found 0", errors[0])

    def test_duplicate_and_unknown(self):
        errors = check_coverage(self.manifest, self.workflow +
            '          dub test :a --compiler="$DC"\n'
            '          dub build :old --compiler="$DC"\n')
        self.assertEqual(len(errors), 2)
        self.assertTrue(any("Unexpected CI command: dub build :old" in e for e in errors))
        self.assertTrue(any("dub test :a; found 2" in e for e in errors))


if __name__ == "__main__":
    unittest.main()
