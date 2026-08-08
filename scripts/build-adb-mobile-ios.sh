#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/adb-mobile"
BUILD="$ROOT/build"
DIST="$ROOT/dist"

mkdir -p "$BUILD" "$DIST"

echo "==> Source root: $SRC"
echo "==> iOS deployment target: ${IOS_DEPLOYMENT_TARGET:-12.0}"

cd "$SRC"

if [ -f build.sh ]; then
  echo "==> Found build.sh, trying project build script first"
  chmod +x build.sh
  IOS_DEPLOYMENT_TARGET="${IOS_DEPLOYMENT_TARGET:-12.0}" ./build.sh || true
fi

if find "$SRC" -name "*.a" -o -name "*.xcframework" -o -name "*.framework" | grep -q .; then
  echo "==> Existing build script produced library artifacts"
  find "$SRC" -name "*.a" -o -name "*.xcframework" -o -name "*.framework" -print0 | while IFS= read -r -d '' file; do
    cp -R "$file" "$DIST/"
  done
  exit 0
fi

cd "$ROOT"

if [ -f "$SRC/CMakeLists.txt" ]; then
  echo "==> Found CMakeLists.txt, trying iOS CMake build"
  IOS_SDK_PATH="$(xcrun --sdk iphoneos --show-sdk-path)"
  CLANG="$(xcrun --sdk iphoneos -f clang)"
  CLANGXX="$(xcrun --sdk iphoneos -f clang++)"

  cmake -S "$SRC" -B "$BUILD/iphoneos" \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_SYSROOT="$IOS_SDK_PATH" \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET="${IOS_DEPLOYMENT_TARGET:-12.0}" \
    -DCMAKE_C_COMPILER="$CLANG" \
    -DCMAKE_CXX_COMPILER="$CLANGXX" \
    -DCMAKE_BUILD_TYPE=Release

  cmake --build "$BUILD/iphoneos" --config Release --parallel 3
fi

find "$ROOT" -name "*.a" -o -name "*.xcframework" -o -name "*.framework" -print0 | while IFS= read -r -d '' file; do
  case "$file" in
    "$DIST"/*) ;;
    *) cp -R "$file" "$DIST/" ;;
  esac
done

if ! find "$DIST" -name "*.a" -o -name "*.xcframework" -o -name "*.framework" | grep -q .; then
  echo "No iOS library artifact was produced."
  echo "The source layout may need a repository-specific build command."
  exit 1
fi

echo "==> Produced artifacts:"
find "$DIST" -maxdepth 3 -type f -o -type d | sort

