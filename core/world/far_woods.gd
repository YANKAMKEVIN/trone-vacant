class_name FarWoods
extends RefCounted
## Versants boisés du lointain ([FarScenery]) : rangs de pins en silhouette, de la crête d'un anneau
## vers sa brume, au lieu d'un aplat. Activé anneau par anneau (`boise`), par la région ou par un seul
## lieu (`lointain.reglages.anneaux.<id>` du lieu) : sans ce champ, l'anneau ne change pas.
##
## `boise` : {rangs, pas (m entre deux pins), hauteur [min, max], descente (part du versant boisée)}.

## Part de brume au bas du versant, sur les pins comme sur le terrain [D].
const HAZE_SHARE: float = 0.6


## Pins d'un anneau : pied (x, y, z) et hauteur (w), du haut vers le bas du versant ; `rang` de 0 (crête)
## à 1 (dans la brume) dans [param ranks]. Les mêmes à chaque visite.
static func trees(points: PackedVector3Array, band_y: float, spec: Dictionary, seed_value: int,
		ranks: PackedFloat32Array) -> PackedVector4Array:
	var out := PackedVector4Array()
	var rows := int(spec.get("rangs", 3))
	var step := maxf(float(spec.get("pas", 6.0)), 1.0)
	var tall: Array = spec.get("hauteur", [6.0, 11.0])
	var down := float(spec.get("descente", 0.8))
	for row in rows:
		for i in points.size():
			var p := points[i]
			var q := points[(i + 1) % points.size()]
			var count := maxi(1, roundi(p.distance_to(q) / step))
			for k in count:
				var key := (row * 7919 + i) * 31 + k
				var t := (k + FarLayout._hash(key, seed_value)) / count
				var top := p.lerp(q, t)
				var rank := clampf((row + (FarLayout._hash(key, seed_value + 1) - 0.5) * 0.9) / rows, 0.0, 1.0)
				# Les rangs du bas sont un peu plus près : ils passent devant ceux du haut.
				var near := 1.0 - 0.012 * row
				var y := lerpf(top.y - 1.0, minf(band_y, top.y - 1.0), rank * down)
				out.append(Vector4(top.x * near, y, top.z * near,
					lerpf(tall[0], tall[1], FarLayout._hash(key, seed_value + 2))))
				ranks.append(rank * down)
	return out
