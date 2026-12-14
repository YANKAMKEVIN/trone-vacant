class_name BestiaryLog
extends RefCounted
## Ce que la partie sait des ennemis et de la faune (clé `bestiaire`, sauvegarde v8) : des faits
## bruts, rangés par profil de combat et par espèce, que [BestiaryModel] regroupe en entrées.
## Combat : `{profil: {"vus": n, "vaincus": n, "faiblesses": [élément]}}` ; faune :
## `{espece: true}`. Un champ absent ou mal typé est ignoré, jamais la partie entière.

var fights: Dictionary = {}
var fauna: Dictionary = {}


func to_dict() -> Dictionary:
	return {"combat": fights.duplicate(true), "faune": fauna.duplicate(true)}


static func from_dict(value: Variant) -> BestiaryLog:
	var log := BestiaryLog.new()
	if not value is Dictionary:
		return log
	var raw_fights: Variant = (value as Dictionary).get("combat")
	if raw_fights is Dictionary:
		for id: Variant in raw_fights:
			if id is String and not (id as String).is_empty() and raw_fights[id] is Dictionary:
				var fact := _fight(raw_fights[id])
				if int(fact.vus) > 0:
					log.fights[id] = fact
	var raw_fauna: Variant = (value as Dictionary).get("faune")
	if raw_fauna is Dictionary:
		for id: Variant in raw_fauna:
			if id is String and not (id as String).is_empty() and raw_fauna[id] is bool and raw_fauna[id]:
				log.fauna[id] = true
	return log


## Fait d'un profil lu : compteurs entiers ≥ 0 (vus compte les combats, vaincus les corps), faiblesses en textes sans doublon.
static func _fight(raw: Dictionary) -> Dictionary:
	var seen := maxi(0, _count(raw.get("vus")))
	var beaten := maxi(0, _count(raw.get("vaincus")))
	var weak: Array[String] = []
	if raw.get("faiblesses") is Array:
		for w: Variant in raw.faiblesses:
			if w is String and not (w as String).is_empty() and not weak.has(w):
				weak.append(w)
	return {"vus": seen, "vaincus": beaten, "faiblesses": weak}


static func _count(value: Variant) -> int:
	if (value is int or value is float) and is_finite(float(value)):
		return int(value)
	return 0


## Retient le bilan d'un combat ([method Battle.results]) : chaque ennemi venu sur le terrain
## est vu une fois par combat, vaincu s'il est tombé ou s'est rendu ; les faiblesses révélées
## restent. Un entraînement de l'École compte aussi (les adversaires y sont réels).
func record_battle(results: Dictionary) -> void:
	var met: Dictionary = {}
	for e: Variant in results.get("ennemis", []):
		if not e is Dictionary or not (e as Dictionary).get("id") is String:
			continue
		var id: String = e.id
		var fact: Dictionary = met.get(id, {"vus": 1, "vaincus": 0})
		if bool(e.get("vaincu", false)):
			fact.vaincus = int(fact.vaincus) + 1
		met[id] = fact
	for id: String in met:
		var fact: Dictionary = fights.get(id, {"vus": 0, "vaincus": 0, "faiblesses": [] as Array[String]})
		fact.vus = int(fact.vus) + 1
		fact.vaincus = int(fact.vaincus) + int(met[id].vaincus)
		fights[id] = fact
	var known: Variant = results.get("bestiaire", {})
	if known is Dictionary:
		for id: Variant in known:
			if id is String and fights.has(id) and known[id] is Array:
				learn(id, known[id])


## Ajoute les faiblesses [param elements] du profil [param id] déjà vu.
func learn(id: String, elements: Array) -> void:
	if not fights.has(id):
		return
	var weak: Array = fights[id].faiblesses
	for w: Variant in elements:
		if w is String and not (w as String).is_empty() and not weak.has(w):
			weak.append(w)


## Note une espèce de faune aperçue ; vrai si c'est la première fois.
func note_fauna(species: String) -> bool:
	if species.is_empty() or fauna.has(species):
		return false
	fauna[species] = true
	return true


## Faiblesses connues par profil, pour [method Battle.create] : un combat les montre d'emblée.
func weaknesses() -> Dictionary:
	var out := {}
	for id: String in fights:
		var weak: Array = fights[id].faiblesses
		if not weak.is_empty():
			out[id] = weak.duplicate()
	return out


func seen(id: String) -> int:
	return int((fights.get(id, {}) as Dictionary).get("vus", 0))


func beaten(id: String) -> int:
	return int((fights.get(id, {}) as Dictionary).get("vaincus", 0))
