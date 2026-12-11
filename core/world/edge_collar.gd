class_name EdgeCollar
extends RefCounted
## Le bord naturel d'un lieu en plein air (voie C, lot C2) : au lieu d'un rectangle posé dans le
## vide, le sol déborde en une lèvre irrégulière puis plonge en falaise jusqu'à la mer de nuages.
## Logique pure : anneaux de points autour du rectangle du lieu ; [FarEdge] en fait le maillage.
##
## Le tour du rectangle est échantillonné (côtés puis arcs aux coins) ; chaque échantillon a un
## point du rectangle et une normale sortante. L'anneau k est ce point poussé de `ecart` mètres
## (plus un bruit) le long de la normale, à la hauteur voulue : sol du lieu au bord, lèvre un peu
## plus bas, haut de falaise, pied dans la mer.

## Pas le long du bord, en mètres [D].
const STEP: float = 1.6
## Échantillons de chaque arc de coin.
const CORNER_SAMPLES: int = 6


## Tour du rectangle de demi-côtés [param half] : liste de [point (Vector2), normale (Vector2)].
static func outline(half: Vector2) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var corners := [Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y),
		Vector2(-half.x, -half.y)]
	# Normale de chaque côté, qui finit au coin du même rang : nord (z < 0), est, sud, ouest.
	var normals := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
	for side in 4:
		var a: Vector2 = corners[(side + 3) % 4]
		var b: Vector2 = corners[side]
		var n: Vector2 = normals[side]
		var count := maxi(1, ceili(a.distance_to(b) / STEP))
		for i in count:
			result.append({"point": a.lerp(b, float(i) / float(count)), "normale": n})
		var next: Vector2 = normals[(side + 1) % 4]
		for k in CORNER_SAMPLES:
			var t := float(k) / float(CORNER_SAMPLES)
			result.append({"point": b, "normale": n.slerp(next, t)})
	return result


## Anneaux du bord : pour chaque anneau de [param spec] (`anneaux` : `ecart`, `bruit`, `hauteur`
## relative au sol du bord ou `mer` pour descendre dans la mer de nuages), les points 3D dans
## l'ordre du tour. [param ground] : hauteur du sol au bord pour chaque échantillon ;
## [param sea_y] : altitude de la mer, relative au lieu.
static func rings(half: Vector2, spec: Dictionary, ground: PackedFloat32Array, sea_y: float,
		seed: int = 0) -> Array[PackedVector3Array]:
	var around := outline(half)
	var result: Array[PackedVector3Array] = []
	var offset := 0.0
	var index := 0
	for ring: Dictionary in spec.get("anneaux", []):
		offset += float(ring.get("ecart", 0.0))
		var wobble := float(ring.get("bruit", 0.0))
		var points := PackedVector3Array()
		for i in around.size():
			var p: Vector2 = around[i].point
			var n: Vector2 = around[i].normale
			var push := offset + wobble * _smooth(i, around.size(), seed + index * 31)
			var at := p + n * maxf(push, 0.0)
			var y: float
			if ring.has("mer"):
				y = sea_y + float(ring.mer)
			else:
				y = ground[i] + float(ring.get("hauteur", 0.0)) \
					+ float(ring.get("bruit_hauteur", 0.0)) * _smooth(i, around.size(), seed + index * 31 + 7)
			points.append(Vector3(at.x, y, at.y))
		result.append(points)
		index += 1
	return result


## Bruit doux le long du tour, entre -1 et 1, refermé sur lui-même (sinusoïdes de phases tirées).
static func _smooth(i: int, count: int, seed: int) -> float:
	var t := TAU * float(i) / float(maxi(count, 1))
	var a := FarLayout._hash(seed, 3) * TAU
	var b := FarLayout._hash(seed, 5) * TAU
	var c := FarLayout._hash(seed, 9) * TAU
	return (sin(t * 3.0 + a) * 0.4 + sin(t * 7.0 + b) * 0.3 + sin(t * 17.0 + c) * 0.2 + sin(t * 41.0 + a + b) * 0.1)
