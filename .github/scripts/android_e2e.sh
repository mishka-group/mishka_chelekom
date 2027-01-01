#!/usr/bin/env bash
# MOB-CAPTURE BRANCH ONLY (never master): instead of the device suite, this
# shard captures showcase screenshots for the component videos
# (test/device/capture_test.exs via android_capture.sh) and pushes the PNGs
# to the throwaway mob-capture-output-<shard> branch for plain git download.
# It runs through the existing Release workflow dry-run (empty version) on
# this branch, whose token may write contents; it publishes nothing.
set -uo pipefail
shard="${1:?usage: android_e2e.sh <shard> [shards]}"
shards="${2:-2}"
root="${GITHUB_WORKSPACE:-$PWD}"

bash "$root/.github/scripts/android_capture.sh" "$shard" "$shards"
status=$?

if [ -n "$(find "$root/captures" -name '*.png' -print -quit 2>/dev/null)" ]; then
  cd "$root" || exit 1
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  git checkout --orphan "capture-output-$shard"
  git rm -rf --cached . >/dev/null 2>&1 || true
  git add -f captures
  git commit -m "Mob showcase captures, shard $shard, run ${GITHUB_RUN_ID:-local} [skip ci]"
  git push --force origin "HEAD:refs/heads/mob-capture-output-$shard" || status=1
else
  echo "no captures to push"
  status=1
fi
exit "$status"
