#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v flutter >/dev/null 2>&1; then
  SDK="$ROOT/.flutter-sdk"
  if [ ! -x "$SDK/bin/flutter" ]; then
    git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$SDK"
  fi
  export PATH="$SDK/bin:$PATH"
fi

flutter config --enable-web --no-analytics
bash "$ROOT/scripts/build_web_prod.sh"

if [ ! -f "$ROOT/build/web/index.html" ]; then
  echo "Flutter web build did not produce build/web/index.html"
  exit 1
fi
