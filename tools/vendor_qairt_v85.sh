#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /path/to/QAIRT-SDK" >&2
  exit 2
fi

sdk_root="$(cd "$1" && pwd)"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
vendor="$repo_root/vendor/qairt-v85"

android="$sdk_root/lib/aarch64-android"
hexagon="$sdk_root/lib/hexagon-v85/unsigned"
generator="$sdk_root/bin/aarch64-android/qnn-context-binary-generator"

required=(
  "$android/libQnnHtp.so"
  "$android/libQnnHtpPrepare.so"
  "$android/libQnnSystem.so"
  "$android/libQnnHtpNetRunExtensions.so"
  "$android/libQnnHtpV85Stub.so"
  "$hexagon/libQnnHtpV85.so"
  "$hexagon/libQnnHtpV85Skel.so"
  "$generator"
)

for file in "${required[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "Missing expected QAIRT file: $file" >&2
    exit 1
  fi
done

mkdir -p \
  "$vendor/lib/aarch64-android" \
  "$vendor/lib/hexagon-v85/unsigned" \
  "$vendor/bin/aarch64-android"

for name in \
  libQnnHtp.so \
  libQnnHtpPrepare.so \
  libQnnSystem.so \
  libQnnHtpNetRunExtensions.so \
  libQnnHtpV85Stub.so
do
  install -m 0644 "$android/$name" "$vendor/lib/aarch64-android/$name"
done

for name in libQnnHtpV85.so libQnnHtpV85Skel.so; do
  install -m 0644 "$hexagon/$name" "$vendor/lib/hexagon-v85/unsigned/$name"
done

install -m 0755 "$generator" \
  "$vendor/bin/aarch64-android/qnn-context-binary-generator"

echo "QAIRT files copied to $vendor"
find "$vendor" -type f -print
