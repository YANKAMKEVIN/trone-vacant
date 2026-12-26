class_name CrestTufts
extends RefCounted
## Touffes plantées sur les crêtes d'un lieu tracé (`dehors.touffes`, champ `crete`) : sans elles, le
## haut d'un talus se découpe en ligne lisse sur le ciel.
##
## `crete` : {ecart [min, max] (m au-delà du praticable), pas (m entre deux touffes), hauteur [min, max],
## graine, bombe (m : de combien le sol dépasse la moyenne de ses voisins, 0,12 par défaut)}. Jamais sur
## une voie ni une clairière ([method TrailField.scatter]).

## Distance (m) des quatre voisins comparés [D].
const REACH: float = 1.4


## Emplacements (x, z, tour, taille), sans le moteur : les mêmes à chaque visite.
static func spots(spec: Dictionary, layout: RoomLayout) -> Array[Vector4]:
	var out: Array[Vector4] = []
	if layout == null or layout.trail == null:
		return out
	var field := layout.field()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.graine)
	for spot in field.scatter(Vector2(spec.ecart[0], spec.ecart[1]), float(spec.pas), int(spec.graine)):
		var at := Vector2(spot.x, spot.z)
		var turn := rng.randf() * TAU
		var tall := rng.randf_range(spec.hauteur[0], spec.hauteur[1])
		if bulge(field, at) >= float(spec.get("bombe", 0.12)):
			out.append(Vector4(at.x, at.y, turn, tall))
	return out


## De combien le sol dépasse la ligne qui joint ses voisins, dans la direction où il est le plus bombé.
static func bulge(field: TrailField, at: Vector2) -> float:
	var here := field.sample(field.ground, at)
	var most := -INF
	for k in 4:
		var side := Vector2.from_angle(PI * k / 4.0) * REACH
		most = maxf(most, here - (field.sample(field.ground, at + side) + field.sample(field.ground, at - side)) / 2.0)
	return most
