#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if ! xcrun --sdk iphoneos --show-sdk-path >/dev/null 2>&1; then
  echo 'iOS SDKがありません。GitHub Actions / CodemagicのmacOS環境、またはXcodeが入ったMacで実行してください。' >&2
  exit 1
fi
mkdir -p ios/Kotsukotsu/web build
cp -R dist/. ios/Kotsukotsu/web/
xcodebuild -project ios/Kotsukotsu.xcodeproj -scheme Kotsukotsu -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
stage=$(mktemp -d "${TMPDIR:-/tmp}/kotsukotsu-ipa.XXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/Payload"
cp -R build/DerivedData/Build/Products/Release-iphoneos/Kotsukotsu.app "$stage/Payload/"
output="$PWD/build/Kotsukotsu-unsigned.ipa"
(cd "$stage" && /usr/bin/zip -qry "$output" Payload)
echo "AltStoreで署名してインストールするiPA: $output"
