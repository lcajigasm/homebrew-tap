#!/usr/bin/env bash
# Zero-trust macOS Gatekeeper, Developer ID signing, hardened runtime,
# Apple notarization, and stapling verifier for Homebrew Cask DMGs and apps.
#
# Usage:
#   verify_dmg_gatekeeper.sh --dmg <path> [--app <Name.app>] [--require-app-staple|--allow-online-notarization]
#   verify_dmg_gatekeeper.sh --app-path <path/to/App.app> [--require-app-staple|--allow-online-notarization]
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: verify_dmg_gatekeeper.sh requires macOS." >&2
  exit 1
fi

dmg_path=""
app_path=""
expected_app=""
require_app_staple=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dmg)
      dmg_path="$2"
      shift 2
      ;;
    --app)
      expected_app="$2"
      shift 2
      ;;
    --app-path)
      app_path="$2"
      shift 2
      ;;
    --require-app-staple)
      require_app_staple=1
      shift
      ;;
    --allow-online-notarization)
      require_app_staple=0
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

if [[ -n "$dmg_path" && -n "$app_path" ]] || [[ -z "$dmg_path" && -z "$app_path" ]]; then
  echo "Specify exactly one of --dmg or --app-path." >&2
  exit 2
fi

mounted=""
tmp_dir=""
cleanup() {
  if [[ -n "${mounted:-}" ]]; then
    hdiutil detach "$mounted" -force >/dev/null 2>&1 || true
  fi
  if [[ -n "${tmp_dir:-}" ]]; then
    rm -rf "$tmp_dir"
  fi
}
trap cleanup EXIT

assert_contains() {
  local label="$1"
  local haystack="$2"
  local pattern="$3"
  if ! printf '%s\n' "$haystack" | grep -Eq "$pattern"; then
    echo "Error: [$label] expected pattern '$pattern'" >&2
    printf '%s\n' "$haystack" >&2
    exit 1
  fi
}

assert_not_contains() {
  local label="$1"
  local haystack="$2"
  local pattern="$3"
  if printf '%s\n' "$haystack" | grep -Eq "$pattern"; then
    echo "Error: [$label] forbidden pattern '$pattern'" >&2
    printf '%s\n' "$haystack" >&2
    exit 1
  fi
}

verify_app_bundle() {
  local bundle="$1"
  local label
  label="$(basename "$bundle")"

  if [[ ! -d "$bundle" ]]; then
    echo "Error: app bundle not found: $bundle" >&2
    exit 1
  fi

  echo "--> Verifying $label code signature and hardened runtime..."
  codesign --verify --deep --strict --verbose=2 "$bundle"
  local sig
  sig="$(codesign -dv --verbose=4 "$bundle" 2>&1)"
  assert_not_contains "$label codesign" "$sig" '^Signature=adhoc$'
  assert_contains "$label codesign" "$sig" '^Authority=Developer ID Application:'
  assert_contains "$label codesign" "$sig" '^TeamIdentifier=[A-Z0-9]+$'
  assert_contains "$label codesign" "$sig" 'flags=.*\(runtime\)'
  assert_contains "$label codesign" "$sig" '^Timestamp='

  echo "--> Verifying $label Gatekeeper assessment (spctl)..."
  local spctl_out
  spctl_out="$(spctl --assess --type execute -vv "$bundle" 2>&1)"
  echo "$spctl_out"
  assert_contains "$label spctl" "$spctl_out" 'accepted'
  assert_contains "$label spctl" "$spctl_out" 'source=Notarized Developer ID'

  if [[ "$require_app_staple" == "1" ]]; then
    echo "--> Verifying $label stapled notarization ticket and syspolicy_check..."
    assert_contains "$label codesign" "$sig" '^Notarization Ticket=stapled$'
    xcrun stapler validate "$bundle"
    if ! command -v syspolicy_check >/dev/null 2>&1; then
      echo "Error: syspolicy_check is not available on this macOS host." >&2
      exit 1
    fi
    syspolicy_check distribution "$bundle"
  else
    if ! xcrun stapler validate "$bundle" >/dev/null 2>&1; then
      echo "::warning::$label passed online Notarized Developer ID check, but does not have a notarization ticket stapled directly onto the .app bundle."
    fi
  fi
}

if [[ -n "$app_path" ]]; then
  verify_app_bundle "$app_path"
  echo "=== PASS: $app_path verified ==="
  exit 0
fi

if [[ ! -s "$dmg_path" ]]; then
  echo "Error: DMG missing or empty: $dmg_path" >&2
  exit 1
fi

echo "=== Verifying DMG for Gatekeeper readiness: $dmg_path ==="
codesign --verify --strict --verbose=2 "$dmg_path"
dmg_sig="$(codesign -dv --verbose=4 "$dmg_path" 2>&1)"
assert_not_contains "DMG codesign" "$dmg_sig" '^Signature=adhoc$'
assert_contains "DMG codesign" "$dmg_sig" '^Authority=Developer ID Application:'
assert_contains "DMG codesign" "$dmg_sig" '^TeamIdentifier=[A-Z0-9]+$'
assert_contains "DMG codesign" "$dmg_sig" '^Timestamp='
assert_contains "DMG codesign" "$dmg_sig" '^Notarization Ticket=stapled$'

xcrun stapler validate "$dmg_path"
dmg_spctl="$(spctl --assess --type open --context context:primary-signature -vv "$dmg_path" 2>&1)"
echo "$dmg_spctl"
assert_contains "DMG spctl" "$dmg_spctl" 'accepted'
assert_contains "DMG spctl" "$dmg_spctl" 'source=Notarized Developer ID'

mount_output="$(hdiutil attach -nobrowse -readonly "$dmg_path")"
mounted="$(printf '%s\n' "$mount_output" | grep -o '/Volumes/[^	]*' | head -n 1)"
if [[ -z "$mounted" || ! -d "$mounted" ]]; then
  echo "Error: failed to mount DMG: $dmg_path" >&2
  echo "$mount_output" >&2
  exit 1
fi

apps=()
for entry in "$mounted"/*.app; do
  [[ -d "$entry" ]] || continue
  apps+=("$(basename "$entry")")
done

if (( ${#apps[@]} == 0 )); then
  echo "Error: no top-level .app bundle found inside $dmg_path" >&2
  exit 1
fi

target_app=""
if [[ -n "$expected_app" ]]; then
  if [[ ! -d "$mounted/$expected_app" ]]; then
    echo "Error: expected $expected_app inside $dmg_path (found: ${apps[*]})" >&2
    exit 1
  fi
  target_app="$expected_app"
elif (( ${#apps[@]} == 1 )); then
  target_app="${apps[0]}"
else
  echo "Error: multiple top-level .app bundles found inside $dmg_path: ${apps[*]}" >&2
  exit 1
fi

# Copy .app out of DMG, detach DMG, apply com.apple.quarantine (simulating a
# Homebrew Cask or browser download), and run full Gatekeeper checks.
tmp_dir="$(mktemp -d)"
standalone_app="$tmp_dir/$target_app"
ditto "$mounted/$target_app" "$standalone_app"

hdiutil detach "$mounted" >/dev/null
mounted=""

quarantine_val="0081;$(printf '%x' "$(date +%s)");Homebrew;"
xattr -r -w com.apple.quarantine "$quarantine_val" "$standalone_app"

verify_app_bundle "$standalone_app"
echo "VERIFIED_APPS=${apps[*]}"
echo "=== PASS: $dmg_path ($target_app) verified ==="
