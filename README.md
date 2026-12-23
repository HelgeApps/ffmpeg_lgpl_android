Build FFmpeg 3.2.4 as LGPL shared libraries for Android WITHOUT x264 (and other GPL libraries) and WITHOUT --enable-gpl/--enable-nonfree

FFmpeg code is unmodified here (unchanged)

Supported architectures
----
* armeabi-v7a
* arm64-v8a
* x86
* x86_64

Android Build Instructions
----
Download the [Android NDK](https://developer.android.com/ndk/downloads/older_releases) for your target ABI.

| Target ABIs | Target NDK | Build script setup |
| --- | --- | --- |
| `arm64-v8a`, `x86_64` (64-bit) | r27 | Set `NDK` in `build_arm64-v8a.sh` and `build_x86_64.sh` to your r27 installation. Both scripts currently point to r28.2. |
| `armeabi-v7a`, `x86` (32-bit) | r23 | The scripts read `NDK` from the environment but still require GCC 4.9. They need to be updated for Clang before they can use r23. |

`build_all.sh` runs all four scripts, so the 32-bit limitation also affects the full build.

* Run following commands to compile FFmpeg for Android
  1. sudo apt-get --quiet --yes install build-essential git autoconf libtool pkg-config gperf gettext yasm python-lxml
  2. ./build_all.sh
* Find the shared libraries in android directory.

LICENSE
----
* Check LICENSE.md and COPYING.LGPLv2.1 files
* Also https://www.ffmpeg.org/legal.html
  
More about FFmpeg
----
* https://www.ffmpeg.org/
* https://github.com/FFmpeg/FFmpeg
* https://github.com/FFmpeg/FFmpeg/tree/n3.2.4
