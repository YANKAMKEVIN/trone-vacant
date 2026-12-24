#!/usr/bin/env python3
"""Passe en JPEG (qualité 93, couleurs pleines) les images PNG opaques rangées dans les .glb : même forme, même taille d'image, quatre à
dix fois moins lourd. Les images extraites par Godot sont effacées ; il les refait à l'import.

    python3 tools/assets/png_vers_jpeg.py [--ecrire] fichier.glb…"""
import glob
import io
import json
import os
import struct
import sys

import numpy as np
from PIL import Image


def convert(path: str, write: bool) -> int:
    raw = open(path, "rb").read()
    size = struct.unpack("<I", raw[12:16])[0]
    doc, body = json.loads(raw[20:20 + size]), raw[28 + size:]
    fresh, worst = {}, 0.0
    for image in doc.get("images", []):
        if image.get("mimeType") != "image/png" or "bufferView" not in image:
            continue
        view = doc["bufferViews"][image["bufferView"]]
        start = view.get("byteOffset", 0)
        old = Image.open(io.BytesIO(body[start:start + view["byteLength"]]))
        if old.mode in ("RGBA", "LA", "P") and old.convert("RGBA").getextrema()[3][0] < 255:
            continue  # la transparence sert : on garde
        out = io.BytesIO()
        old.convert("RGB").save(out, "JPEG", quality=93, subsampling=0)
        if len(out.getvalue()) > .8 * view["byteLength"]:
            continue
        gap = np.abs(np.asarray(old.convert("RGB"), float) - np.asarray(Image.open(io.BytesIO(out.getvalue())), float)).mean()
        worst = max(worst, gap)
        fresh[image["bufferView"]], image["mimeType"] = out.getvalue(), "image/jpeg"
    if not fresh:
        return 0
    data = b""
    for i, view in enumerate(doc["bufferViews"]):
        start = view.get("byteOffset", 0)
        block = fresh.get(i, body[start:start + view["byteLength"]])
        view["byteOffset"], view["byteLength"] = len(data), len(block)
        data += block + b"\0" * (-len(block) % 4)
    doc["buffers"] = [{"byteLength": len(data)}]
    head = json.dumps(doc, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    new = struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(data)) + struct.pack("<I4s", len(head), b"JSON") + head + struct.pack("<I4s", len(data), b"BIN\0") + data
    beside = [p for p in glob.glob(os.path.splitext(path)[0] + "_*.png")]
    gain = len(raw) - len(new) + sum(map(os.path.getsize, beside))
    print(f"{path} : {len(fresh)} image(s), écart moyen {worst:.2f}/255, gain {gain // 1024} Ko, à côté : {len(beside)}")
    if write:
        open(path, "wb").write(new)
        for p in beside:
            os.remove(p)
            if os.path.exists(p + ".import"):
                os.remove(p + ".import")
    return gain


if __name__ == "__main__":
    print("total Mo", sum(convert(p, "--ecrire" in sys.argv) for p in sys.argv[1:] if p.endswith(".glb")) / 1048576)
