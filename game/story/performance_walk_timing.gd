extends RefCounted
## Approche seule : adapter la durée au vrai départ, sans décaler un contact ou un accessoire.
## Une seule marche et un seul plan ; les prises composées conservent leur rythme explicite.
static func prepare(spec: Dictionary, frames: Array) -> void:
	var pace: Dictionary = spec.get("rythme_marche", {})
	if pace.is_empty() or spec.get("plans", []).size() != 1: return
	if spec.has("contourne_heros") or spec.has("contourne_decor"): return
	if not spec.get("objets", {}).is_empty() or not spec.get("acteurs", {}).is_empty(): return
	var start := int(pace.get("depart", 1))
	var end := int(pace.get("arrivee", 2))
	if start < 0 or end != start + 1 or end >= frames.size(): return
	var a: Array = frames[start].position
	var b: Array = frames[end].position
	var distance := Vector2(a[0], a[1]).distance_to(Vector2(b[0], b[1]))
	# Le pic de vitesse de l’interpolation smoothstep vaut 1,5 fois la moyenne.
	var duration := clampf(1.5 * distance / maxf(.1, float(pace.get("vitesse", 1.2))), .45, 12.)
	var shift := duration - (float(frames[end].temps) - float(frames[start].temps))
	for i in range(end, frames.size()): frames[i].temps = float(frames[i].temps) + shift
	spec.duree = float(spec.duree) + shift
	spec.plans[0].duree = float(spec.plans[0].duree) + shift
