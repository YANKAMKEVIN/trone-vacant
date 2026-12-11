class_name WarCouncil
extends RefCounted
## Le conseil de guerre (dossier 11, section 6.1) : le joueur place ses unités sur la carte de la
## plaine (trois couloirs) et choisit celle qui garde le camp. Le placement vit dans les drapeaux
## de la partie : `conseil.<unité>` = gauche | centre | droite | camp. Une unité sans place prend
## celle du placement automatique [D] (la plus forte au couloir le plus faible, le centre d'abord).
## Logique pure ; l'écran est [WarCouncilScreen].

const CAMP: String = "camp"
const PREFIX: String = "conseil."


## Places possibles : les couloirs de la bataille, puis le camp.
static func places() -> Array[String]:
	var out := SiegeBattle.lanes()
	out.append(CAMP)
	return out


## Placement complet : unité → place, pour toutes les unités alliées de la partie.
static func placement(flags: Dictionary) -> Dictionary:
	var out := auto(flags)
	for id: Variant in out.keys():
		var chosen := str(flags.get(PREFIX + str(id), ""))
		if chosen in places():
			out[id] = chosen
	return out


## Placement automatique [D] : les unités, de la plus forte à la plus faible, vont chacune au
## couloir le moins fort ; à égalité, le centre, puis la gauche, puis la droite. Personne au camp.
static func auto(flags: Dictionary) -> Dictionary:
	var units := ArmyForce.allied_units(flags)
	units.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.force) > int(b.force))
	var load := {}
	var team: Dictionary = SiegeBattle.data().get("equipe", {})
	for lane in SiegeBattle.lanes():
		load[lane] = int(team.get("force", 0)) if lane == str(team.get("couloir", "")) else 0
	var preference := ["centre", "gauche", "droite"]
	var out := {}
	for u in units:
		var best := ""
		for lane: String in preference:
			if load.has(lane) and (best.is_empty() or int(load[lane]) < int(load[best])):
				best = lane
		out[str(u.id)] = best
		load[best] = int(load[best]) + int(u.force)
	return out


## Drapeaux à poser pour mettre [param unit] à [param place] ({} si la place est inconnue).
## Une seule unité garde le camp : celle qui y était repart au centre.
static func move(flags: Dictionary, unit: String, place: String) -> Dictionary:
	if not place in places() or not placement(flags).has(unit):
		return {}
	var changes := {PREFIX + unit: place}
	if place == CAMP:
		var current := placement(flags)
		for other: Variant in current:
			if str(other) != unit and str(current[other]) == CAMP:
				changes[PREFIX + str(other)] = "centre"
	return changes


## Unité qui garde le camp ("" : aucune).
static func camp_guard(flags: Dictionary) -> String:
	var current := placement(flags)
	for id: Variant in current:
		if str(current[id]) == CAMP:
			return str(id)
	return ""


## Force des unités de chaque couloir (l'équipe des jumeaux comprise), pour l'écran.
static func lane_strength(flags: Dictionary) -> Dictionary:
	return SiegeBattle.from_flags(flags).strength
