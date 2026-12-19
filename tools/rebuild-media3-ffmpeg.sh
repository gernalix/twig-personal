#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
module="$repo/media3-ffmpeg-decoder"
: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK directory}"
ndk="$ANDROID_HOME/ndk/26.1.10909125"
cmake="$ANDROID_HOME/cmake/3.22.1/bin/cmake"
ninja="$ANDROID_HOME/cmake/3.22.1/bin/ninja"
strip="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip"
revision=37c90f55d8b6c3948c79449b04755527b4ae1351
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/jni" "$scratch/ffmpeg" "$scratch/output"
cp "$module/src/main/jni/"{ffmpeg_jni.cc,CMakeLists.txt,build_ffmpeg.sh} "$scratch/jni/"
git -C "$scratch/ffmpeg" init --quiet
git -C "$scratch/ffmpeg" remote add origin https://github.com/FFmpeg/FFmpeg.git
git -C "$scratch/ffmpeg" fetch --depth 1 origin "$revision"
git -C "$scratch/ffmpeg" checkout --detach FETCH_HEAD
test "$(git -C "$scratch/ffmpeg" rev-parse HEAD)" = "$revision"
ln -s "$scratch/ffmpeg" "$scratch/jni/ffmpeg"
bash "$scratch/jni/build_ffmpeg.sh" "$scratch" "$ndk" linux-x86_64 23 \
    flac alac pcm_mulaw pcm_alaw mp3 aac ac3 eac3 dca mlp truehd
for abi in arm64-v8a armeabi-v7a x86 x86_64; do
    "$cmake" -S "$scratch/jni" -B "$scratch/build-$abi" -G Ninja \
        -DCMAKE_MAKE_PROGRAM="$ninja" -DCMAKE_TOOLCHAIN_FILE="$ndk/build/cmake/android.toolchain.cmake" \
        -DANDROID_ABI="$abi" -DANDROID_PLATFORM=android-23 \
        -DANDROID_STL=c++_static -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_SHARED_LINKER_FLAGS=-Wl,-z,max-page-size=16384
    "$cmake" --build "$scratch/build-$abi" --parallel 4
    mkdir -p "$scratch/output/$abi"
    "$strip" --strip-unneeded -o "$scratch/output/$abi/libffmpegJNI.so" "$scratch/build-$abi/libffmpegJNI.so"
    "$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf" -lW "$scratch/output/$abi/libffmpegJNI.so" |
        awk '$1 == "LOAD" { if ($NF != "0x4000") exit 1; count++ } END { if (!count) exit 1 }'
done
for abi in arm64-v8a armeabi-v7a x86 x86_64; do
    install -m 644 "$scratch/output/$abi/libffmpegJNI.so" "$module/src/main/jniLibs/$abi/libffmpegJNI.so"
done
