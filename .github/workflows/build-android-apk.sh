
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

python3 scripts/validate_package.py

for tool in cargo cargo-apk2 aapt2 zipalign apksigner; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "ERROR: required Android build tool not found: $tool" >&2
    exit 127
  }
done

if [[ -z "${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}" ]]; then
  echo "ERROR: Set ANDROID_NDK_HOME to the installed Android NDK directory." >&2
  exit 2
fi

cargo apk2 build -p columbia-app --target aarch64-linux-android --lib --release

mkdir -p dist
mapfile -t APKS < <(find target -type f -name '*.apk' -print | sort)

if [[ ${#APKS[@]} -ne 1 ]]; then
  echo "ERROR: Expected exactly one APK from cargo-apk2; found ${#APKS[@]}." >&2
  printf '%s\n' "${APKS[@]}" >&2
  exit 1
fi

cp "${APKS[0]}" dist/Columbia-Studio-0.3.0-Android-arm64.apk

unzip -t dist/Columbia-Studio-0.3.0-Android-arm64.apk >/dev/null
apksigner verify --verbose dist/Columbia-Studio-0.3.0-Android-arm64.apk

echo "APK package validated: dist/Columbia-Studio-0.3.0-Android-arm64.apk"
