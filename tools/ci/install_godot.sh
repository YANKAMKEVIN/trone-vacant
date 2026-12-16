#!/usr/bin/env bash
# Installe Godot (éditeur headless) et, avec --android, les modèles d'export Android.
# Les archives sont vérifiées par leur somme SHA-512 publiée par Godot.
# Usage : tools/ci/install_godot.sh <dossier> [--android]
set -euo pipefail
VERSION="${GODOT_VERSION:-4.7.2}"
DEST="${1:?Usage : install_godot.sh <dossier> [--android]}"
BASE="https://github.com/godotengine/godot/releases/download/${VERSION}-stable"
EDITOR_SHA="9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65"
TEMPLATES_SHA="ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079"
mkdir -p "$DEST"
if [ ! -x "$DEST/godot" ]; then
	curl --fail --location --retry 3 --silent --show-error \
		"$BASE/Godot_v${VERSION}-stable_linux.x86_64.zip" --output "$DEST/godot.zip"
	echo "$EDITOR_SHA  $DEST/godot.zip" | sha512sum --check --quiet
	unzip -q -o "$DEST/godot.zip" -d "$DEST"
	mv "$DEST/Godot_v${VERSION}-stable_linux.x86_64" "$DEST/godot"
	rm "$DEST/godot.zip"
fi
chmod +x "$DEST/godot"
if [ "${2:-}" = "--android" ]; then
	TEMPLATES="$HOME/.local/share/godot/export_templates/${VERSION}.stable"
	if [ ! -f "$TEMPLATES/android_debug.apk" ]; then
		mkdir -p "$TEMPLATES"
		TPZ="$DEST/templates.tpz"
		[ -f "$TPZ" ] || curl --fail --location --retry 3 --silent --show-error \
			"$BASE/Godot_v${VERSION}-stable_export_templates.tpz" --output "$TPZ"
		echo "$TEMPLATES_SHA  $TPZ" | sha512sum --check --quiet
		unzip -q -o -j "$TPZ" "templates/android_debug.apk" "templates/android_release.apk" \
			"templates/android_source.zip" "templates/version.txt" -d "$TEMPLATES"
	fi
	ls "$TEMPLATES"
fi
"$DEST/godot" --version
# Cache d'import restauré : retire les sources à réimporter à neuf (tools/ci/reimport.txt).
python3 "$(dirname "$0")/purger_import.py"
