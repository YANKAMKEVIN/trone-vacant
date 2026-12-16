"""Compare le GLB livré à l'original : mêmes nœuds, même squelette, mêmes poses de repos,
mêmes nombres de primitives et sommets (pas leurs attributs) ; liste les animations (durée, pistes, aucune piste d'échelle, pas de racine).

python3 comparer_glb.py original.glb livre.glb  → code 1 en cas d'écart.
"""
import json
import struct
import sys


def lire(chemin):
    data = open(chemin, "rb").read()
    n = struct.unpack_from("<I", data, 12)[0]
    gltf = json.loads(data[20:20 + n])
    binaire = data[20 + n + 8:]
    return gltf, binaire


def accessoire(gltf, binaire, i):
    acc = gltf["accessors"][i]
    vue = gltf["bufferViews"][acc["bufferView"]]
    n = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[acc["type"]]
    debut = vue.get("byteOffset", 0) + acc.get("byteOffset", 0)
    return struct.unpack_from(f"<{acc['count'] * n}f", binaire, debut), n


def ecart(a, b, nom, tol=1e-4):
    va, vb = a.get(nom), b.get(nom)
    if va is None and vb is None:
        return 0.0
    defaut = {"translation": [0, 0, 0], "rotation": [0, 0, 0, 1], "scale": [1, 1, 1]}[nom]
    va, vb = va or defaut, vb or defaut
    if nom == "rotation" and sum(x * y for x, y in zip(va, vb)) < 0:
        vb = [-x for x in vb]
    return max(abs(x - y) for x, y in zip(va, vb))


def main(orig, livre):
    a, _ = lire(orig)
    b, bin_b = lire(livre)
    erreurs = []
    na = {n["name"]: n for n in a["nodes"]}
    nb = {n["name"]: n for n in b["nodes"]}
    if set(na) - set(nb):
        erreurs.append(f"nœuds absents : {sorted(set(na) - set(nb))}")
    for nom in set(na) & set(nb):
        for k in ("translation", "rotation", "scale"):
            e = ecart(na[nom], nb[nom], k)
            if e > 1e-4:
                erreurs.append(f"repos différent : {nom}.{k} ({e:.2e})")
        ea = sorted(a["nodes"][c]["name"] for c in na[nom].get("children", []))
        eb = sorted(b["nodes"][c]["name"] for c in nb[nom].get("children", []))
        if ea != eb:
            erreurs.append(f"enfants différents : {nom}")
    ja = [a["nodes"][j]["name"] for j in a["skins"][0]["joints"]]
    jb = [b["nodes"][j]["name"] for j in b["skins"][0]["joints"]]
    if sorted(ja) != sorted(jb):
        erreurs.append("articulations de la peau différentes")
    elif ja != jb:
        print("note : même squelette, articulations de la peau listées dans un autre ordre")
    ma = [(m["name"], len(m["primitives"])) for m in a["meshes"]]
    mb = [(m["name"], len(m["primitives"])) for m in b["meshes"]]
    if ma != mb:
        erreurs.append(f"maillages différents : {ma} / {mb}")
    for i, (pa, pb) in enumerate(zip(a["meshes"][0]["primitives"], b["meshes"][0]["primitives"])):
        ca = a["accessors"][pa["attributes"]["POSITION"]]["count"]
        cb = b["accessors"][pb["attributes"]["POSITION"]]["count"]
        if ca != cb:
            erreurs.append(f"sommets différents : {ca} / {cb}")
    print("animations livrées :")
    for anim in b.get("animations", []):
        chemins = {}
        duree = 0.0
        for c in anim["channels"]:
            cible = b["nodes"][c["target"]["node"]]["name"]
            chemins.setdefault(c["target"]["path"], set()).add(cible)
            temps, _ = accessoire(b, bin_b, anim["samplers"][c["sampler"]]["input"])
            duree = max(duree, temps[-1])
            pas = {round(t2 - t1, 5) for t1, t2 in zip(temps, temps[1:])}
            if pas != {round(1 / 60, 5)}:
                erreurs.append(f"{anim['name']} : échantillonnage irrégulier {pas}")
        if "scale" in chemins:
            erreurs.append(f"{anim['name']} : piste d'échelle animée")
        racines = {"RootNode", "kame"} & set().union(*chemins.values())
        if racines:
            erreurs.append(f"{anim['name']} : la racine est animée ({racines})")
        print(f"  {anim['name']} : {duree:.4f} s, "
              + ", ".join(f"{k}={len(v)}" for k, v in sorted(chemins.items())))
    for e in erreurs:
        print("ÉCART", e)
    print("structure compatible ; attributs du maillage et poids non comparés" if not erreurs
          else f"{len(erreurs)} écart(s)")
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2]))
