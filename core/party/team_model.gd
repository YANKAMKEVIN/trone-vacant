class_name TeamModel
extends RefCounted
## L'écran Équipe, sans écran : carte et fiche d'un compagnon (portrait, niveau, PV, Énergie,
## arme ou voies, posture), et le « toucher puis toucher » qui change l'ordre et les actifs.
## Données : `data/battle/combattants.json` (profils), `data/ui/equipe.json` (textes, portraits).

const UI_PATH: String = "res://data/ui/equipe.json"
const ACTIVE: String = "actifs"
const RESERVE: String = "reserve"

static var _ui: Dictionary = {}


static func ui() -> Dictionary:
	if _ui.is_empty():
		_ui = DataFile.load_dict(UI_PATH)
	return _ui


static func text(key: String, values: Dictionary = {}) -> String:
	var t := str((ui().get("textes", {}) as Dictionary).get(key, key))
	for k: String in values:
		t = t.replace("{%s}" % k, str(values[k]))
	return t


static func profile(id: String) -> Dictionary:
	return BattleCatalog.shared().fighters.get(id, {})


static func name_of(id: String) -> String:
	return HeroNames.name_of(id, str(profile(id).get("nom", id.capitalize())))


## Niveau du compagnon dans la partie ([PartyProgress]) ; celui du profil sans partie.
static func level(party: PartyState, id: String) -> int:
	if party == null:
		return int(profile(id).get("niveau", 1))
	return PartyProgress.new().level(party, id)


## Caractéristiques au niveau du compagnon (croissance du profil).
static func stats(party: PartyState, id: String) -> Dictionary:
	return Combatant.grown_stats(profile(id), level(party, id))


static func max_pv(id: String, party: PartyState = null) -> int:
	return maxi(1, int(stats(party, id).get("pv", 1)))


## PV du compagnon dans la partie (pleins s'ils n'ont pas été entamés), bornés à 1..max.
static func pv(party: PartyState, id: String) -> int:
	var stored: Variant = party.member_value(id, "pv")
	var top := max_pv(id, party)
	return top if stored == null else clampi(int(stored), 1, top)


## Expérience : {niveau, part (0 à 1 du niveau en cours), maitrise (points gagnés)}.
static func experience(party: PartyState, id: String) -> Dictionary:
	var rules := Progression.shared()
	var xp := PartyProgress.new().xp(party, id)
	var lvl := rules.level_of(xp)
	return {"niveau": lvl, "part": rules.progress(xp), "maitrise": rules.mastery_points(lvl)}


static func max_energy() -> int:
	return int(BattleCatalog.shared().rule("energie.max", 100))


static func portrait(id: String) -> String:
	return str((ui().get("portraits", {}) as Dictionary).get(id, ""))


## Arme portée (Kamé) ou première arme du profil.
static func weapon(party: PartyState, id: String) -> String:
	var armes: Array = profile(id).get("armes", [])
	return str(party.member_value(id, "arme", armes[0] if not armes.is_empty() else ""))


static func weapon_name(weapon_id: String) -> String:
	return str((ui().get("armes", {}) as Dictionary).get(weapon_id, weapon_id.capitalize()))


## Posture en cours, "" pour un compagnon qui n'en porte pas (seul Kamé en a).
static func posture(party: PartyState, id: String) -> String:
	var postures: Array = profile(id).get("postures", [])
	if postures.is_empty():
		return ""
	return str(party.member_value(id, "posture", postures[0]))


## Carte d'un compagnon : {id, nom, portrait, niveau, xp_part, pv, pv_max, energie_max, ligne,
## actif}.
static func card(party: PartyState, id: String) -> Dictionary:
	var catalog := BattleCatalog.shared()
	var line := weapon_name(weapon(party, id))
	var stance := posture(party, id)
	if not stance.is_empty():
		line += " · " + str((catalog.postures.get(stance, {}) as Dictionary).get("nom", stance))
	elif _ways(id).size() > 0:
		line += " · %d %s" % [_ways(id).size(), text("voies").to_lower()]
	return {
		"id": id, "nom": name_of(id), "portrait": portrait(id),
		"niveau": level(party, id), "xp_part": Progression.shared().progress(
			PartyProgress.new().xp(party, id)),
		"pv": pv(party, id), "pv_max": max_pv(id, party), "energie_max": max_energy(),
		"ligne": line, "actif": party.active.has(id),
	}


## Fiche détaillée : lignes [libellé, valeur] sous la carte.
static func sheet(party: PartyState, id: String) -> Array[Array]:
	var catalog := BattleCatalog.shared()
	var lines: Array[Array] = []
	var exp := experience(party, id)
	lines.append([text("niveau_court"), text("niveau_ligne", {"n": exp.niveau,
		"p": roundi(float(exp.part) * 100.0)})])
	lines.append([text("maitrise"), str(exp.maitrise)])
	lines.append([text("pv"), "%d / %d" % [pv(party, id), max_pv(id, party)]])
	lines.append([text("energie"), "%d" % max_energy()])
	lines.append([text("arme"), weapon_name(weapon(party, id))])
	var stance := posture(party, id)
	if not stance.is_empty():
		lines.append([text("posture"), str((catalog.postures.get(stance, {}) as Dictionary).get("nom", stance))])
		var imprint := str(party.member_value(id, "impregnation", ""))
		lines.append([text("impregnation"), text("aucune") if imprint.is_empty()
			else str((catalog.imprints.get(imprint, {}) as Dictionary).get("nom", imprint))])
	var ways := _ways(id)
	if not ways.is_empty():
		lines.append([text("voies"), " · ".join(ways)])
	var grown := stats(party, id)
	for key: String in (ui().get("textes", {}) as Dictionary).get("stats", {}):
		if grown.has(key):
			lines.append([str(ui().textes.stats[key]), str(int(grown[key]))])
	return lines


## Noms des voies (catégorie « voie ») d'un compagnon qui n'a pas de posture.
static func _ways(id: String) -> Array[String]:
	var names: Array[String] = []
	if not (profile(id).get("postures", []) as Array).is_empty():
		return names
	var catalog := BattleCatalog.shared()
	for t: String in profile(id).get("techniques", []):
		var tech: Dictionary = catalog.techniques.get(t, {})
		if str(tech.get("categorie", "")) == "voie":
			names.append(str(tech.get("nom", t)))
	return names


## Toucher puis toucher : premier toucher = choisir, second = échanger, mettre en combat ou en
## réserve. Une place est {zone: "actifs"|"reserve", id: compagnon ou "" (place libre)}.
class Picker:
	extends RefCounted
	var party: PartyState
	## Compagnon choisi, "" si aucun.
	var chosen: String = ""

	func _init(p: PartyState) -> void:
		party = p

	## Rend {action, message} ; action = choisir, lacher, echanger, en_combat, en_reserve, refus.
	func touch(zone: String, id: String) -> Dictionary:
		if chosen.is_empty():
			if id.is_empty():
				return {"action": "rien", "message": ""}
			chosen = id
			return {"action": "choisir", "message": TeamModel.text("aide_choisi", {"nom": TeamModel.name_of(id)})}
		var from := chosen
		chosen = ""
		if id == from:
			return {"action": "lacher", "message": TeamModel.text("aide")}
		if not id.is_empty():
			if party.swap(from, id):
				return {"action": "echanger", "message": TeamModel.text("aide")}
			return {"action": "refus", "message": TeamModel.text("chef")}
		if zone == TeamModel.ACTIVE:
			if party.active.has(from):
				return {"action": "lacher", "message": TeamModel.text("aide")}
			if party.promote(from):
				return {"action": "en_combat", "message": TeamModel.text("aide")}
			return {"action": "refus", "message": TeamModel.text("plein")}
		if party.reserve.has(from):
			return {"action": "lacher", "message": TeamModel.text("aide")}
		if party.demote(from):
			return {"action": "en_reserve", "message": TeamModel.text("aide")}
		var reason := "chef" if from == party.chief else "dernier"
		return {"action": "refus", "message": TeamModel.text(reason)}
