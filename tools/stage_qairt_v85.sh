#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sdk_root="${QNN_SDK_ROOT:-$repo_root/vendor/qairt-v85}"
android="$sdk_root/lib/aarch64-android"
hexagon="$sdk_root/lib/hexagon-v85/unsigned"
generator="$sdk_root/bin/aarch64-android/qnn-context-binary-generator"
dest="$repo_root/app/src/main/jniLibs/arm64-v8a"

for file in \
  "$android/libQnnHtp.so" \
  "$android/libQnnHtpPrepare.so" \
  "$android/libQnnSystem.so" \
  "$android/libQnnHtpNetRunExtensions.so" \
  "$android/libQnnHtpV85Stub.so" \
  "$hexagon/libQnnHtpV85.so" \
  "$hexagon/libQnnHtpV85Skel.so" \
  "$generator"
do
  if [[ ! -f "$file" ]]; then
    echo "Missing required QAIRT file: $file" >&2
    echo "First run tools/vendor_qairt_v85.sh with your QAIRT SDK path." >&2
    exit 1
  fi
done

mkdir -p "$dest"

for name in \
  libQnnHtp.so \
  libQnnHtpPrepare.so \
  libQnnSystem.so \
  libQnnHtpNetRunExtensions.so \
  libQnnHtpV85Stub.so
do
  install -m 0644 "$android/$name" "$dest/$name"
done

for name in libQnnHtpV85.so libQnnHtpV85Skel.so; do
  install -m 0644 "$hexagon/$name" "$dest/$name"
done

install -m 0755 "$generator" "$dest/libqnncontextgen.so"
echo "Staged QAIRT V85 files into $dest"
