#!/bin/bash
# Build libVPNMpremium.dylib (arm64, iOS) on a macOS host / GitHub runner.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"
OUT="${1:-$PWD/libVPNMpremium.dylib}"
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
echo "[build] sdk    : $SDK"
echo "[build] output : $OUT"
clang -arch arm64 -dynamiclib -O2 -fno-objc-arc \
  -isysroot "$SDK" \
  -miphoneos-version-min=15.0 \
  -framework Foundation \
  -Wl,-install_name,@executable_path/Frameworks/libVPNMpremium.dylib \
  -Wl,-dead_strip \
  -o "$OUT" premium.m
file "$OUT"
ls -l "$OUT"
if command -v ldid >/dev/null 2>&1; then
  ldid -S "$OUT"
  echo "[build] ad-hoc signed with ldid"
else
  echo "[build] ldid not found, leaving unsigned (TrollStore re-signs on install)"
fi
