#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later

# Builds ikernel for Android arm64 into build/android.
# Tuned for the Snapdragon 888 (Cortex-X1/A78/A55, ARMv8.2-A): LSE atomics inline instead of
# the __aarch64_* outline helpers, RCpc acquire loads, A78 scheduling, ThinLTO.
# IKERNEL_CPU_FLAGS= IKERNEL_LTO=OFF scripts/build.sh builds the generic one.
set -e
cd "$(dirname "$0")/.."
NDK="${ANDROID_NDK:-$HOME/dev/env/android-sdk/ndk/29.0.14206865}"
cmake -S . -B build/android -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-33 \
  -DIKERNEL_CPU_FLAGS="${IKERNEL_CPU_FLAGS-"-march=armv8.2-a+lse+rcpc+dotprod+fp16 -mtune=cortex-a78"}" \
  -DIKERNEL_LTO="${IKERNEL_LTO:-ON}" >/dev/null
cmake --build build/android
