class_name ClimateResolver
extends RefCounted
## Conditions d'un lieu à un moment : saison du chapitre, météo, lumière, ambiance sonore,
## zones de déplacement, et l'état de terrain qui s'appliquera aux combats. Sans hasard :
## mêmes entrées, mêmes conditions (règle « prévisible, jamais au hasard »).
##
## Règles de l'état ([« Climats et milieux » v1, section 1]) : aucun en intérieur ; un lieu qui
## a son propre état remplace celui de la province (jamais les deux) ; un drapeau de l'histoire
## peut le retirer (la digue de Kossa) ou l'allumer hors de ses moments (les puits rallumés).


## [param flags] : drapeaux de l'histoire (id → vrai). [param chapter] : numéro du chapitre.
static func resolve(catalog: ClimateCatalog, region_id: String, place: String, moment: String,
		chapter: int, flags: Dictionary = {}) -> Dictionary:
	var region := catalog.region(region_id)
	var milieu := catalog.milieu(region_id, place)
	var weather: Array[String] = []
	weather.assign((region.get("meteo", {}) as Dictionary).get(moment, []))
	for w: String in milieu.get("meteo", []):
		if not w in weather:
			weather.append(w)
	var zones: Array[String] = []
	zones.assign(milieu.get("zones", []))
	var indoor := bool(milieu.get("interieur", false))
	return {
		"region": region_id, "lieu": place, "moment": moment, "chapitre": chapter,
		"saison": String((region.get("chapitres", {}) as Dictionary).get(str(chapter), "")),
		"meteo": [] as Array[String] if indoor else weather,
		"lumiere": (region.get("lumiere", {}) as Dictionary).get(moment, {}),
		"ambiance": String((region.get("ambiance", {}) as Dictionary).get(moment, "")),
		"zones": zones,
		"interieur": indoor,
		"feu": bool(milieu.get("feu", false)),
		"etat": "" if indoor else _state(region, milieu, moment, chapter, flags),
	}


static func _state(region: Dictionary, milieu: Dictionary, moment: String, chapter: int,
		flags: Dictionary) -> String:
	if milieu.has("etat"):
		if milieu.has("etat_jusqu_a") and bool(flags.get(String(milieu["etat_jusqu_a"]), false)):
			return ""
		var when: Array = milieu.get("etat_moments", [])
		return String(milieu["etat"]) if when.is_empty() or moment in when else ""
	var rule: Dictionary = region.get("etat", {}) if region.get("etat") is Dictionary else {}
	if rule.is_empty():
		return ""
	if rule.has("aussi_si") and bool(flags.get(String(rule["aussi_si"]), false)):
		return String(rule["id"])
	var when: Array = rule.get("moments", [])
	var by_chapter: Dictionary = rule.get("chapitres", {})
	if by_chapter.has(str(chapter)):
		when = by_chapter[str(chapter)]
	elif not by_chapter.is_empty():
		return ""
	return String(rule["id"]) if when.is_empty() or moment in when else ""
