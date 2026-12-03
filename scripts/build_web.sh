#!/usr/bin/env bash
# Build web para GitHub Pages en docs/ :  bash scripts/build_web.sh yape-tracker
set -e
cd "$(dirname "$0")/.."
REPO="${1:-yape-tracker}"
flutter build web --release --base-href "/$REPO/"
rm -rf docs && cp -r build/web docs && touch docs/.nojekyll
echo "Build lista en docs/ (Settings > Pages > Deploy from branch > /docs)"
