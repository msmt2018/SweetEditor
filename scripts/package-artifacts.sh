#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
VERSION=""
PREBUILT_DIR="$PROJECT_DIR/prebuilt"
HEADERS_DIR="$PROJECT_DIR/include"
OUTPUT_DIR="$PROJECT_DIR/build/artifacts"
FORCE=0

usage() {
  cat <<'EOF'
Usage: bash scripts/package-artifacts.sh --version <version> [options]
  -v, --version <version>          Release version
      --prebuilt-source-dir <dir>  Android prebuilt root (default: prebuilt)
      --headers-source-dir <dir>   Public headers root (default: include)
  -o, --output-dir <dir>           Output directory (default: build/artifacts)
  -f, --force                      Overwrite existing archive
  -h, --help                       Show this help
EOF
}

while (($#)); do
  case "$1" in
    -v|--version) VERSION="$2"; shift 2 ;;
    --prebuilt-source-dir) PREBUILT_DIR="$2"; shift 2 ;;
    --headers-source-dir) HEADERS_DIR="$2"; shift 2 ;;
    -o|--output-dir) OUTPUT_DIR="$2"; shift 2 ;;
    -f|--force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
[[ -n "$VERSION" ]] || { echo "--version is required." >&2; exit 2; }
[[ -d "$HEADERS_DIR/sweeteditor" ]] || { echo "Public headers not found: $HEADERS_DIR/sweeteditor" >&2; exit 1; }
for ABI in arm64-v8a x86_64; do
  [[ -s "$PREBUILT_DIR/android/$ABI/libsweeteditor.so" ]] || {
    echo "Missing Android $ABI library: $PREBUILT_DIR/android/$ABI/libsweeteditor.so" >&2
    exit 1
  }
done
mkdir -p "$OUTPUT_DIR"
ARCHIVE="$OUTPUT_DIR/SweetEditor-$VERSION-android.zip"
if [[ -e "$ARCHIVE" && "$FORCE" -ne 1 ]]; then
  echo "Archive already exists: $ARCHIVE (use --force to overwrite)" >&2
  exit 1
fi
TEMP="$(mktemp -d)"
trap 'rm -rf "$TEMP"' EXIT
mkdir -p "$TEMP/SweetEditor-$VERSION-android/include" "$TEMP/SweetEditor-$VERSION-android/android"
cp -R "$HEADERS_DIR/sweeteditor" "$TEMP/SweetEditor-$VERSION-android/include/"
for ABI in arm64-v8a x86_64; do
  mkdir -p "$TEMP/SweetEditor-$VERSION-android/android/$ABI"
  cp "$PREBUILT_DIR/android/$ABI/libsweeteditor.so" "$TEMP/SweetEditor-$VERSION-android/android/$ABI/"
done
for FILE in LICENSE README.md; do
  [[ ! -f "$PROJECT_DIR/$FILE" ]] || cp "$PROJECT_DIR/$FILE" "$TEMP/SweetEditor-$VERSION-android/"
done
printf '{\n  "name": "SweetEditor",\n  "version": "%s",\n  "platform": "android",\n  "abis": ["arm64-v8a", "x86_64"]\n}\n' "$VERSION" > "$TEMP/SweetEditor-$VERSION-android/release.json"
rm -f "$ARCHIVE"
(
  cd "$TEMP"
  zip -qr "$ARCHIVE" "SweetEditor-$VERSION-android"
)
echo "Created $ARCHIVE"
