#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Build Android scaffolding in a separate temporary directory so flutter create
# can never overwrite the authored Dart code, question bank, pubspec or tests.
if [[ ! -f android/app/src/main/AndroidManifest.xml ]]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  flutter create --platforms=android --org com.bilgiarena --project-name app --no-pub --description 'BilgiArena' "$tmp/app"
  cp -a "$tmp/app/android" android
  if [[ ! -f .metadata && -f "$tmp/app/.metadata" ]]; then
    cp "$tmp/app/.metadata" .metadata
  fi
fi
python3 scripts/configure_android.py
