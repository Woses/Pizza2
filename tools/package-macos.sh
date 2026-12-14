#!/bin/bash
set -euo pipefail

if [[ $# != 3 || ! -d "$1/Contents" ]]; then
  echo 'Usage: package-macos.sh /path/to/App.app /output/directory version' >&2
  exit 2
fi
app="$1"
dist="$2"
version="$3"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dmg_python="${PIZZA_DMG_PYTHON:-python3}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
  echo 'Invalid version' >&2
  exit 2
fi
if ! "$dmg_python" -c 'import sys, dmgbuild; assert sys.version_info >= (3, 11)' >/dev/null 2>&1; then
  echo 'DMG layout requires Python 3.11+ and tools/dmg-requirements.txt.' >&2
  echo 'Set PIZZA_DMG_PYTHON to the prepared virtual environment interpreter.' >&2
  exit 2
fi
mkdir -p "$dist"
dist="$(cd "$dist" && pwd)"
stage="$(mktemp -d "${TMPDIR:-/tmp}/pizza2-dmg.XXXXXX")"
trap 'rm -rf "$stage"' EXIT

ditto "$app" "$stage/Pizza².app"
codesign --verify --deep --strict "$stage/Pizza².app"
ln -s /Applications "$stage/Applications"
cat > "$stage/Installation.txt" <<'INFO'
Pizza² für Mac, Intel und Apple Silicon
Benötigt macOS 14 oder neuer.

Installation:
1. Pizza².app auf den Ordner Applications / Programme ziehen.
2. Dieses Disk-Image auswerfen.
3. Pizza² aus Programme starten.

Diese kostenlose Vorabversion ist lokal signiert, aber nicht mit einer
Apple Developer ID signiert oder von Apple notarisiert. macOS kann sie
deshalb beim ersten Start aus einem Download blockieren.

Wenn du diese Version aus dem offiziellen Pizza2-Repository geladen hast
und ihr vertraust, kannst du die App einmal starten und anschließend
in Systemeinstellungen > Datenschutz & Sicherheit die Freigabe
"Dennoch öffnen" für genau diese App bestätigen.

Apple erklärt den Vorgang hier:
https://support.apple.com/102445

Quellcode und Veröffentlichungen:
https://github.com/Woses/Pizza2

Für die Mac-Installation ist kein bezahltes Entwicklerkonto nötig.
Hinweise zu iPhone, Watch und kostenloser Xcode-Signierung stehen
in INSTALLATION.md im Repository.
INFO

ditto -c -k --sequesterRsrc --keepParent "$stage/Pizza².app" "$dist/Pizza2-macOS-universal-$version.zip"
swift "$script_dir/RenderInstallerBackground.swift" "$stage/background.tiff" "$version"
"$dmg_python" "$script_dir/build-dmg.py" "$stage" \
  "$dist/Pizza2-macOS-universal-$version.dmg" "$stage/background.tiff" "$version"
hdiutil verify "$dist/Pizza2-macOS-universal-$version.dmg"
echo "Mac installer ready: $dist/Pizza2-macOS-universal-$version.dmg"
