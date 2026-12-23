#!/usr/bin/env bash
# The library test APK contains the decoder, its JNI libraries and the synthetic AC-3 asset.
set -euo pipefail
[[ "$GITHUB_ACTIONS" = true && "$RUNNER_ENVIRONMENT" = github-hosted ]]
mapfile -t devices < <(adb devices | awk 'NR > 1 && NF {print $1}')
[[ "${#devices[@]}" = 1 && "${devices[0]}" == emulator-* ]]
target=(adb -s "${devices[0]}")
if [[ "$("${target[@]}" shell getprop ro.kernel.qemu | tr -d '\r')" != 1 &&
      "$("${target[@]}" shell getprop ro.boot.qemu | tr -d '\r')" != 1 ]]; then
  echo 'Expected the disposable Android emulator' >&2
  exit 1
fi
shopt -s nullglob
apks=(media3-ffmpeg-decoder/build/outputs/apk/androidTest/debug/*.apk)
[[ "${#apks[@]}" = 1 && -s "${apks[0]}" ]]
"${target[@]}" install -t "${apks[0]}"
report="$RUNNER_TEMP/decoder.txt"
timeout 120s "${target[@]}" shell am instrument -w \
  -e class androidx.media3.decoder.ffmpeg.DecoderSmokeTest \
  androidx.media3.decoder.ffmpeg.test/androidx.test.runner.AndroidJUnitRunner \
  | tr -d '\r' | tee "$report"
# adb can exit zero even when instrumentation failed or ran no tests.
grep -Eq '^OK \(1 test\)[[:space:]]*$' "$report"
if grep -Eq 'INSTRUMENTATION_FAILED|INSTRUMENTATION_ABORTED|FAILURES!!!' "$report"; then exit 1; fi
