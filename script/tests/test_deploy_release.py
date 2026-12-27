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


class ReleaseFlowTest(unittest.TestCase):
    """Run a copy against disposable local Git refs and fake external tools."""

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.env = {
            "PATH": f"{self.root}/bin:/usr/bin:/bin",
            "HOME": str(self.root),
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_ALLOW_PROTOCOL": "file",
            "GIT_AUTHOR_NAME": "Test",
            "GIT_COMMITTER_NAME": "Test",
            "GIT_AUTHOR_EMAIL": "test@example.invalid",
            "GIT_COMMITTER_EMAIL": "test@example.invalid",
            "LOG": str(self.root / "events"),
        }
        for directory in ("bin", "script", "ios/Runner.xcodeproj", "macos/Runner"):
            (self.root / directory).mkdir(parents=True)
        for tool in ("gh", "flutter", "bundle", "plutil"):
            stub = self.root / "bin" / tool
            stub.write_text("""#!/bin/bash
echo "${0##*/} $*" >> "$LOG"
case "${0##*/} $1 $2" in
  'gh pr list') echo 799 ;;
  'gh release edit') [[ "$FAIL" != github ]] || exit 17 ;;
  'bundle exec fastlane')
    grep -q '+1008020$' ../pubspec.yaml || exit 33
    [[ "$FAIL" != ios ]] || exit 18 ;;
  'flutter build appbundle') [[ "$FAIL" != build ]] || exit 19 ;;
esac
exit 0
""")
            stub.chmod(0o755)
        (self.root / "script/build_whats_new.py").write_text("")
        (self.root / "deploy.sh").write_bytes(SCRIPT.read_bytes())
        (self.root / "ios/Runner.xcodeproj/project.pbxproj").touch()
        (self.root / "CHANGELOG.md").write_text("## [1.8.1]\nTest notes\n")
        (self.root / "pubspec.yaml").write_text("version: 1.8.0+1008014\n")
        self.git("init", "-b", "develop")
        (self.root / ".git/info/exclude").write_text("remote.git/\nbin/\nevents\nscript/\ndeploy.sh\n")
        self.git("add", "CHANGELOG.md", "pubspec.yaml", "ios")
        self.git("commit", "-m", "previous release")
        # Same snapshot, different history, like the previous squash merge.
        main = self.git("commit-tree", "HEAD^{tree}", "-m", "squashed release")
        self.git("branch", "main", main)
        self.git("init", "--bare", "remote.git")
        self.git("remote", "add", "origin", str(self.root / "remote.git"))
        self.git("push", "origin", "main")

    def git(self, *args):
        return subprocess.check_output(
            ["git", *args], cwd=self.root, env=self.env, text=True,
            stderr=subprocess.PIPE,
        ).strip()

    def simulate(self, fail="", version="1.8.1"):
        (self.root / "pubspec.yaml").write_text(f"version: {version}+1008020\n")
        return subprocess.run(
            ["/bin/bash", "deploy.sh"], cwd=self.root, env={**self.env, "FAIL": fail},
            capture_output=True, text=True, timeout=30,
        )

    def test_pinned_release_and_next_develop(self):
        result = self.simulate()
        self.assertEqual(result.returncode, 0, result.stderr)
        for ref in ("v1.8.1", "origin/release/v1.8.1"):
            self.assertEqual(self.git("show", ref + ":pubspec.yaml"), "version: 1.8.1+1008020")
        self.git("merge-base", "--is-ancestor", "main", "origin/release/v1.8.1")
        self.assertEqual(self.git("show", "origin/develop:pubspec.yaml"), "version: 1.8.1+1008021")
        events = (self.root / "events").read_text()
        self.assertEqual(events.count("--build-number=1008020"), 5)
        self.assertIn("--head release/v1.8.1", events)
        self.assertLess(events.index("gh pr create"), events.index("gh pr close 799"))
        self.assertLess(events.index("gh release edit"), events.index("bundle exec fastlane"))

    def test_failure_does_not_increment(self):
        for fail, status in (("build", 19), ("github", 17), ("ios", 18)):
            with self.subTest(fail=fail):
                result = self.simulate(fail, f"1.8.1-{fail}")
                self.assertEqual(result.returncode, status, result.stderr)
                self.assertTrue(self.git("show", "origin/develop:pubspec.yaml").endswith("+1008020"))
                self.assertTrue((self.root / "pubspec.yaml").read_text().endswith("+1008020\n"))

    def test_unintegrated_main_stops_before_build(self):
        self.git("switch", "main")
        (self.root / "hotfix").touch()
        self.git("add", "hotfix")
        self.git("commit", "-m", "main-only fix")
        self.git("push", "origin", "main")
        self.git("switch", "develop")
        result = self.simulate()
        self.assertIn("Integrate origin/main", result.stderr)
        self.assertNotIn("flutter", (self.root / "events").read_text())
