#!/usr/bin/env bash
# MOB-CAPTURE BRANCH ONLY (never master): only the Mob demo app is built.
# Everything the capture needs before the emulator boots, so Gradle and zig
# have the runner to themselves: the debug APK (`mix e2e` installs it; its
# own native step is then incremental) and the test build.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
# bash explicitly: snapshot pushes drop the executable bit on scripts.
bash "$here/android_prepare.sh"

cd development/mob
MIX_ENV=test mix compile

# Compile-check the capture test now, before the emulator: `mix compile`
# does not compile test/device/*_test.exs, so a capture_test.exs compile
# error would otherwise surface only inside the emulator step, after the
# APK install, with no diagnostics branch. Fail fast with an annotation.
if ! MIX_ENV=test mix run --no-start -e '
  Code.require_file("test/test_helper.exs")
  Code.compile_file("test/device/capture_test.exs")
  IO.puts("capture_test.exs compiles")
'; then
  echo "::error::capture_test.exs does not compile (see lines above)"
  exit 1
fi
