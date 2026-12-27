#!/bin/bash
# Builds Kudzu.app next to this script.
set -euo pipefail
cd "$(dirname "$0")"
xcodebuild -project Kudzu.xcodeproj -scheme Kudzu -configuration Release \
    -derivedDataPath .build-xcode -quiet build
ditto .build-xcode/Build/Products/Release/Kudzu.app Kudzu.app
echo "Done: $PWD/Kudzu.app"
