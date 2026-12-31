#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Build Android scaffolding in a separate temporary directory so flutter create
# can never overwrite the authored Dart code, question bank, pubspec or tests.
if [[ ! -f android/app/src/main/AndroidManifest.xml ]]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  flutter create --platforms=android --org com.doglacik --project-name quizvion --no-pub --description 'Quizvion' "$tmp/quizvion"
  cp -a "$tmp/quizvion/android" android
  if [[ ! -f .metadata && -f "$tmp/quizvion/.metadata" ]]; then
    cp "$tmp/quizvion/.metadata" .metadata
  fi
fi
python3 scripts/configure_android.py
