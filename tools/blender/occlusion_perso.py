"""Essai : cuit l'occlusion ambiante d'un personnage (pose de repos) et la multiplie dans son albédo.

Usage : python3 tools/blender/occlusion_perso.py <id> [--force 0.5]
Lit assets/personnages/<id>/<id>.glb, écrit le GLB retouché en place (texture JPEG remplacée dans
le conteneur). Prérequis : `pip install bpy numpy pillow`. Calcul local, 0 crédit.
"""
import io, json, struct, subprocess, sys, os, tempfile
import numpy as np
from PIL import Image

BAKE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "_cuire_occlusion.py")


def lire_glb(chemin):
    d = open(chemin, "rb").read()
    jl, _ = struct.unpack_from("<II", d, 12)
    js = json.loads(d[20:20 + jl])
    bl = struct.unpack_from("<I", d, 20 + jl)[0]
    return js, d[28 + jl:28 + jl + bl]


def ecrire_glb(chemin, js, binaire):
    j = json.dumps(js, separators=(",", ":")).encode()
    j += b" " * (-len(j) % 4)
    binaire += b"\0" * (-len(binaire) % 4)
    total = 12 + 8 + len(j) + 8 + len(binaire)
    with open(chemin, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(j), 0x4E4F534A) + j)
        f.write(struct.pack("<II", len(binaire), 0x004E4942) + binaire)


def main():
    pid = sys.argv[1]
    force = float(sys.argv[sys.argv.index("--force") + 1]) if "--force" in sys.argv else 0.5
    glb = f"assets/personnages/{pid}/{pid}.glb"
    tmp = tempfile.mkdtemp()
    ao_png = os.path.join(tmp, "ao.png")
    subprocess.run([sys.executable, BAKE, "--", glb, ao_png], check=True)
    ao_f = [f for f in os.listdir(tmp) if f.startswith("ao_") and f.endswith(".png")][0]
    ao = np.asarray(Image.open(os.path.join(tmp, ao_f)).convert("L"), dtype=np.float32) / 255.0
    ao = np.where(ao < 0.02, 1.0, ao)  # hors îlots UV : neutre
    js, binaire = lire_glb(glb)
    vue = js["bufferViews"][js["images"][0]["bufferView"]]
    ancien = binaire[vue["byteOffset"]:vue["byteOffset"] + vue["byteLength"]]
    alb = Image.open(io.BytesIO(ancien)).convert("RGB")
    a = np.asarray(alb, dtype=np.float32)
    if ao.shape[:2] != a.shape[:2]:
        ao = np.asarray(Image.fromarray((ao * 255).astype(np.uint8)).resize(alb.size, Image.BILINEAR), dtype=np.float32) / 255.0
    masque = Image.open(f"assets/personnages/{pid}/{pid}_peau.png").convert("RGB").resize(alb.size)
    peau = np.asarray(masque, dtype=np.float32)[..., 0:1] / 255.0
    f = force * (1.0 - 0.6 * peau)  # la peau garde 40 % de la force : charte des peaux
    voile = 1.0 - f * (1.0 - ao[..., None])
    sortie = Image.fromarray(np.clip(a * voile, 0, 255).astype(np.uint8))
    tampon = io.BytesIO()
    sortie.save(tampon, "JPEG", quality=92)
    nouveau = tampon.getvalue()
    # Remplace l'image en fin de conteneur (les autres vues gardent leurs décalages).
    fin = vue["byteOffset"] + vue["byteLength"]
    corps = binaire[:vue["byteOffset"]] + nouveau + binaire[fin:]
    delta = len(nouveau) - vue["byteLength"]
    for v in js["bufferViews"]:
        if v["byteOffset"] >= fin:
            v["byteOffset"] += delta
    vue["byteLength"] = len(nouveau)
    js["buffers"][0]["byteLength"] = len(corps) + (-len(corps) % 4)
    ecrire_glb(glb, js, corps)
    print(f"{pid} : occlusion cuite (force {force}), image {len(ancien)} -> {len(nouveau)} octets")


if __name__ == "__main__":
    main()
