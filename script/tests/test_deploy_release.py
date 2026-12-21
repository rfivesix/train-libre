"""Release preflight checks with no real repository, network or builds."""

import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "deploy_release.sh"


class ReleasePreflightTest(unittest.TestCase):
    def run_preflight(self, scenario, version="1.8.0-beta.3+1008012"):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "pubspec.yaml").write_text(f"version: {version}\n")
            for name in ("git", "gh", "plutil"):
                command = root / name
                command.write_text("""#!/bin/bash
case "${0##*/} $1" in
  'git check-ref-format') exit 0 ;;
  'git show-ref') [[ "$SCENARIO" == local ]] ;;
  'git ls-remote')
    if [[ "$SCENARIO" == remote ]]; then echo "existing tag"; fi ;;
  'gh api')
    if [[ "$SCENARIO" == offline ]]; then exit 23; fi
    echo v1.8.0-beta.30
    if [[ "$SCENARIO" == draft ]]; then echo v1.8.0-beta.3; fi ;;
  'plutil -lint') exit 42 ;; # Stop at the next preflight.
  *) exit 99 ;;
esac
""")
                command.chmod(0o755)
            return subprocess.run(
                ["bash", str(SCRIPT)],
                cwd=root,
                env={**os.environ, "PATH": f"{root}:/usr/bin:/bin", "SCENARIO": scenario},
                capture_output=True,
                text=True,
                timeout=10,
            )

    def test_used_version_is_rejected_before_build_or_push(self):
        for scenario in ("local", "remote", "draft"):
            with self.subTest(scenario=scenario):
                result = self.run_preflight(scenario)
                self.assertEqual(result.returncode, 1)
                self.assertIn("v1.8.0-beta.3 exists", result.stderr)

    def test_api_error_is_not_treated_as_an_available_tag(self):
        self.assertEqual(self.run_preflight("offline").returncode, 23)

    def test_distinct_version_continues_to_manifest_checks(self):
        for version in ("1.8.0-beta.3+1008012", "1.8.0+1008012"):
            with self.subTest(version=version):
                self.assertEqual(self.run_preflight("free", version).returncode, 42)

    def test_missing_build_number_stops_early(self):
        self.assertEqual(self.run_preflight("free", "1.8.0").returncode, 1)
