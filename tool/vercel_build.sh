#!/usr/bin/env bash
set -euo pipefail

# Vercel's build image does not include Flutter, so install a pinned SDK.
FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.5}"
FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter}"

if [ "${USE_SYSTEM_FLUTTER:-0}" = "1" ] && command -v flutter >/dev/null 2>&1; then
  echo "Using the Flutter SDK already available on PATH."
else
  if [ ! -d "$FLUTTER_HOME" ]; then
    echo "Installing Flutter $FLUTTER_VERSION into $FLUTTER_HOME"
    git clone --depth 1 --branch "$FLUTTER_VERSION" \
      https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi

flutter --version
flutter config --enable-web
flutter pub get
flutter build web --release \
  --dart-define="SUPABASE_URL=${SUPABASE_URL:-}" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=${SUPABASE_PUBLISHABLE_KEY:-}"
