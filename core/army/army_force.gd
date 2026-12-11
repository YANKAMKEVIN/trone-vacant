class_name ArmyForce
extends RefCounted
## La force de l'armée du siège (dossier des systèmes v0 ; dossier 11, section 7.1) : chaque
## province, frère neutre, Bakary et unité de cœur devient une source, avec ce qu'elle apporte et
## ses mots pour le conseil de guerre (« le joueur voit toujours pourquoi, jamais combien »).
## Logique pure : tout vient des drapeaux de la partie et de `data/armee/armee.json`.
##
## Source : {id, genre ("province" | "frere" | "bakary" | "unite" | "trahison"), nom, etat,
## force, ennemi, present, mots, porteur}. « present » : une bannière à la table ; une source
## absente garde son siège vide.

const PATH: String = "res://data/armee/armee.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Toutes les sources, dans l'ordre du conseil : provinces (par chapitre), frères, Bakary, unités
## de cœur ; la seconde trahison en dernier si elle n'a pas été déjouée ([param with_betrayal]).
static func sources(flags: Dictionary, with_betrayal: bool = true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in ProvinceAllegiance.ids():
		out.append(_province(flags, id))
	for id: Variant in (data().get("freres", {}) as Dictionary).get("ids", []):
		out.append(_brother(flags, str(id)))
	out.append(_bakary(flags))
	for unit: Variant in data().get("unites", []):
		out.append(_unit(flags, unit as Dictionary))
	if with_betrayal and betrayed(flags):
		out.append(_betrayal())
	return out


## Force totale ; sans la trahison, c'est celle que montre le conseil de guerre.
static func total(flags: Dictionary, with_betrayal: bool = true) -> int:
	var sum := 0
	for s in sources(flags, with_betrayal):
		sum += int(s.force)
	return sum


## Vrai si la seconde trahison frappe : non déjouée, et la province désignée a envoyé une unité.
static func betrayed(flags: Dictionary) -> bool:
	var t: Dictionary = data().get("trahison", {})
	if t.is_empty() or StoryScene.holds(str(t.get("dejouee", "")), flags):
		return false
	var id := str(t.get("province", ""))
	if not FileAccess.file_exists(ProvinceAllegiance.ROOT + "%s.json" % id):
		return false
	return int(_province(flags, id).force) > 0


## État d'un frère neutre : « rejoint », « ecart » ou « essomba » (choix du chapitre 13, sinon
## sa loyauté : ≥ seuil rejoint, ≥ 0 à l'écart, en dessous chez Essomba).
static func brother_state(flags: Dictionary, id: String) -> String:
	var b: Dictionary = data().get("freres", {})
	var chosen := str(flags.get(str(b.get("drapeau", "ch13.%s")) % id, ""))
	if chosen in ["rejoint", "ecart", "essomba"]:
		return chosen
	var loyalty := float(flags.get("allegeance.%s" % id, b.get("depart", -20)))
	if loyalty >= float(b.get("seuil", 40)):
		return "rejoint"
	return "ecart" if loyalty >= 0.0 else "essomba"


## Vrai si au moins un frère neutre est gagné (condition du couronnement).
static func brother_won(flags: Dictionary) -> bool:
	for id: Variant in (data().get("freres", {}) as Dictionary).get("ids", []):
		if brother_state(flags, str(id)) == "rejoint":
			return true
	return false


## Unités alliées présentes (force > 0), celles qui se placent au conseil.
static func allied_units(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in sources(flags, false):
		if int(s.force) > 0 and str(s.genre) != "bakary":
			out.append(s)
	return out


## Nombre d'unités chez Essomba en plus (provinces hostiles, frères passés chez lui).
static func enemy_units(flags: Dictionary) -> int:
	var n := 0
	for s in sources(flags, false):
		if bool(s.ennemi):
			n += 1
	return n


static func _source(id: String, kind: String, name: String, state: String, rule: Dictionary,
		) -> Dictionary:
	var force := int(rule.get("force", 0))
	return {"id": id, "genre": kind, "nom": name, "etat": state, "force": force,
		"ennemi": bool(rule.get("ennemi", false)), "present": force > 0,
		"mots": str(rule.get("mots", "")), "porteur": str(rule.get("porteur", ""))}


static func _province(flags: Dictionary, id: String) -> Dictionary:
	var p := ProvinceAllegiance.load_province(id)
	var state := str(p.tier(flags).get("id", "neutre"))
	var rule: Dictionary = (data().get("provinces", {}) as Dictionary).get(state, {})
	var s := _source(id, "province", str(p.data.get("nom", id)), state, rule)
	s.porteur = str(p.data.get("chef", ""))
	return s


static func _brother(flags: Dictionary, id: String) -> Dictionary:
	var state := brother_state(flags, id)
	var rule: Dictionary = (data().get("freres", {}) as Dictionary).get(state, {})
	return _source(id, "frere", id.capitalize(), state, rule)


static func _bakary(flags: Dictionary) -> Dictionary:
	var b: Dictionary = data().get("bakary", {})
	var won := StoryScene.holds(str(b.get("si", "")), flags)
	var rule := b if won else {"mots": I18n.t("Il est encore de l'autre côté des murs.")}
	return _source("bakary", "bakary", str(b.get("nom", "Bakary")), "rallie" if won else "face",
		rule)


static func _unit(flags: Dictionary, unit: Dictionary) -> Dictionary:
	var here := StoryScene.holds(str(unit.get("si", "")), flags)
	var rule := unit if here else {"mots": "", "porteur": str(unit.get("porteur", ""))}
	return _source(str(unit.get("id", "")), "unite", str(unit.get("nom", "")),
		"present" if here else "absent", rule)


static func _betrayal() -> Dictionary:
	var t: Dictionary = data().get("trahison", {})
	return _source("trahison", "trahison", I18n.t("La seconde trahison"), "frappe",
		{"force": int(t.get("force", -3)), "mots": I18n.t("Une unité a tourné ses lances.")})
