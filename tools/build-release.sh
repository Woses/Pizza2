#!/bin/bash
set -euo pipefail

version="${1:-0.1.0}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
  echo 'Expected a version such as 0.1.0 or 0.1.0-beta.1' >&2
  exit 2
fi
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_root="${PIZZA_BUILD_ROOT:-$repo_root/build/release}"
dist="$build_root/dist"
mkdir -p "$dist"
marketing_version="${version%%-*}"
build_number="${PIZZA_BUILD_NUMBER:-$marketing_version}"
common=(-project "$repo_root/Pizza2.xcodeproj" -configuration Release
  -derivedDataPath "$build_root/DerivedData" "MARKETING_VERSION=$marketing_version"
  "CURRENT_PROJECT_VERSION=$build_number" ONLY_ACTIVE_ARCH=NO)

echo 'Archiving universal macOS app (local ad-hoc signature, no notarization)'
xcodebuild "${common[@]}" -scheme Pizza2-Mac -destination 'generic/platform=macOS' \
  -archivePath "$build_root/Pizza2-macOS.xcarchive" 'ARCHS=arm64 x86_64' \
  CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= archive
mac_app="$build_root/Pizza2-macOS.xcarchive/Products/Applications/Pizza2-Mac.app"
mac_executable="$(/usr/libexec/PlistBuddy -c 'Print CFBundleExecutable' "$mac_app/Contents/Info.plist")"
lipo "$mac_app/Contents/MacOS/$mac_executable" -verify_arch arm64 x86_64
codesign --verify --deep --strict "$mac_app"
bash "$repo_root/tools/package-macos.sh" "$mac_app" "$dist" "$version"

echo 'Archiving unsigned iPhone app with embedded Watch app'
xcodebuild "${common[@]}" -scheme Pizza2-iOS -destination 'generic/platform=iOS' \
  -archivePath "$build_root/Pizza2-iOS-unsigned.xcarchive" CODE_SIGNING_ALLOWED=NO archive
ditto -c -k --sequesterRsrc --keepParent "$build_root/Pizza2-iOS-unsigned.xcarchive" \
  "$dist/Pizza2-iOS-unsigned-$version.xcarchive.zip"

echo 'Archiving unsigned standalone Watch app'
xcodebuild "${common[@]}" -scheme Pizza2-Watch -destination 'generic/platform=watchOS' \
  -archivePath "$build_root/Pizza2-watchOS-unsigned.xcarchive" CODE_SIGNING_ALLOWED=NO SKIP_INSTALL=NO archive
ditto -c -k --sequesterRsrc --keepParent "$build_root/Pizza2-watchOS-unsigned.xcarchive" \
  "$dist/Pizza2-watchOS-unsigned-$version.xcarchive.zip"

(cd "$dist" && shasum -a 256 ./*.zip ./*.dmg > SHA256SUMS.txt)
echo "Release artifacts ready: $dist"
