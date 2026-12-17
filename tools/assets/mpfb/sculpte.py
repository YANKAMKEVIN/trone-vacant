"""Tête sculptée d'après la DA plaquée sur le corps MPFB (étape « tête » de docs/tech/kame_enfant.md).

La sculpture vient de TRELLIS (tools/image3d/kaggle/, licence MIT) à partir des vues de DA_KAME : elle
a la forme du dessin animé (grands yeux, arcade, nez, lèvres) mais ni squelette, ni UV, ni paupières
utilisables. On garde donc le maillage MPFB (squelette, poids, UV, assistants des yeux) et on ne lui
prend que la grande forme du visage :

1. recalage de la sculpture sur la tête (orientation testée sur quatre quarts de tour, puis ICP avec
   échelle sur la zone du visage) ;
2. pour chaque sommet du visage (sous la ligne des cheveux, tourné vers l'avant, hors orbites), écart
   au point le plus proche de la sculpture, ignoré au-delà de `ecart_max` (cheveux, fond) ;
3. diffusion de ces écarts sur tout le maillage (lissage laplacien) : les détails fins de MPFB
   (paupières, narines, commissures) restent, la forme d'ensemble suit la DA ; crâne et cou suivent
   en douceur, les assistants des yeux suivent leur orbite.

Appelé par kame_enfant.py après la stylisation, avant la pose des yeux. Réglages « tete_sculptee » :
{"glb": chemin, "force": 0..1, "ecart_max": m, "lissage": passes}.
"""
import math
import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree


def _importer(chemin):
    avant = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=chemin)
    nouveaux = [o for o in bpy.data.objects if o not in avant]
    maillages = [o for o in nouveaux if o.type == 'MESH']
    pts, faces = [], []
    matrice = maillages[0].matrix_world.copy()
    for o in maillages:
        base = len(pts)
        pts += [o.matrix_world @ v.co for v in o.data.vertices]
        faces += [[base + i for i in p.vertices] for p in o.data.polygons]
    for o in nouveaux:
        bpy.data.objects.remove(o, do_unlink=True)
    return np.array([tuple(p) for p in pts]), faces, matrice


def _rbf(src, dst, points):
    """Déplacement lisse (spline r, partie affine) qui envoie src sur dst, évalué en points."""
    n = len(src)
    a = np.linalg.norm(src[:, None] - src[None], axis=2)
    p = np.hstack([np.ones((n, 1)), src])
    m = np.zeros((n + 4, n + 4)); m[:n, :n] = a; m[:n, n:] = p; m[n:, :n] = p.T
    b = np.zeros((n + 4, 3)); b[:n] = dst - src
    c = np.linalg.solve(m, b)
    r = np.linalg.norm(points[:, None] - src[None], axis=2)
    return r @ c[:n] + np.hstack([np.ones((len(points), 1)), points]) @ c[n:]


def _umeyama(src, dst):
    """Similitude (s, R, t) qui envoie src sur dst au sens des moindres carrés."""
    ms, md = src.mean(0), dst.mean(0)
    a, b = src - ms, dst - md
    u, d, vt = np.linalg.svd(b.T @ a / len(src))
    e = np.eye(3)
    if np.linalg.det(u) * np.linalg.det(vt) < 0:
        e[2, 2] = -1
    r = u @ e @ vt
    s = np.trace(np.diag(d) @ e) / (a ** 2).sum(1).mean()
    return s, r, md - s * r @ ms


def _recaler(cible, faces, visage, haut_crane, menton):
    """Transforme les points de la sculpture pour coller au visage MPFB ; rend (points, écart moyen)."""
    meilleur = None
    for quart in range(4):
        r0 = np.array(Matrix.Rotation(quart * math.pi / 2, 3, 'Z'))
        p = cible @ r0.T
        # tête + cheveux ≈ 77 % de la hauteur de la sculpture (recadrage des vues de la DA)
        h = p[:, 2].max() - p[:, 2].min()
        s = (haut_crane - menton) / (0.77 * h) * 1.04
        p = p * s
        p += np.array([visage[:, 0].mean() - p[:, 0].mean(),
                       visage[:, 1].min() - p[:, 1].min(),
                       haut_crane + 0.025 - p[:, 2].max()])
        for _ in range(30):
            arbre = BVHTree.FromPolygons([Vector(q) for q in p], faces)
            proches = np.array([tuple(arbre.find_nearest(Vector(v))[0]) for v in visage])
            s2, r2, t2 = _umeyama(proches, visage)
            p = (s2 * (r2 @ p.T)).T + t2
        arbre = BVHTree.FromPolygons([Vector(q) for q in p], faces)
        ecart = np.mean([arbre.find_nearest(Vector(v))[3] for v in visage])
        if meilleur is None or ecart < meilleur[1]:
            meilleur = (p, ecart, quart)
    return meilleur


def appliquer(corps, rig, cfg, poids_tete, yeux_centres):
    """poids_tete : part de l'os de la tête par sommet ; yeux_centres : [(centre, rayon)]."""
    if not cfg:
        return {}
    me = corps.data
    n = len(me.vertices)
    co = np.array([tuple(corps.matrix_world @ v.co) for v in me.vertices])
    nor = np.array([tuple((corps.matrix_world.to_3x3() @ v.normal).normalized()) for v in me.vertices])
    corps_g = corps.vertex_groups.get("body")
    dans_corps = np.zeros(n, bool)
    if corps_g:
        gi = corps_g.index
        for v in me.vertices:
            dans_corps[v.index] = any(e.group == gi and e.weight > 0.5 for e in v.groups)
    else:
        dans_corps[:] = True
    k = np.array(poids_tete)
    oeil_z = np.mean([c.z for c, _ in yeux_centres])
    tete = dans_corps & (k > 0.9)
    haut_crane = co[tete, 2].max()
    devant = -nor[:, 1]
    loin_yeux = np.ones(n, bool)
    for c, r in yeux_centres:
        loin_yeux &= np.linalg.norm(co - np.array(tuple(c)), axis=1) > r * 1.6
    zone = tete & (devant > 0.25) & (co[:, 2] < oeil_z + 0.045) & loin_yeux
    menton = co[zone, 2].min()
    cible, faces, m_import = _importer(__import__("os").path.abspath(cfg["glb"]))  # relatif au dépôt
    reperes = cfg.get("reperes")
    infos = {}
    if reperes:
        # 1. repères pointés (reperes_points.py) : la sculpture est posée sur la tête par similitude,
        # puis la tête MPFB est déformée pour que ses repères tombent sur ceux de la sculpture
        noms = [r for r in reperes["source"] if r in reperes["cible"]]
        src = co[[reperes["source"][r] for r in noms]]
        dst = np.array([tuple(m_import @ Vector(reperes["cible"][r])) for r in noms])
        s_, r_, t_ = _umeyama(dst, src)
        p = (s_ * (r_ @ cible.T)).T + t_
        dst = (s_ * (r_ @ dst.T)).T + t_
        dep = _rbf(src, dst, co) * np.clip(k, 0, 1)[:, None] * cfg.get("force", 1.0)
        co = co + dep
        infos["reperes_cm"] = round(float(np.linalg.norm(dst - src, axis=1).mean()) * 100, 2)
        ecart, quart = 0.0, -1
    else:
        p, ecart, quart = _recaler(cible, faces, co[zone], haut_crane, menton)
        dep = np.zeros_like(co)
    arbre = BVHTree.FromPolygons([Vector(q) for q in p], faces)
    d = np.zeros((n, 3))
    w = np.zeros(n)
    for i in np.nonzero(zone)[0]:
        q, _, _, dist = arbre.find_nearest(Vector(co[i]))
        if q is not None and dist < cfg.get("ecart_max", 0.02):
            d[i] = np.array(tuple(q)) - co[i]
            w[i] = min(1.0, (devant[i] - 0.25) / 0.35)
    # diffusion : les sommets de données tirent vers leur écart, les autres prennent la moyenne
    ar = np.array([tuple(e.vertices) for e in me.edges])
    deg = np.bincount(ar.ravel(), minlength=n).astype(float)
    donnee = d.copy()
    for _ in range(cfg.get("lissage", 60)):
        somme = np.zeros((n, 3))
        np.add.at(somme, ar[:, 0], d[ar[:, 1]]); np.add.at(somme, ar[:, 1], d[ar[:, 0]])
        moy = np.where(deg[:, None] > 0, somme / np.maximum(deg, 1)[:, None], d)
        d = moy * (1 - w[:, None]) + (0.5 * moy + 0.5 * donnee) * w[:, None]
    # assistants (yeux…) hors du corps : écart du sommet du corps le plus proche
    from mathutils.kdtree import KDTree
    kd = KDTree(int(dans_corps.sum()))
    for i in np.nonzero(dans_corps)[0]:
        kd.insert(Vector(co[i]), int(i))
    kd.balance()
    for i in np.nonzero(~dans_corps)[0]:
        d[i] = d[kd.find(Vector(co[i]))[1]]
    d *= cfg.get("force", 1.0) * np.clip(k, 0, 1)[:, None]          # rien sous le cou
    d += dep
    inv = corps.matrix_world.inverted().to_3x3()
    for i, v in enumerate(me.vertices):
        v.co += inv @ Vector(tuple(d[i]))
    return {"ecart_moyen_cm": round(float(ecart) * 100, 2), "quart": quart,
            "sommets_donnees": int((w > 0).sum()), **infos}
