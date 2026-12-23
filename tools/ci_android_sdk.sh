#!/usr/bin/env bash
# Resolve the Android build tools only on disposable hosted runners.
set -euo pipefail
[[ "$GITHUB_ACTIONS" = true && "$RUNNER_ENVIRONMENT" = github-hosted ]]
sha256sum --strict --check .github/ci/gradle-wrapper.sha256
[[ ! -e keystore.properties && ! -e local.properties && ! -e AGENTS.local.md ]]
packages=()
for package in 'platforms;android-34' 'platforms;android-37.0' 'build-tools;36.1.0' 'ndk;26.1.10909125' 'cmake;3.22.1'; do
  if [[ ! -s "$ANDROID_HOME/${package/;/\/}/source.properties" ]]; then
    packages+=("$package")
  fi
done
if (( ${#packages[@]} )); then
  "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --sdk_root="$ANDROID_HOME" --install "${packages[@]}"
fi
test -s "$ANDROID_HOME/platforms/android-37.0/android.jar"
test -x "$ANDROID_HOME/build-tools/36.1.0/aapt"
test -x "$ANDROID_HOME/cmake/3.22.1/bin/cmake"
test -x "$ANDROID_HOME/ndk/26.1.10909125/toolchains/llvm/prebuilt/linux-x86_64/bin/clang"
