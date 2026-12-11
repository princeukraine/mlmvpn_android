#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

tmp_dir="$(mktemp -d)"
cleanup() {
  rm -f \
    "$tmp_dir/Psiphon-Android-Library.zip" \
    "$tmp_dir/libv2ray.aar" \
    "$tmp_dir/wsnet.aar" \
    "$tmp_dir/third_party/psiphontunnel-2.0.39.aar" \
    "$tmp_dir/app/libs/psiphontunnel-2.0.39.aar" \
    "$tmp_dir/app/libs/psiphontunnel-2.0.39-ns.aar"
  rmdir "$tmp_dir/third_party" "$tmp_dir/app/libs" "$tmp_dir/app" "$tmp_dir" 2>/dev/null || true
}
trap cleanup EXIT

download() {
  curl --fail --location --silent --show-error --retry 3 --retry-delay 2 "$1" --output "$2"
}

verify_sha256() {
  local file="$1"
  local expected="$2"
  if ! printf '%s  %s\n' "$expected" "$file" | sha256sum --check -; then
    echo "SHA-256 verification failed for $file" >&2
    exit 1
  fi
}

WSNET_URL='https://raw.githubusercontent.com/Windscribe/Android-App/v4.3/base/src/main/libs/wsnet.aar'
WSNET_SHA256='5b0145d526aa10f6b7ec094639bfc8dc2f187d76d1b70915cf4da4802b822f11'

PSIPHON_ZIP_URL='https://github.com/Psiphon-Labs/psiphon-tunnel-core/releases/download/v2.0.39/Psiphon-Android-Library.zip'
PSIPHON_ZIP_SHA256='51f07acfd548e468d9edc9fe1818c110cd021508d506bfe3dfb33f5e54dd79b3'
PSIPHON_AAR_PATH='Psiphon-Android-Library/ca.psiphon.aar'

# AndroidLibXrayLite has no v26.11.12 tag; use its available v26.10.31 release.
LIBV2RAY_TAG='v26.10.31'
LIBV2RAY_URL="https://github.com/2dust/AndroidLibXrayLite/releases/download/${LIBV2RAY_TAG}/libv2ray.aar"
LIBV2RAY_SHA256='2efdf731b1ed624eb1cb0d5a4d0aa95c0672e89f9702226d1ba2dc90308630b6'

download "$WSNET_URL" "$tmp_dir/wsnet.aar"
verify_sha256 "$tmp_dir/wsnet.aar" "$WSNET_SHA256"

download "$PSIPHON_ZIP_URL" "$tmp_dir/Psiphon-Android-Library.zip"
verify_sha256 "$tmp_dir/Psiphon-Android-Library.zip" "$PSIPHON_ZIP_SHA256"
if ! unzip -Z1 "$tmp_dir/Psiphon-Android-Library.zip" | grep -Fxq "$PSIPHON_AAR_PATH"; then
  echo "Expected $PSIPHON_AAR_PATH in the Psiphon Android library archive" >&2
  exit 1
fi

download "$LIBV2RAY_URL" "$tmp_dir/libv2ray.aar"
verify_sha256 "$tmp_dir/libv2ray.aar" "$LIBV2RAY_SHA256"

mkdir -p "$tmp_dir/third_party" "$tmp_dir/app/libs"
unzip -p "$tmp_dir/Psiphon-Android-Library.zip" "$PSIPHON_AAR_PATH" \
  > "$tmp_dir/third_party/psiphontunnel-2.0.39.aar"

# Follow third_party/README.md: copy the pristine AAR, repackage it, then remove the original.
cp "$tmp_dir/third_party/psiphontunnel-2.0.39.aar" "$tmp_dir/app/libs/"
python3 scripts/repackage-psiphon-aar.py "$tmp_dir/app/libs/psiphontunnel-2.0.39.aar"
rm "$tmp_dir/app/libs/psiphontunnel-2.0.39.aar"

mkdir -p app/libs
mv "$tmp_dir/wsnet.aar" app/libs/wsnet.aar
mv "$tmp_dir/libv2ray.aar" app/libs/libv2ray.aar
mv "$tmp_dir/app/libs/psiphontunnel-2.0.39-ns.aar" app/libs/psiphontunnel-2.0.39-ns.aar
