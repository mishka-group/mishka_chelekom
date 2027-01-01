#!/usr/bin/env bash
# MOB-CAPTURE BRANCH ONLY (never master).
# One shard of the showcase capture (test/device/capture_test.exs) on the booted
# emulator. The capture tests are gated on MOB_CAPTURE_DIR, so the release device
# suite never takes screenshots; here they drive each showcase page with real
# touches and save a PNG per state under $GITHUB_WORKSPACE/captures/<component>/.
# A component that fails still leaves its earlier states and a note in
# captures/failures.log; the job fails only when nothing was captured at all.
#
# Self-diagnosing: the whole mix e2e output is tee'd to capture.log, and on
# failure the first real error lines are emitted as ::error:: annotations
# (visible without admin log access). android_e2e.sh pushes capture.log,
# failures.log, the report and adb state to mob-capture-output-<shard>
# even when this script fails or captures nothing.
set -uo pipefail
shard="${1:?usage: android_capture.sh <shard> [shards]}"
shards="${2:-2}"
root="${GITHUB_WORKSPACE:-$PWD}"
export MOB_CAPTURE_DIR="$root/captures"
export MOB_CAPTURE_SHARD="$shard/$shards"
export ANDROID_SERIAL="emulator-5554"
mkdir -p "$MOB_CAPTURE_DIR" "$root/capture-report"
log="$root/capture.log"
: > "$log"

{
  echo "shard=$shard/$shards MOB_CAPTURE_DIR=$MOB_CAPTURE_DIR ANDROID_SERIAL=$ANDROID_SERIAL"
  echo "run=${GITHUB_RUN_ID:-local} sha=${GITHUB_SHA:-local} ref=${GITHUB_REF:-local}"
  adb devices || true
} >> "$log" 2>&1

adb -s emulator-5554 shell settings put global hide_error_dialogs 1 >> "$log" 2>&1 || true
adb -s emulator-5554 shell settings put secure show_ime_with_hard_keyboard 1 >> "$log" 2>&1 || true

cd "$root/development/mob" || exit 1
# Options before the target name, so OptionParser never has to guess.
# timeout: leave room inside the 75-minute job to push diagnostics even if
# a component hangs; a killed run still pushes whatever PNGs exist.
timeout --signal=TERM --kill-after=60 2400 \
  mix e2e --device emulator-5554 --report "$root/capture-report" capture \
  2>&1 | tee -a "$log"
status="${PIPESTATUS[0]}"

count="$(find "$MOB_CAPTURE_DIR" -name '*.png' | wc -l | tr -d ' ')"
echo "captured $count PNGs (mix e2e exit $status)" | tee -a "$log"
find "$MOB_CAPTURE_DIR" -name '*.png' | sort | tee -a "$log" || true
if [ -f "$MOB_CAPTURE_DIR/failures.log" ]; then
  echo "--- captures/failures.log ---" | tee -a "$log"
  cat "$MOB_CAPTURE_DIR/failures.log" | tee -a "$log"
fi

annotate() {
  # First real error lines as annotations: readable on the run page and via
  # the annotations API, no admin log download needed.
  grep -a -m 5 -E '\*\* \(|Mix\.raise|error:|Error|failed|FAIL|no summary|not reachable|does not answer|produced no|exit [1-9]' "$log" \
    | while IFS= read -r line; do
        line="$(printf '%s' "$line" | tr -d '\r' | cut -c1-300)"
        echo "::error::capture shard $shard: $line"
      done
}

if [ "$count" -eq 0 ]; then
  echo "::error::capture shard $shard produced no PNGs (mix e2e exit $status); diagnostics pushed to mob-capture-output-$shard"
  annotate
  adb -s emulator-5554 shell dumpsys window 2>/dev/null | grep mCurrentFocus || true
  exit 1
fi
if [ "$status" -ne 0 ]; then
  echo "::error::capture shard $shard captured $count PNGs but mix e2e exited $status; diagnostics pushed to mob-capture-output-$shard"
  annotate
  exit "$status"
fi
exit 0
