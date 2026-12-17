class_name PracticeCatalog
extends RefCounted
## Une copie du catalogue : les exercices n'empruntent ni équipe ni sac à la partie.


static func data() -> Dictionary:
	return DataFile.load_dict("res://data/battle/pratique.json")


static func make(id: String) -> BattleCatalog:
	var spec: Dictionary = data().scenarios.get(id, {})
	assert(not spec.is_empty(), "Exercice inconnu")
	var sources := {}
	for file in BattleCatalog.FILES:
		sources[file] = DataFile.load_dict(BattleCatalog.DIR + file + ".json").duplicate(true)
	var catalog := BattleCatalog.from_dicts(sources)
	if spec.get("conduit", false):
		return PracticeFormation.apply(catalog, DataFile.load_dict("res://data/battle/conduit.json"))
	if spec.get("formation", false):
		return PracticeFormation.apply(catalog)
	var boss := bool(spec.get("boss", false))
	var enemy := String(spec.get("ennemi", "capitaine_essomba" if boss else "garde_essomba"))
	var profile: Dictionary = catalog.fighters[enemy]
	profile.inerte = bool(spec.get("inerte", false))
	profile.techniques = [String(spec.technique)]
	profile.frapper = String(spec.technique)
	profile.stats.pv = int(data().parametres.pv_capitaine if boss else data().parametres.pv_exercice)
	profile.stats.force = int(data().parametres.force)
	profile.stats.pv = int(spec.get("pv", profile.stats.pv))
	profile.stats.vitesse = int(spec.get("vitesse", profile.stats.vitesse))
	if boss:
		profile.techniques = []
		profile.phases = BattleMomentum.data().phases.duplicate(true)
		profile.frapper = "frapper_garde"
	else:
		catalog.techniques[String(spec.technique)].cout = 0
	catalog.encounters["pratique"] = {"equipe": [{"id": "kame", "arme": "lance",
		"posture": "assaut"}, {"id": "alma"}], "ennemis": [{"id": enemy}],
		"objets": (data().parametres.objets as Dictionary).duplicate(),
		"entrainement": true, "degats_ennemis": 1.0}
	if spec.has("rencontre"):
		catalog.encounters["pratique"] = spec.rencontre.duplicate(true)
	return catalog
