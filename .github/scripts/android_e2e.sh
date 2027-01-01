#!/usr/bin/env bash
# MOB-CAPTURE BRANCH ONLY (never master): instead of the device suite, this
# shard captures showcase screenshots for the component videos
# (test/device/capture_test.exs via android_capture.sh) and pushes the PNGs
# PLUS diagnostics to the throwaway mob-capture-output-<shard> branch for
# plain git download. The push happens even on failure and even with zero
# PNGs, so a failed run still explains itself without admin log access.
#
# Token: mob-capture.yml gives this job contents: write and passes
# GITHUB_TOKEN in the emulator step env. The old Release dry-run route
# could never push: its reusable CI declares contents: read, which caps
# the custom android-e2e jobs (run 53141253988, no output branches).
set -uo pipefail
shard="${1:?usage: android_e2e.sh <shard> [shards]}"
shards="${2:-2}"
root="${GITHUB_WORKSPACE:-$PWD}"
branch="mob-capture-output-$shard"

bash "$root/.github/scripts/android_capture.sh" "$shard" "$shards"
status=$?

# ── Diagnostics, collected whatever happened ─────────────────────────────
diag="$root/diagnostics"
mkdir -p "$diag"
count="$(find "$root/captures" -name '*.png' 2>/dev/null | wc -l | tr -d ' ')"
{
  echo "shard=$shard/$shards capture_exit=$status png_count=$count"
  echo "run=${GITHUB_RUN_ID:-local} sha=${GITHUB_SHA:-local} ref=${GITHUB_REF:-local}"
  echo "--- adb devices ---"
  adb devices 2>&1 || true
  echo "--- window focus ---"
  adb -s emulator-5554 shell dumpsys window 2>/dev/null | grep -E 'mCurrentFocus|mFocusedApp' || true
  echo "--- png list ---"
  find "$root/captures" -name '*.png' 2>/dev/null | sort || true
} > "$diag/summary.txt" 2>&1
tail -n 400 "$root/capture.log" > "$diag/capture-log-tail.txt" 2>/dev/null || true
cp "$root/captures/failures.log" "$diag/failures.log" 2>/dev/null || echo "(no failures.log)" > "$diag/failures.log"
if [ -d "$root/capture-report" ]; then
  mkdir -p "$diag/report"
  cp -R "$root/capture-report/." "$diag/report/" 2>/dev/null || true
  # Logcat can be huge; keep the tail that explains a crash.
  for f in "$diag"/report/logcat-*.txt; do
    [ -f "$f" ] && tail -n 2000 "$f" > "$f.tail" && mv "$f.tail" "$f"
  done
fi
adb -s emulator-5554 logcat -d -t 500 > "$diag/logcat-tail.txt" 2>&1 || true
cat "$diag/summary.txt"

# ── Push captures + diagnostics from a clean temp repo ───────────────────
# Not `git checkout --orphan` in the workspace: that fights the dirty build
# tree. A fresh repo with only the output cannot touch anything else.
tmp="$(mktemp -d)"
mkdir -p "$tmp/captures" "$tmp/diagnostics"
cp -R "$root/captures/." "$tmp/captures/" 2>/dev/null || true
cp -R "$diag/." "$tmp/diagnostics/" 2>/dev/null || true
push_log="$root/push.log"
(
  cd "$tmp" || exit 1
  git init -q
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  git add -A
  git commit -q -m "Mob showcase captures, shard $shard, run ${GITHUB_RUN_ID:-local}, $count PNGs, capture exit $status [skip ci]"
  if [ -n "${GITHUB_TOKEN:-}" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
    git -c credential.helper='!f() { echo username=x-access-token; echo "password=$GITHUB_TOKEN"; }; f' \
      push --force "https://github.com/$GITHUB_REPOSITORY.git" "HEAD:refs/heads/$branch"
  else
    echo "no GITHUB_TOKEN/GITHUB_REPOSITORY in env; reusing checkout origin + credential header"
    url="$(git -C "$root" remote get-url origin)"
    header="$(git -C "$root" config --get http.https://github.com/.extraheader || true)"
    if [ -n "$header" ]; then
      git -c "http.https://github.com/.extraheader=$header" \
        push --force "$url" "HEAD:refs/heads/$branch"
    else
      git push --force "$url" "HEAD:refs/heads/$branch"
    fi
  fi
) > "$push_log" 2>&1
push_status=$?
cat "$push_log"
if [ "$push_status" -ne 0 ]; then
  echo "::error::capture shard $shard: pushing $branch failed (exit $push_status, $count PNGs, capture exit $status)"
  grep -a -m 3 -E 'error|denied|403|401|rejected|fatal' "$push_log" \
    | while IFS= read -r line; do
        echo "::error::capture shard $shard push: $(printf '%s' "$line" | tr -d '\r' | cut -c1-300)"
      done
  exit 1
fi
echo "pushed $branch ($count PNGs, capture exit $status)"
exit "$status"
