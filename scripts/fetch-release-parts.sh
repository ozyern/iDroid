#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later

# Takes the parts a build without a Mac cannot make (the iOS Metal bundle, audio driver,
# DNS and installer daemons, camera plugin), plus the GPU host and Turnip, from an official
# release APK built from the same sources, and lays them out under build/ where
# scripts/build-apk.sh looks for them.
#   scripts/fetch-release-parts.sh [TAG]      (default: the last v* tag reachable from HEAD)
# Use a TAG whose commit is HEAD's base: the bundle and gpu-host speak one wire version.
set -eu
cd "$(dirname "$0")/.."
TAG="${1:-$(git describe --tags --abbrev=0 --match 'v[0-9]*')}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
gh release download "$TAG" -R tiann/iDroid -p "iDroid-$TAG.apk" -D "$TMP"
mkdir "$TMP/x" && unzip -q "$TMP/iDroid-$TAG.apk" -d "$TMP/x"
A="$TMP/x/assets" L="$TMP/x/lib/arm64-v8a"

rm -rf build/gpu build/guest-audio build/guest-dns build/guest-installer build/camera
mkdir -p build/gpu/host/bin build/gpu/host/lib build/gpu/driver build/guest-audio \
  build/guest-dns build/guest-installer/clip build/camera
cp "$L/libgpuhost.so" build/gpu/host/bin/gpu-host
cp "$L/libreims_vgpu_compile.so" build/gpu/host/bin/reims-vgpu-compile
cp "$L/libreims_vgpu.so" build/gpu/host/lib/
for b in gpu gpu-watch gpu-mac; do
  d=build/gpu/bundle${b#gpu}
  [ -d "$A/$b/reims-graphics.bundle" ] && mkdir -p "$d" && cp -R "$A/$b/reims-graphics.bundle" "$d/"
done
for f in libvulkan_freedreno libidroid_vulkan libfile_redirect_hook libgsl_alloc_hook libhook_impl libmain_hook; do
  [ -f "$L/$f.so" ] && cp "$L/$f.so" build/gpu/driver/
done
# Turnip's and libadrenotools' notices: the release's NOTICES.txt from Mesa's section on.
sed -n '/^== Mesa /,$p' "$A/NOTICES.txt" > build/gpu/driver/LICENSES.txt
cp -R "$A/audio/iDroidAudio.driver" build/guest-audio/
cp "$A/daemons/idroid-dns" build/guest-dns/
cp "$A/daemons/idroid-installd" build/guest-installer/
[ -d "$A/clip/Payload" ] && cp -R "$A/clip/Payload" build/guest-installer/clip/
[ -f "$A/camera/ISP.mediacapture" ] && cp "$A/camera/ISP.mediacapture" build/camera/
echo "fetch-release-parts.sh: parts of $TAG in build/; now scripts/build-apk.sh"
