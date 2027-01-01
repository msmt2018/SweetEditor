#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$PROJECT_DIR/build/android"
OUTPUT_DIR="$PROJECT_DIR/prebuilt"
ANDROID_NDK="${ANDROID_NDK:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}"

usage() {
  cat <<'EOF'
Usage: bash scripts/build-release.sh [options]
  -b, --build <path>       Build directory (default: build/android)
  -o, --output <path>      Output root (default: prebuilt)
  -s, --src <path>         Project root (default: repository root)
      --android-ndk <path> Android NDK directory
  -p, --platform android   Optional compatibility argument; only android is supported
  -h, --help               Show this help
EOF
}

while (($#)); do
  case "$1" in
    -b|--build) BUILD_DIR="$2"; shift 2 ;;
    -o|--output) OUTPUT_DIR="$2"; shift 2 ;;
    -s|--src) PROJECT_DIR="$2"; shift 2 ;;
    --android-ndk) ANDROID_NDK="$2"; shift 2 ;;
    -p|--platform)
      [[ "$2" == "android" ]] || { echo "Only Android target builds are supported." >&2; exit 2; }
      shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -n "$ANDROID_NDK" && -d "$ANDROID_NDK" ]] || {
  echo "Set ANDROID_NDK, ANDROID_NDK_HOME, or pass --android-ndk." >&2
  exit 2
}
command -v cmake >/dev/null || { echo "cmake is required." >&2; exit 2; }

case "$(uname -s)" in
  Linux*) HOST_TAG="linux-x86_64" ;;
  Darwin*)
    case "$(uname -m)" in
      arm64) HOST_TAG="darwin-arm64" ;;
      *) HOST_TAG="darwin-x86_64" ;;
    esac ;;
  MINGW*|MSYS*|CYGWIN*) HOST_TAG="windows-x86_64" ;;
  *) echo "Unsupported build host: $(uname -s)" >&2; exit 2 ;;
esac

STRIP_TOOL="$ANDROID_NDK/toolchains/llvm/prebuilt/$HOST_TAG/bin/llvm-strip"
[[ -x "$STRIP_TOOL" ]] || STRIP_TOOL="$STRIP_TOOL.exe"
[[ -x "$STRIP_TOOL" ]] || { echo "NDK llvm-strip not found for $HOST_TAG." >&2; exit 2; }

for ABI in arm64-v8a x86_64; do
  ABI_BUILD_DIR="$BUILD_DIR/$ABI"
  ABI_OUTPUT_DIR="$OUTPUT_DIR/android/$ABI"
  mkdir -p "$ABI_BUILD_DIR" "$ABI_OUTPUT_DIR"

  cmake -S "$PROJECT_DIR" -B "$ABI_BUILD_DIR" \
    -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI="$ABI" \
    -DANDROID_PLATFORM=android-21 \
    -DANDROID_STL=c++_static \
    -DSWEETEDITOR_BUILD_SHARED=ON \
    -DSWEETEDITOR_BUILD_STATIC=OFF \
    -DSWEETEDITOR_BUILD_ANDROID_JNI=ON \
    -DSWEETEDITOR_BUILD_TESTS=OFF \
    -DCMAKE_BUILD_TYPE=Release

  cmake --build "$ABI_BUILD_DIR" --config Release --parallel
  LIBRARY="$(find "$ABI_BUILD_DIR" -type f -name 'libsweeteditor.so' -print -quit)"
  [[ -n "$LIBRARY" ]] || { echo "libsweeteditor.so was not produced for $ABI." >&2; exit 1; }
  cp -f "$LIBRARY" "$ABI_OUTPUT_DIR/libsweeteditor.so"
  "$STRIP_TOOL" --strip-unneeded "$ABI_OUTPUT_DIR/libsweeteditor.so"
  echo "Built $ABI_OUTPUT_DIR/libsweeteditor.so"
done
