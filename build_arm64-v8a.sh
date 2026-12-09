#!/usr/bin/env bash
set -euo pipefail

# ---- configure these ----
NDK=/home/user/Android/Sdk/ndk/23.0.7599858
API="${API:-23}"

CPU="arm64-v8a"
ARCH="aarch64"
PREFIX="$(pwd)/android/${CPU}"

TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64"
SYSROOT="$TOOLCHAIN/sysroot"

# NDK LLVM tools for this ABI/API
CC="$TOOLCHAIN/bin/${ARCH}-linux-android${API}-clang"
CXX="$TOOLCHAIN/bin/${ARCH}-linux-android${API}-clang++"
AR="$TOOLCHAIN/bin/llvm-ar"
RANLIB="$TOOLCHAIN/bin/llvm-ranlib"
STRIP="$TOOLCHAIN/bin/llvm-strip"

# Optional externally configured variables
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
    --arch="$ARCH" \
    --enable-cross-compile \
    --sysroot="$SYSROOT" \
    --cc="$CC" \
    --cxx="$CXX" \
    --ar="$AR" \
    --ranlib="$RANLIB" \
    --strip="$STRIP" \
    --disable-static \
    --disable-indev=v4l2 --disable-outdev=v4l2 \
    --disable-indev=fbdev --disable-outdev=fbdev \
    --enable-shared \
    --extra-cflags="-O3 -fPIC -DANDROID -Dipv6mr_interface=ipv6mr_ifindex -fasm -Wno-psabi -fno-short-enums -fno-strict-aliasing $ADDI_CFLAGS" \
    --extra-ldflags="-lm -ldl -llog -Wl,--no-undefined -Wl,-z,noexecstack \
                     -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384 $ADDI_LDFLAGS"

  make -j"$(nproc)"
  make install
}

build_one