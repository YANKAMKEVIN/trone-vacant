class_name Harvest
extends RefCounted
## Récolte légère (« Climats et milieux » v1, décision de Kevin du 9 décembre) : une poignée de
## points PRENDRE par lieu, posés par ses données (`recolte` de `data/lieux/<lieu>.json` :
## {id, objet, quantite, position, si}). Un point pris le reste jusqu'au prochain repos au foyer
## ([member GameState.harvested], sauvegarde v5). Jamais de collecte répétée pour monter.

## Points de récolte valides des données d'un lieu.
static func points(place_data: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw: Variant in place_data.get("recolte", []):
		if not raw is Dictionary:
			continue
		var at: Variant = raw.get("position")
		if str(raw.get("id", "")).is_empty() or str(raw.get("objet", "")).is_empty() \
				or not (at is Array and (at as Array).size() == 2):
			continue
		var p: Dictionary = (raw as Dictionary).duplicate(true)
		p["quantite"] = maxi(1, int(raw.get("quantite", 1)))
		out.append(p)
	return out


static func is_taken(state: GameState, place_id: String, point_id: String) -> bool:
	return (state.harvested.get(place_id, []) as Array).has(point_id)


## Vrai si le point peut être pris : pas encore pris, condition d'histoire tenue.
static func available(state: GameState, place_id: String, point: Dictionary) -> bool:
	return not is_taken(state, place_id, str(point.get("id", ""))) \
		and StoryScene.holds(str(point.get("si", "")), state.flags)


## Prend le point : {ok, objet, ajoute}. Sac plein pour cet objet → rien ne change (le point
## reste là). Une partie seulement tient dans le sac → le reste est perdu, le point est pris.
static func take(state: GameState, place_id: String, point: Dictionary) -> Dictionary:
	var item := str(point.get("objet", ""))
	if not available(state, place_id, point):
		return {"ok": false, "objet": item, "ajoute": 0}
	var added := state.party.add_item(item, int(point.get("quantite", 1)))
	if added <= 0:
		return {"ok": false, "objet": item, "ajoute": 0}
	var taken: Array = state.harvested.get(place_id, [])
	taken.append(str(point.id))
	state.harvested[place_id] = taken
	return {"ok": true, "objet": item, "ajoute": added}


## Repos au foyer : tout ce qui a été pris revient.
static func regrow(state: GameState) -> void:
	state.harvested.clear()
