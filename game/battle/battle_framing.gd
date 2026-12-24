class_name BattleFraming
extends RefCounted
## Cadrage du combat vu de près (voie A, lot A1, d'après Expedition 33) : la caméra est basse,
## derrière le héros, qui tient le tiers gauche de l'écran ; les ennemis remplissent le centre,
## à gauche de la colonne d'actions. Au tour d'un allié, elle se rapproche de lui (plan « tour »).
##
## Logique seule, testée sans écran : on part d'un recul court et on recule pas à pas jusqu'à
## ce que tout ce qui doit être vu tienne dans le cadre (`presentation.json` → `camera`).
## Repère du terrain : alliés vers −x, ennemis vers +x ; la caméra penche vers +z (le côté
## dégagé, celui de l'ancien plan large), de `biais_deg`.

## Un combattant à cadrer : ses pieds et sa taille (m).
static func body(feet: Vector3, height: float) -> Dictionary:
	return {"pieds": feet, "taille": height}


## Plan de base : derrière [param lead] (le héros), avec [param others] (alliés à garder) et
## [param enemies] dans le cadre ; [param aspect] = largeur / hauteur de l'écran.
static func base(lead: Dictionary, others: Array, enemies: Array, spec: Dictionary,
		aspect: float) -> Transform3D:
	return fit(lead, others, enemies, spec, aspect)


## Plan du tour d'un allié : plus près, derrière l'épaule de [param actor], les ennemis devant.
static func turn(actor: Dictionary, enemies: Array, spec: Dictionary, aspect: float) -> Transform3D:
	var s := spec.duplicate()
	s.merge(spec.get("tour", {}) as Dictionary, true)
	return fit(actor, [], enemies, s, aspect)


## Le contact ennemi reste lisible depuis le défenseur, y compris au terme de l’approche.
static func contact(defender: Dictionary, attacker: Dictionary, spec: Dictionary,
		aspect: float) -> Transform3D:
	var s := spec.duplicate(true)
	s.merge(spec.get("tour", {}) as Dictionary, true)
	s.merge(spec.get("contact", {}) as Dictionary, true)
	s["pieds_dans_cadre"] = true
	var bounds: Dictionary = s.get("cadre", {}).duplicate()
	bounds["bas"] = minf(float(bounds.get("bas", 0.84)), 0.84)
	s["cadre"] = bounds
	return fit(defender, [], [attacker], s, aspect)


## Recule depuis `recul` par pas de `pas` jusqu'à `recul_max` : le premier plan où tout tient.
static func fit(lead: Dictionary, others: Array, enemies: Array, spec: Dictionary,
		aspect: float) -> Transform3D:
	var feet: Vector3 = lead["pieds"]
	var centre := _centre(enemies, feet + Vector3.RIGHT * 4.0)
	var back := _behind(feet, centre, deg_to_rad(float(spec.get("biais_deg", 35.0))))
	var look := feet.lerp(centre, float(spec.get("regard", 0.55)))
	look.y = feet.y + float(spec.get("regard_hauteur", 1.0))
	var fov := float(spec.get("champ", 50.0))
	var step := maxf(0.05, float(spec.get("pas", 0.2)))
	var reach := float(spec.get("recul", 2.6))
	var limit := maxf(reach, float(spec.get("recul_max", 8.0)))
	var xf := Transform3D()
	while true:
		var pos := feet + back * reach \
			+ Vector3.UP * (float(spec.get("hauteur", 1.45)) + reach * float(spec.get("monte", 0.08)))
		xf = Transform3D(Basis(), pos).looking_at(look, Vector3.UP)
		if reach >= limit or fits(xf, fov, aspect, lead, others, enemies, spec):
			break
		reach = minf(limit, reach + step)
	return xf


## Tout tient-il dans le cadre ? Hanches et têtes ; les ennemis restent à gauche de la colonne
## d'actions (`cadre.droite_ennemis`), sous la file des tours (`cadre.haut`).
static func fits(xf: Transform3D, fov: float, aspect: float, lead: Dictionary, others: Array,
		enemies: Array, spec: Dictionary) -> bool:
	var frame: Dictionary = spec.get("cadre", {})
	var left := float(frame.get("gauche", 0.03))
	var top := float(frame.get("haut", 0.1))
	var bottom := float(frame.get("bas", 0.98))
	for i in 1 + others.size() + enemies.size():
		var b: Dictionary = lead if i == 0 else (others[i - 1] if i <= others.size()
			else enemies[i - 1 - others.size()])
		var right := float(frame.get("droite_ennemis", 0.76)) if i > others.size() \
			else float(frame.get("droite", 0.97))
		for k: float in ([0.0, 0.55, 1.0] if spec.get("pieds_dans_cadre", false) else [0.55, 1.0]):
			var p := on_screen(xf, fov, aspect, (b["pieds"] as Vector3) + Vector3.UP * float(b["taille"]) * k)
			if p.x < left or p.x > right or p.y < top or p.y > bottom:
				return false
	return true


## Point [param world] à l'écran, de 0 à 1 (champ vertical, comme Camera3D « keep height ») ;
## derrière la caméra : très loin hors du cadre.
static func on_screen(xf: Transform3D, fov: float, aspect: float, world: Vector3) -> Vector2:
	var local := xf.affine_inverse() * world
	if local.z > -0.05:
		return Vector2(-10, -10)
	var t := tan(deg_to_rad(fov) / 2.0)
	var depth := -local.z
	return Vector2(0.5 + local.x / depth / t / aspect / 2.0, 0.5 - local.y / depth / t / 2.0)


## Part de la hauteur de l'écran occupée par [param b] (critère du lot A1 : au moins un tiers).
static func screen_height(xf: Transform3D, fov: float, aspect: float, b: Dictionary) -> float:
	var feet: Vector3 = b["pieds"]
	return on_screen(xf, fov, aspect, feet).y \
		- on_screen(xf, fov, aspect, feet + Vector3.UP * float(b["taille"])).y


## Direction (à plat) du héros vers la caméra : à l'opposé des ennemis, penchée vers +z.
static func _behind(feet: Vector3, centre: Vector3, tilt: float) -> Vector3:
	var away := Vector3(feet.x - centre.x, 0, feet.z - centre.z)
	if away.length() < 0.01:
		away = Vector3.LEFT
	away = away.normalized()
	var a := away.rotated(Vector3.UP, tilt)
	var b := away.rotated(Vector3.UP, -tilt)
	return a if a.z >= b.z else b


static func _centre(bodies: Array, fallback: Vector3) -> Vector3:
	if bodies.is_empty():
		return fallback
	var sum := Vector3.ZERO
	for b: Dictionary in bodies:
		sum += b["pieds"] as Vector3
	return sum / bodies.size()
