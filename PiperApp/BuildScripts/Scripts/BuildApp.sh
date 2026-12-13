#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Ihor Shevchuk

set -euo pipefail

BUILD_NUMBER="${1:-}"
PLATFORM="${2:-}"

if [ -z "$BUILD_NUMBER" ] || [ -z "$PLATFORM" ]; then
  echo "Usage: $0 <build_number> <iOS|macOS>" >&2
  exit 2
fi

rm -fr BuildOutput

echo "BUILD_NUMBER=${BUILD_NUMBER}"
echo "PLATFORM=${PLATFORM}"

export BUILD_NUMBER

xcodebuild clean archive \
  -workspace "Piper.xcworkspace" \
  -configuration "Release" \
  -scheme Piper \
  -allowProvisioningUpdates \
  -archivePath "BuildOutput/Piper${PLATFORM}.xcarchive" \
  -destination "generic/platform=${PLATFORM}"

xcodebuild -exportArchive \
  -allowProvisioningUpdates \
  -archivePath "BuildOutput/Piper${PLATFORM}.xcarchive" \
  -exportPath "BuildOutput/binary/${PLATFORM}" \
  -exportOptionsPlist "PiperApp/BuildScripts/Configs/${PLATFORM}ExportOptions.plist"
