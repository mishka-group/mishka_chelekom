#!/usr/bin/env bash
# One shard of the showcase capture (test/device/capture_test.exs) on the booted
# emulator. The capture tests are gated on MOB_CAPTURE_DIR, so the release device
# suite never takes screenshots; here they drive each showcase page with real
# touches and save a PNG per state under $GITHUB_WORKSPACE/captures/<component>/.
# A component that fails still leaves its earlier states and a note in
# captures/failures.log; the job fails only when nothing was captured at all.
set -uo pipefail
shard="${1:?usage: android_capture.sh <shard> [shards]}"
shards="${2:-3}"
export MOB_CAPTURE_DIR="${GITHUB_WORKSPACE:-$PWD}/captures"
export MOB_CAPTURE_SHARD="$shard/$shards"
mkdir -p "$MOB_CAPTURE_DIR"

adb -s emulator-5554 shell settings put global hide_error_dialogs 1
adb -s emulator-5554 shell settings put secure show_ime_with_hard_keyboard 1

cd development/mob || exit 1
mix e2e --device emulator-5554 capture --report "${GITHUB_WORKSPACE:-$PWD}/capture-report"
status=$?

count="$(find "$MOB_CAPTURE_DIR" -name '*.png' | wc -l)"
echo "captured $count PNGs (mix e2e exit $status)"
find "$MOB_CAPTURE_DIR" -name '*.png' | sort
if [ "$count" -eq 0 ]; then
  echo "::error::capture produced no PNGs"
  adb -s emulator-5554 shell dumpsys window | grep mCurrentFocus || true
  exit 1
fi
exit 0
