class_name PracticeFormation
extends RefCounted
## Construit les trois rôles et les techniques prêtées dans un catalogue déjà isolé.


static func data() -> Dictionary:
	return DataFile.load_dict("res://data/battle/formation.json")


static func apply(catalog: BattleCatalog, d: Dictionary = {}) -> BattleCatalog:
	if d.is_empty():
		d = data()
	for id: String in d.profils:
		var spec: Dictionary = d.profils[id]
		var profile: Dictionary = catalog.fighters[String(spec.source)].duplicate(true)
		for key: String in spec:
			if key != "source":
				profile[key] = spec[key].duplicate(true) if spec[key] is Dictionary or spec[key] is Array \
					else spec[key]
		profile["niveau"] = 3
		profile["croissance"] = {}
		profile["xp"] = 0
		catalog.fighters[id] = profile
	for id: String in d.techniques:
		catalog.techniques[id] = (d.techniques[id] as Dictionary).duplicate(true)
	catalog.effects[String(d.tactique.effet_preparation)] = d.effet.duplicate(true)
	for id: String in d.prets:
		var profile: Dictionary = catalog.fighters[id]
		for tech: String in d.prets[id]:
			if not tech in profile.techniques:
				profile.techniques.append(tech)
	catalog.encounters["pratique"] = d.rencontre.duplicate(true)
	catalog.encounters.pratique["tactique"] = d.tactique.duplicate(true)
	return catalog
