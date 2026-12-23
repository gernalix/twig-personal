# Media3 FFmpeg decoder

The Java and JNI wrapper sources are taken from AndroidX Media3 1.11.2,
commit `c2ad13e8f34b72c4b4bf63bfa0af811e0f129e14`, under the Apache 2.0
license. The four checked-in JNI libraries are built locally with NDK
26.1.10909125 and FFmpeg commit `37c90f55d8b6c3948c79449b04755527b4ae1351`,
using the audio decoder list from Jellyfin's `v1.9.0+1` build configuration.
The FFmpeg sources are available at https://github.com/FFmpeg/FFmpeg/tree/37c90f55d8b6c3948c79449b04755527b4ae1351.

`tools/rebuild-media3-ffmpeg.sh` regenerates all four native libraries on Fedora.
The native libraries retain 16 KiB ELF segment alignment for newer Android devices.
The Android library module builds the corresponding Java wrapper from source
against the exact Media3 version. Keep the Java/JNI source revision and Media3
version in lockstep. The instrumentation test decodes a generated AC-3 tone
and checks the resulting PCM, channel count and sample rate.
