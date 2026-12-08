#!/usr/bin/env python3
"""Zero-trust macOS Gatekeeper, Developer ID signing, hardened runtime,
Apple notarization, and stapling verifier for Homebrew Cask DMGs and apps.

Usage:
  verify_dmg_gatekeeper.py --dmg <path> [--app <Name.app>] [--require-app-staple|--allow-online-notarization]
  verify_dmg_gatekeeper.py --app-path <path/to/App.app> [--require-app-staple|--allow-online-notarization]
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path


class VerificationError(RuntimeError):
    pass


def run_cmd(cmd: list[str], label: str) -> str:
    proc = subprocess.run(cmd, capture_output=True, text=True)
    combined = "\n".join(part for part in (proc.stdout, proc.stderr) if part).strip()
    if proc.returncode != 0:
        raise VerificationError(f"[{label}] command failed ({proc.returncode}): {' '.join(cmd)}\n{combined}")
    return combined


def assert_contains(label: str, text: str, pattern: str) -> None:
    if not re.search(pattern, text, re.MULTILINE):
        raise VerificationError(f"[{label}] expected pattern {pattern!r} not found:\n{text}")


def assert_not_contains(label: str, text: str, pattern: str) -> None:
    if re.search(pattern, text, re.MULTILINE):
        raise VerificationError(f"[{label}] forbidden pattern {pattern!r} matched:\n{text}")


def verify_app_bundle(bundle: Path, *, require_app_staple: bool) -> None:
    label = bundle.name
    if not bundle.is_dir():
        raise VerificationError(f"app bundle not found: {bundle}")

    print(f"--> Verifying {label} code signature and hardened runtime...")
    run_cmd(["codesign", "--verify", "--deep", "--strict", "--verbose=2", str(bundle)], f"{label} codesign --verify")
    sig = run_cmd(["codesign", "-dv", "--verbose=4", str(bundle)], f"{label} codesign -dv")
    assert_not_contains(f"{label} codesign", sig, r"^Signature=adhoc$")
    assert_contains(f"{label} codesign", sig, r"^Authority=Developer ID Application:")
    assert_contains(f"{label} codesign", sig, r"^TeamIdentifier=[A-Z0-9]+$")
    assert_contains(f"{label} codesign", sig, r"flags=.*\(runtime\)")
    assert_contains(f"{label} codesign", sig, r"^Timestamp=")

    print(f"--> Verifying {label} Gatekeeper assessment (spctl)...")
    spctl_out = run_cmd(["spctl", "--assess", "--type", "execute", "-vv", str(bundle)], f"{label} spctl")
    print(spctl_out)
    assert_contains(f"{label} spctl", spctl_out, r"accepted")
    assert_contains(f"{label} spctl", spctl_out, r"source=Notarized Developer ID")

    if require_app_staple:
        print(f"--> Verifying {label} stapled notarization ticket and syspolicy_check...")
        assert_contains(f"{label} codesign", sig, r"^Notarization Ticket=stapled$")
        staple_out = run_cmd(["xcrun", "stapler", "validate", str(bundle)], f"{label} stapler validate")
        print(staple_out)
        if shutil.which("syspolicy_check") is None:
            raise VerificationError("syspolicy_check is not available on this macOS host")
        policy_out = run_cmd(["syspolicy_check", "distribution", str(bundle)], f"{label} syspolicy_check")
        print(policy_out)
    else:
        staple_probe = subprocess.run(["xcrun", "stapler", "validate", str(bundle)], capture_output=True, text=True)
        if staple_probe.returncode != 0:
            print(
                f"::warning::{label} passed online Notarized Developer ID check, "
                "but does not have a notarization ticket stapled directly onto the .app bundle."
            )


def verify_dmg(dmg_path: Path, expected_app: str | None, *, require_app_staple: bool) -> list[str]:
    if not dmg_path.is_file() or dmg_path.stat().st_size == 0:
        raise VerificationError(f"DMG missing or empty: {dmg_path}")

    print(f"=== Verifying DMG for Gatekeeper readiness: {dmg_path} ===")
    run_cmd(["codesign", "--verify", "--strict", "--verbose=2", str(dmg_path)], "DMG codesign --verify")
    dmg_sig = run_cmd(["codesign", "-dv", "--verbose=4", str(dmg_path)], "DMG codesign -dv")
    assert_not_contains("DMG codesign", dmg_sig, r"^Signature=adhoc$")
    assert_contains("DMG codesign", dmg_sig, r"^Authority=Developer ID Application:")
    assert_contains("DMG codesign", dmg_sig, r"^TeamIdentifier=[A-Z0-9]+$")
    assert_contains("DMG codesign", dmg_sig, r"^Timestamp=")
    assert_contains("DMG codesign", dmg_sig, r"^Notarization Ticket=stapled$")

    staple_out = run_cmd(["xcrun", "stapler", "validate", str(dmg_path)], "DMG stapler validate")
    print(staple_out)
    dmg_spctl = run_cmd(
        ["spctl", "--assess", "--type", "open", "--context", "context:primary-signature", "-vv", str(dmg_path)],
        "DMG spctl",
    )
    print(dmg_spctl)
    assert_contains("DMG spctl", dmg_spctl, r"accepted")
    assert_contains("DMG spctl", dmg_spctl, r"source=Notarized Developer ID")

    mount_out = run_cmd(["hdiutil", "attach", "-nobrowse", "-readonly", str(dmg_path)], "hdiutil attach")
    mount_match = re.search(r"(/Volumes/[^\t\r\n]+)", mount_out)
    if not mount_match:
        raise VerificationError(f"failed to determine mount point for {dmg_path}:\n{mount_out}")
    mounted = Path(mount_match.group(1).strip())
    if not mounted.is_dir():
        raise VerificationError(f"mounted path does not exist: {mounted}")

    try:
        apps = sorted(entry.name for entry in mounted.iterdir() if entry.name.endswith(".app") and entry.is_dir())
        if not apps:
            raise VerificationError(f"no top-level .app bundle found inside {dmg_path}")

        if expected_app:
            if expected_app not in apps:
                raise VerificationError(f"expected {expected_app} inside {dmg_path} (found: {apps})")
            target_app = expected_app
        elif len(apps) == 1:
            target_app = apps[0]
        else:
            raise VerificationError(f"multiple top-level .app bundles found inside {dmg_path}: {apps}")

        # Copy .app out of DMG, detach DMG, apply com.apple.quarantine (simulating a
        # Homebrew Cask or browser download), and run full Gatekeeper checks.
        with tempfile.TemporaryDirectory() as tmp:
            standalone = Path(tmp) / target_app
            run_cmd(["ditto", str(mounted / target_app), str(standalone)], "ditto")
            subprocess.run(["hdiutil", "detach", str(mounted)], capture_output=True, text=True)
            mounted = None  # detached cleanly

            quarantine_val = f"0081;{int(time.time()):x};Homebrew;"
            run_cmd(["xattr", "-r", "-w", "com.apple.quarantine", quarantine_val, str(standalone)], "xattr quarantine")
            verify_app_bundle(standalone, require_app_staple=require_app_staple)
    finally:
        if mounted is not None and mounted.exists():
            subprocess.run(["hdiutil", "detach", str(mounted), "-force"], capture_output=True, text=True)

    print(f"VERIFIED_APPS={' '.join(apps)}")
    print(f"=== PASS: {dmg_path} ({target_app}) verified ===")
    return apps


def main(argv: list[str] | None = None) -> int:
    if sys.platform != "darwin":
        print(f"Error: verify_dmg_gatekeeper.py requires macOS (got {sys.platform}).", file=sys.stderr)
        return 1

    parser = argparse.ArgumentParser(description="Verify macOS signing, notarization, stapling, and Gatekeeper.")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--dmg", type=Path, help="Path to a .dmg disk image to verify.")
    group.add_argument("--app-path", type=Path, help="Path to an installed .app bundle to verify.")
    parser.add_argument("--app", help="Expected top-level .app bundle name inside --dmg.")
    staple_group = parser.add_mutually_exclusive_group()
    staple_group.add_argument("--require-app-staple", action="store_true", default=True)
    staple_group.add_argument("--allow-online-notarization", dest="require_app_staple", action="store_false")
    args = parser.parse_args(argv)

    try:
        if args.app_path is not None:
            verify_app_bundle(args.app_path, require_app_staple=args.require_app_staple)
            print(f"=== PASS: {args.app_path} verified ===")
        else:
            verify_dmg(args.dmg, args.app, require_app_staple=args.require_app_staple)
    except VerificationError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
