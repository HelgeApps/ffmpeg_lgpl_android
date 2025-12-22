#!/usr/bin/env bash
set -euo pipefail

# ---- configure these ----
NDK=/home/user/Android/Sdk/ndk/23.0.7599858
API="${API:-23}"   # 23 is fine for x86_64; raise if you need newer APIs

CPU="x86_64"
PREFIX="$(pwd)/android/${CPU}"

TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64"
SYSROOT="$TOOLCHAIN/sysroot"

# NDK LLVM tools for this ABI/API
CC="$TOOLCHAIN/bin/${CPU}-linux-android${API}-clang"
CXX="$TOOLCHAIN/bin/${CPU}-linux-android${API}-clang++"
AR="$TOOLCHAIN/bin/llvm-ar"
RANLIB="$TOOLCHAIN/bin/llvm-ranlib"
STRIP="$TOOLCHAIN/bin/llvm-strip"

# Optional: keep your own knobs if you already have them set outside
COMMON="${COMMON:-}"
CONFIGURATION="${CONFIGURATION:-}"
ADDI_CFLAGS="${ADDI_CFLAGS:-}"
ADDI_LDFLAGS="${ADDI_LDFLAGS:-}"

rm -f "$(pwd)/compat/strtod.o" || true

build_one() {
  make distclean >/dev/null 2>&1 || true

  ./configure \
    --prefix="$PREFIX" \
    $COMMON \
    $CONFIGURATION \
    --target-os=android \
    --arch=x86_64 \
    --enable-cross-compile \
    --sysroot="$SYSROOT" \
    --cc="$CC" \
    --cxx="$CXX" \
    --ar="$AR" \
    --ranlib="$RANLIB" \
    --strip="$STRIP" \
    --disable-static \
    --disable-indev=v4l2 --disable-outdev=v4l2 --disable-indev=fbdev --disable-outdev=fbdev \
    --enable-shared \
    --disable-asm \
    --extra-cflags="-O3 -Wall -pipe -fPIC -DANDROID -DNDEBUG -march=atom -msse3 -ffast-math -mfpmath=sse $ADDI_CFLAGS" \
    --extra-ldflags="-lm -lz -Wl,--no-undefined -Wl,-z,noexecstack \
                     -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384 $ADDI_LDFLAGS"

  make -j"$(nproc)"
  make install
}

build_one
