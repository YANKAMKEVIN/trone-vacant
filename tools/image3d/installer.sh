#!/usr/bin/env bash
# Installe l'outil image → 3D local (Hunyuan3D-2mini, forme seule) hors du dépôt.
# Dossier : $IMAGE3D_DIR (par défaut ~/dev/outils-3d). Python 3.11 requis.
# Les poids (environ 5 Go : Hunyuan3D-2mini, BiRefNet) se téléchargent au premier lancement.
set -euo pipefail
DIR="${IMAGE3D_DIR:-$HOME/dev/outils-3d}"
PY="${PYTHON311:-$(command -v python3.11 || echo "$HOME/.local/bin/python3.11")}"
HUNYUAN_COMMIT=f8db63096c8282cb27354314d896feba5ba6ff8a
ICI="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$DIR"
if [ ! -d "$DIR/Hunyuan3D-2" ]; then
	git clone -q https://github.com/Tencent-Hunyuan/Hunyuan3D-2.git "$DIR/Hunyuan3D-2"
fi
git -C "$DIR/Hunyuan3D-2" fetch -q --depth 1 origin "$HUNYUAN_COMMIT" 2>/dev/null || true
git -C "$DIR/Hunyuan3D-2" checkout -q "$HUNYUAN_COMMIT"
[ -x "$DIR/venv/bin/python" ] || "$PY" -m venv "$DIR/venv"
"$DIR/venv/bin/pip" install -q --upgrade pip
"$DIR/venv/bin/pip" install -q -r "$ICI/requirements.txt"
"$DIR/venv/bin/pip" install -q --no-deps -e "$DIR/Hunyuan3D-2"
"$DIR/venv/bin/python" -c "import torch, hy3dgen.shapegen; print('prêt, MPS :', torch.backends.mps.is_available())"
