#!/bin/bash
# Builds "docs", the version that phones install, from game.html and the parts in "phone". Run build.sh first (it makes the icon).
set -euo pipefail
cd "$(dirname "$0")"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mkdir -p docs; cp phone/sw.js phone/manifest.webmanifest docs/
ROUNDS.app/Contents/MacOS/ROUNDS --icon "$TMP/icon.png" >/dev/null
swift phone/icons.swift "$TMP/icon.png" docs
python3 - <<'PY'
s = open('game.html').read()
head = '''<link rel="manifest" href="manifest.webmanifest">
<link rel="apple-touch-icon" href="apple-touch-icon.png"><link rel="icon" href="icon-192.png">
<meta name="apple-mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-title" content="ROUNDS">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent"><meta name="theme-color" content="#0d0f16">
<meta property="og:title" content="ROUNDS"><meta property="og:description" content="Put it on your home screen and play.">
<style>'''
for a, b in [('<style>', head), ('user-scalable=no"', 'user-scalable=no, viewport-fit=cover"'), ('</body>', open('phone/install.html').read() + '</body>')]:
    assert s.count(a) == 1, a
    s = s.replace(a, b)
open('docs/index.html', 'w').write(s)
PY
echo "Built docs"
