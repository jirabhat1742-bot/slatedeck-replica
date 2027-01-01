#!/usr/bin/env bash
# Encode iOS signing files for GitHub Actions secrets — runs 100% locally.
#
# Usage:
#   ./scripts/encode-signing-secrets.sh <distribution.p12> <profile.mobileprovision>
#
# It prints two ready-to-paste values:
#   IOS_DISTRIBUTION_CERTIFICATE_BASE64
#   IOS_ADHOC_PROVISIONING_PROFILE_BASE64
# The .p12 password and Team ID are plain secrets you type yourself in
# GitHub Settings (never put them in this script or in git).
#
# Requirements: macOS (or Linux) with base64. No network, no uploads.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <distribution.p12> <profile.mobileprovision>" >&2
  exit 1
fi

CERT="$1"
PROFILE="$2"

for f in "$CERT" "$PROFILE"; do
  if [[ ! -f "$f" ]]; then
    echo "ERROR: file not found: $f" >&2
    exit 1
  fi
done

encode() {
  # Single-line base64 (no wrapping) — required for a clean secret value.
  base64 -i "$1" | tr -d '\n'
  echo
}

echo "============================================================"
echo "1) IOS_DISTRIBUTION_CERTIFICATE_BASE64"
echo "   Paste the ENTIRE block below as the secret value:"
echo "============================================================"
encode "$CERT"

echo
echo "============================================================"
echo "2) IOS_ADHOC_PROVISIONING_PROFILE_BASE64"
echo "   Paste the ENTIRE block below as the secret value:"
echo "============================================================"
encode "$PROFILE"

echo
echo "Remaining secrets (type them directly in GitHub, do NOT commit):"
echo "  IOS_DISTRIBUTION_CERTIFICATE_PASSWORD = password of your .p12 file"
echo "  IOS_TEAM_ID                           = your 10-character Apple Team ID"
echo
echo "Add all four at:"
echo "  https://github.com/jirabhat1742-bot/slatedeck-replica/settings/secrets/actions"
echo "Then run: Actions -> Build signed iOS IPA -> Run workflow"
