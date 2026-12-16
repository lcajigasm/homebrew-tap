#!/usr/bin/env python3
"""Offline checks for independent release updates.

These tests do not call the GitHub API. CI runs this file so a failure in
one program cannot silently block the others again.
"""

from __future__ import annotations

import contextlib
import io
import json
import re
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import update_tap


class ExecuteTests(unittest.TestCase):
    def test_one_failure_keeps_the_other_updates_and_names_the_reason(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lux = root / "lux.rb"
            ownterm = root / "ownterm.rb"
            omega = root / "omega.rb"
            lux.write_text("old-lux")
            ownterm.write_text("old-ownterm")
            omega.write_text("old-omega")

            def ok_lux() -> str:
                lux.write_text("new-lux")
                return "v1.3.1 unchanged (Casks/lux.rb)"

            def bad_ownterm() -> str:
                ownterm.write_text("partial-ownterm")
                raise update_tap.UpdateError("ownterm has no published release")

            def ok_omega() -> str:
                omega.write_text("new-omega")
                return "v0.11.0 updated (Formula/omega.rb)"

            stdout = io.StringIO()
            stderr = io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                code = update_tap.execute(
                    [
                        ("lux", ok_lux, [lux]),
                        ("ownterm", bad_ownterm, [ownterm]),
                        ("omega", ok_omega, [omega]),
                    ]
                )

            self.assertEqual(code, 1)
            self.assertEqual(lux.read_text(), "new-lux")
            self.assertEqual(ownterm.read_text(), "old-ownterm")
            self.assertEqual(omega.read_text(), "new-omega")
        summary = stdout.getvalue()
        self.assertIn("summary:", summary)
        self.assertIn("lux: ok: v1.3.1 unchanged (Casks/lux.rb)", summary)
        self.assertIn("ownterm: failed: ownterm has no published release", summary)
        self.assertIn("omega: ok: v0.11.0 updated (Formula/omega.rb)", summary)
        self.assertIn("1 program failed", summary)
        self.assertIn("ownterm: failed: ownterm has no published release", stderr.getvalue())

    def test_created_file_is_removed_when_that_program_fails(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            created = Path(tmp) / "Casks" / "ownterm.rb"

            def fail() -> str:
                created.parent.mkdir()
                created.write_text("new cask")
                raise update_tap.UpdateError("missing asset ownterm-macos-universal.dmg")

            code = update_tap.execute([("ownterm", fail, [created])])
            self.assertEqual(code, 1)
            self.assertFalse(created.exists())

    def test_all_ok(self) -> None:
        stdout = io.StringIO()
        with contextlib.redirect_stdout(stdout):
            code = update_tap.execute(
                [
                    ("lux", lambda: "v1.3.1 unchanged", []),
                    ("omega", lambda: "v0.11.0 unchanged", []),
                ]
            )
        self.assertEqual(code, 0)
        self.assertIn("all ok", stdout.getvalue())
        self.assertNotIn("failed", stdout.getvalue())


class LatestReleaseTests(unittest.TestCase):
    def setUp(self) -> None:
        self.original_fetch = update_tap.fetch

    def tearDown(self) -> None:
        update_tap.fetch = self.original_fetch

    def test_reads_releases_latest_not_the_newest_tag(self) -> None:
        seen: list[str] = []

        def fake_fetch(url: str) -> bytes:
            seen.append(url)
            self.assertNotIn("/tags", url)
            body = {
                "tag_name": "v0.11.0",
                "draft": False,
                "prerelease": False,
                "assets": [],
            }
            return json.dumps(body).encode()

        update_tap.fetch = fake_fetch
        release = update_tap.latest_release("omega")
        self.assertEqual(release["tag_name"], "v0.11.0")
        self.assertEqual(
            seen,
            ["https://api.github.com/repos/lcajigasm/omega/releases/latest"],
        )

    def test_draft_is_rejected(self) -> None:
        def fake_fetch(url: str) -> bytes:
            return json.dumps(
                {"tag_name": "v0.6.0", "draft": True, "prerelease": False}
            ).encode()

        update_tap.fetch = fake_fetch
        with self.assertRaises(update_tap.UpdateError) as caught:
            update_tap.latest_release("ownterm")
        self.assertIn("draft", str(caught.exception))

    def test_missing_release_is_a_program_error(self) -> None:
        def fake_fetch(url: str) -> bytes:
            raise update_tap.UpdateError(f"HTTP 404 for {url}: missing")

        update_tap.fetch = fake_fetch
        with self.assertRaises(update_tap.UpdateError) as caught:
            update_tap.latest_release("ownterm")
        self.assertIn("ownterm has no published release", str(caught.exception))


class DryRunTests(unittest.TestCase):
    def setUp(self) -> None:
        self.saved = {
            name: getattr(update_tap, name)
            for name in ("latest_release", "update_lux", "update_ownterm", "update_omega", "update_omega_app", "update_owncalendar", "declared_version", "packaged_path")
        }

    def tearDown(self) -> None:
        for name, value in self.saved.items():
            setattr(update_tap, name, value)

    def test_dry_run_does_not_rewrite_and_isolates_a_mismatch(self) -> None:
        calls: list[str] = []

        def updater(release: dict, sums: dict) -> bool:
            calls.append("rewrite")
            return True

        def release(repo: str) -> dict:
            tag = "v9.9.9" if repo == "omega" else "v1.0.0"
            return {"tag_name": tag, "draft": False, "prerelease": False, "assets": []}

        update_tap.latest_release = release
        update_tap.update_lux = updater
        update_tap.update_ownterm = updater
        update_tap.update_omega = updater
        update_tap.update_omega_app = updater
        update_tap.packaged_path = lambda repo: update_tap.ROOT / f"{repo}.rb"
        update_tap.declared_version = lambda path: "1.0.0"

        stdout = io.StringIO()
        with contextlib.redirect_stdout(stdout):
            code = update_tap.main(["--dry-run"])

        self.assertEqual(code, 1)
        self.assertEqual(calls, [])
        text = stdout.getvalue()
        self.assertIn("lux: ok:", text)
        self.assertIn("ownterm: ok:", text)
        self.assertIn("omega: failed: omega.rb is 1.0.0, omega latest release is v9.9.9", text)
        # The desktop app is packaged from omega's releases: same mismatch.
        self.assertIn("omega-app: failed: omega-app.rb is 1.0.0, omega-app latest release is v9.9.9", text)
        self.assertIn("2 programs failed", text)


class OmegaAppTests(unittest.TestCase):
    def test_cask_follows_the_release_of_the_command(self) -> None:
        sha = "ab" * 32
        release = {"tag_name": "v1.2.3", "assets": [{"name": update_tap.OMEGA_DMG}]}
        verified: list[tuple[str, str, str | None, bool]] = []

        def fake_verify(
            _release: dict,
            asset_name: str,
            expected_sha: str,
            expected_app: str | None = None,
            *,
            require_app_staple: bool = True,
        ) -> list[str]:
            verified.append((asset_name, expected_sha, expected_app, require_app_staple))
            return [expected_app or "Omega.app"]

        with tempfile.TemporaryDirectory() as tmp:
            saved_root = update_tap.ROOT
            saved_verify = update_tap.verify_release_dmg
            update_tap.ROOT = Path(tmp)
            update_tap.verify_release_dmg = fake_verify
            try:
                self.assertTrue(update_tap.update_omega_app(release, {update_tap.OMEGA_DMG: sha}))
                self.assertFalse(update_tap.update_omega_app(release, {update_tap.OMEGA_DMG: sha}))
                path = update_tap.packaged_path("omega-app")
                text = path.read_text()
                self.assertEqual(update_tap.declared_version(path), "1.2.3")
            finally:
                update_tap.ROOT = saved_root
                update_tap.verify_release_dmg = saved_verify
        self.assertEqual(verified, [(update_tap.OMEGA_DMG, sha, "Omega.app", True)])
        self.assertIn(f'sha256 "{sha}"', text)
        self.assertIn('releases/download/v#{version}/omega-macos-universal.dmg"', text)
        self.assertIn('app "Omega.app"', text)
        self.assertEqual(update_tap.REPO_OF["omega-app"], "omega")


class GatekeeperGuardTests(unittest.TestCase):
    def test_lux_requires_strict_stapled_gatekeeper_verification(self) -> None:
        sha = "cd" * 32
        release = {"tag_name": "v1.8.2", "assets": [{"name": update_tap.LUX_DMG}]}
        verified: list[tuple[str, str, str | None, bool]] = []

        def fake_verify(
            _release: dict,
            asset_name: str,
            expected_sha: str,
            expected_app: str | None = None,
            *,
            require_app_staple: bool = True,
        ) -> list[str]:
            verified.append((asset_name, expected_sha, expected_app, require_app_staple))
            return [update_tap.LUX_APP]

        with tempfile.TemporaryDirectory() as tmp:
            saved_root = update_tap.ROOT
            saved_verify = update_tap.verify_release_dmg
            update_tap.ROOT = Path(tmp)
            update_tap.verify_release_dmg = fake_verify
            try:
                self.assertTrue(update_tap.update_lux(release, {update_tap.LUX_DMG: sha}))
                self.assertFalse(update_tap.update_lux(release, {update_tap.LUX_DMG: sha}))
            finally:
                update_tap.ROOT = saved_root
                update_tap.verify_release_dmg = saved_verify
        self.assertEqual(verified, [(update_tap.LUX_DMG, sha, "Lux.app", True)])

    def test_gatekeeper_rejection_preserves_existing_lux_cask(self) -> None:
        old_sha = "11" * 32
        new_sha = "22" * 32
        release = {"tag_name": "v1.8.3", "assets": [{"name": update_tap.LUX_DMG}]}

        def reject_unsigned(*_args, **_kwargs):
            raise update_tap.UpdateError("Gatekeeper/notarization check failed: unsigned")

        with tempfile.TemporaryDirectory() as tmp:
            saved_root = update_tap.ROOT
            saved_verify = update_tap.verify_release_dmg
            update_tap.ROOT = Path(tmp)
            update_tap.verify_release_dmg = reject_unsigned
            try:
                lux_path = Path(tmp) / "Casks" / "lux.rb"
                old_content = update_tap.render_lux("1.8.2", old_sha)
                update_tap.write_if_changed(lux_path, old_content)

                def work() -> str:
                    update_tap.update_lux(release, {update_tap.LUX_DMG: new_sha})
                    return "updated"

                stdout = io.StringIO()
                stderr = io.StringIO()
                with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                    code = update_tap.execute([("lux", work, [lux_path])])

                self.assertEqual(code, 1)
                self.assertEqual(lux_path.read_text(), old_content)
                self.assertIn("Gatekeeper/notarization check failed", stderr.getvalue())
            finally:
                update_tap.ROOT = saved_root
                update_tap.verify_release_dmg = saved_verify

    def test_verify_dmg_gatekeeper_fails_closed_on_non_macos(self) -> None:
        saved_platform = update_tap.sys.platform
        update_tap.sys.platform = "linux"
        try:
            with self.assertRaises(update_tap.UpdateError) as caught:
                update_tap.verify_dmg_gatekeeper(Path("lux-macos-universal.dmg"), "Lux.app")
            self.assertIn("run update_tap.py on macOS", str(caught.exception))
        finally:
            update_tap.sys.platform = saved_platform

    def test_workflows_enforce_macos_gatekeeper_before_push(self) -> None:
        root = Path(__file__).resolve().parents[1]
        update_wf = (root / ".github" / "workflows" / "update.yml").read_text()
        self.assertIn("runs-on: macos-15", update_wf)
        self.assertIn("verify_dmg_gatekeeper.py", update_wf)
        self.assertIn("brew install --cask", update_wf)
        self.assertLess(
            update_wf.index("verify_dmg_gatekeeper.py"),
            update_wf.index("git push origin HEAD:main"),
        )
        self.assertLess(
            update_wf.index("brew install --cask"),
            update_wf.index("git push origin HEAD:main"),
        )

        ci_wf = (root / ".github" / "workflows" / "ci.yml").read_text()
        self.assertIn('verify_dmg_gatekeeper.py --app-path "$app" --require-app-staple', ci_wf)
        self.assertIn('verify_dmg_gatekeeper.py --app-path "$ownterm_app" --require-app-staple', ci_wf)


class DiskImageTests(unittest.TestCase):
    def test_hfs_volume_and_apfs_root_both_yield_the_app(self) -> None:
        lux = "\n".join(
            [
                "Path = Lux",
                "Path = Lux/Lux.app",
                "Path = Lux/Lux.app/Contents/MacOS/lux",
                "Path = Lux/Lux.app/Contents/Frameworks/Helper.app",
            ]
        )
        ownterm = "\n".join(
            [
                "Path = OwnTerm.app",
                "Path = OwnTerm.app/Contents/MacOS/ownterm",
            ]
        )
        self.assertEqual(update_tap.app_names_from_7z(lux), ["Lux.app"])
        self.assertEqual(update_tap.app_names_from_7z(ownterm), ["OwnTerm.app"])


class LuxCaskTests(unittest.TestCase):
    def test_lux_cask_puts_the_bundle_cli_on_path(self) -> None:
        cask = update_tap.render_lux("1.8.4", "ab" * 32)
        self.assertIn(
            'binary "#{appdir}/Lux.app/Contents/SharedSupport/bin/lux", target: "lux"',
            cask,
        )

    def test_same_version_rewrite_still_puts_cli_on_path(self) -> None:
        sha = "ab" * 32
        release = {"tag_name": "v1.8.4", "assets": [{"name": update_tap.LUX_DMG}]}
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "Casks").mkdir()
            # Old cask without the binary stanza.
            old = update_tap.render_lux("1.8.4", sha).replace(
                '  # Puts `lux` on PATH. The bundle CLI opens the running editor or starts Lux.app.\n'
                '  binary "#{appdir}/Lux.app/Contents/SharedSupport/bin/lux", target: "lux"\n',
                "",
            )
            (root / "Casks" / "lux.rb").write_text(old)
            saved_root = update_tap.ROOT
            saved_verify = update_tap.verify_release_dmg
            update_tap.ROOT = root
            update_tap.verify_release_dmg = lambda *a, **k: (_ for _ in ()).throw(
                AssertionError("same version must not re-verify the DMG")
            )
            try:
                self.assertTrue(update_tap.update_lux(release, {update_tap.LUX_DMG: sha}))
                text = (root / "Casks" / "lux.rb").read_text()
            finally:
                update_tap.ROOT = saved_root
                update_tap.verify_release_dmg = saved_verify
        self.assertIn(
            'binary "#{appdir}/Lux.app/Contents/SharedSupport/bin/lux", target: "lux"',
            text,
        )


class ScheduleTests(unittest.TestCase):
    def test_schedule_retries_within_fifteen_minutes(self) -> None:
        workflow = Path(__file__).resolve().parents[1] / ".github" / "workflows" / "update.yml"
        text = workflow.read_text()
        minutes: list[int] = []
        for expr in re.findall(r'(?m)^\s*-\s+cron:\s*"([^"]+)"\s*$', text):
            minute_field = expr.split()[0]
            for part in minute_field.split(","):
                if part.startswith("*/"):
                    step = int(part[2:])
                    minutes.extend(range(0, 60, step))
                elif "/" in part and "-" in part.split("/", 1)[0]:
                    span, step_text = part.split("/", 1)
                    start_text, end_text = span.split("-", 1)
                    minutes.extend(range(int(start_text), int(end_text) + 1, int(step_text)))
                elif "-" in part:
                    start_text, end_text = part.split("-", 1)
                    minutes.extend(range(int(start_text), int(end_text) + 1))
                else:
                    minutes.append(int(part))
        unique = sorted(set(minutes))
        self.assertGreaterEqual(len(unique), 2)
        gaps = [unique[index + 1] - unique[index] for index in range(len(unique) - 1)]
        gaps.append(unique[0] + 60 - unique[-1])
        self.assertLessEqual(max(gaps), 15)
        self.assertNotIn(0, unique)
        self.assertIn("workflow_dispatch:", text)


if __name__ == "__main__":
    unittest.main()
