#!/usr/bin/env bash
# Installe Godot dans une session Claude Code cloud, pour que l'import, tools/test.sh et
# tools/bot.sh marchent. Lancé par le hook SessionStart de .claude/settings.json ; ne fait rien
# en local (CLAUDE_CODE_REMOTE != true). Le téléphone reste sur le Mac (adb).
set -euo pipefail
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/..}"
tools/ci/install_godot.sh "$HOME/godot" >/dev/null
ln -sf "$HOME/godot/godot" /usr/local/bin/godot 2>/dev/null || true
godot --headless --path . --import >/dev/null 2>&1 || true
echo "Godot $(godot --version) prêt. Tests : tools/test.sh ; bot : tools/bot.sh"
