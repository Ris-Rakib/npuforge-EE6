#!/usr/bin/env bash
set -euo pipefail

: "${QNN_SDK_ROOT:?Set QNN_SDK_ROOT to your QAIRT SDK directory}"

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
android_lib="$QNN_SDK_ROOT/lib/aarch64-android"
hexagon_lib="$QNN_SDK_ROOT/lib/hexagon-v85/unsigned"
generator="$QNN_SDK_ROOT/bin/aarch64-android/qnn-context-binary-generator"
dest="$repo_root/app/src/main/jniLibs/arm64-v8a"

required=(
  "$android_lib/libQnnHtp.so"
  "$android_lib/libQnnHtpPrepare.so"
  "$android_lib/libQnnSystem.so"
  "$android_lib/libQnnHtpNetRunExtensions.so"
  "$android_lib/libQnnHtpV85Stub.so"
  "$hexagon_lib/libQnnHtpV85.so"
  "$hexagon_lib/libQnnHtpV85Skel.so"
  "$generator"
)

for file in "${required[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "Missing required QAIRT file: $file" >&2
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
  install -m 0644 "$android_lib/$name" "$dest/$name"
done

for name in libQnnHtpV85.so libQnnHtpV85Skel.so; do
  install -m 0644 "$hexagon_lib/$name" "$dest/$name"
done

install -m 0755 "$generator" "$dest/libqnncontextgen.so"

echo "Staged QAIRT v85 files in $dest"
