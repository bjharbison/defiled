#!/usr/bin/env python3
"""Regression for zero-exit Godot script failures (M1-3 QA finding)."""
import subprocess
import sys
import unittest
from pathlib import Path

GUARD = Path(__file__).resolve().parents[1] / "tools" / "checked_godot.py"


class GuardTests(unittest.TestCase):
    def run_child(self, script, marker=None):
        args = [sys.executable, str(GUARD)]
        if marker is not None:
            args += ["--require-marker", marker]
        args += ["--", sys.executable, "-c", script]
        return subprocess.run(args, capture_output=True, text=True)

    def test_clean_success_and_output(self):
        result = self.run_child("print('suite complete')", "suite complete")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("suite complete", result.stdout)

    def test_zero_exit_script_errors_are_failures(self):
        for diagnostic in (
            "SCRIPT ERROR: Parse Error: Member priority redefined",
            "SCRIPT ERROR: Invalid call. Nonexistent function new",
            "SCRIPT ERROR: Compile Error: Failed to compile depended scripts",
            "ERROR: Failed to load script res://world/drift_zone.gd",
            "\x1b[31mSCRIPT ERROR:\x1b[0m broken",
        ):
            with self.subTest(diagnostic=diagnostic):
                result = self.run_child(
                    f"import sys; print({diagnostic!r}, file=sys.stderr); print('suite complete')",
                    "suite complete",
                )
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("Unexpected script diagnostic", result.stderr)

    def test_missing_completion_marker(self):
        result = self.run_child("print('suite started')", "suite complete")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Missing completion marker", result.stderr)

    def test_nonzero_exit_propagates(self):
        result = self.run_child("raise SystemExit(7)")
        self.assertEqual(result.returncode, 7)

    def test_expected_negative_png_diagnostic_not_script_error(self):
        result = self.run_child(
            "print(\"ERROR: Can't save PNG at path: /tmp/missing/out.png\"); print('CLI complete')",
            "CLI complete",
        )
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=2)
