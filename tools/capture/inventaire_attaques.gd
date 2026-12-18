extends SceneTree
## Audit de présentation avec les vrais résolveurs du jeu, sans combat ni sauvegarde.
## Produit des fiches techniques ; une famille commune ne prouve pas une image identique.
const OUT := "res://build/audit_attaques"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var catalog := BattleCatalog.shared()
	var staging := BattleStaging.shared()
	var sheets: Array[Dictionary] = []
	var groups := {}
	var counts := {}
	var keys := catalog.techniques.keys()
	keys.sort()
	for id: String in keys:
		var tech := catalog.technique(id)
		var weapons := _weapons(id, tech, catalog)
		for weapon: String in weapons:
			var plan := staging.plan_for(id, tech, weapon)
			var usage := BattleMotions.usage(id, weapon, String(plan.geste))
			var motion := BattleMotions.recipe(usage)
			var distance := _distance(plan)
			counts[distance] = int(counts.get(distance, 0)) + 1
			var sheet := {
				"id": id, "arme": weapon, "nom": tech.get("nom", id),
				"intention": tech.get("description", ""), "cible": tech.get("cible", ""),
				"portee_regle": tech.get("portee", false), "distance_presentation": distance,
				"plan": plan, "mouvement": motion,
				"marqueur_generique_s": BattleMotions.impact(usage),
				"coups_regle": tech.get("coups", 1), "usagers": _users(id, weapon, catalog),
				"surcharges_a_verifier": ["AuthoredDuel3D", "AdultSpearDuel3D", "SpearDuel2D"],
				"validation_artistique": "a_revoir",
			}
			sheets.append(sheet)
			if not plan.has("temps"):
				var signature := JSON.stringify([motion.get("profil", ""), plan.geste,
					plan.trajet, plan.impact, plan.camera])
				if not groups.has(signature): groups[signature] = []
				groups[signature].append(id + (" / " + weapon if weapon != "" else ""))
	var similarities: Array = []
	for group: Array in groups.values():
		if group.size() > 1: similarities.append(group)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var report := {"techniques": keys.size(), "fiches": sheets.size(), "distances": counts,
		"methodologie": "Plans et profils résolus ; surcharges physiques non simulées. "
			+ "portee est une règle de ciblage, pas une preuve de projectile. "
			+ "Groupes = bases communes, pas attaques visuellement identiques.",
		"bases_communes": similarities, "attaques": sheets}
	var file := FileAccess.open(OUT + "/fiches.json", FileAccess.WRITE)
	if file == null:
		push_error("Impossible d'écrire l'audit des attaques")
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	print("AUDIT ATTAQUES : ", keys.size(), " techniques ; ", sheets.size(),
		" fiches ; distances=", counts, " ; ", similarities.size(), " bases partagées")
	quit(0)


func _distance(plan: Dictionary) -> String:
	if plan.has("temps"): return "cinematique_liee"
	if String(plan.trajet) != "": return "projection"
	if String(plan.geste) in ["melee", "estoc", "charge_longue", "bond"]: return "contact"
	return "sur_place"


func _weapons(id: String, tech: Dictionary, catalog: BattleCatalog) -> Array[String]:
	if tech.has("arme"): return [String(tech.arme)]
	var found: Array[String] = []
	for fighter: Dictionary in catalog.fighters.values():
		if _uses(id, fighter):
			for weapon: String in fighter.get("armes", [""]):
				if not weapon in found: found.append(weapon)
	if found.is_empty(): found.append("")
	found.sort()
	return found


func _users(id: String, weapon: String, catalog: BattleCatalog) -> Array[String]:
	var found: Array[String] = []
	for key: String in catalog.fighters:
		var fighter: Dictionary = catalog.fighters[key]
		if _uses(id, fighter) and weapon in fighter.get("armes", [""]):
			found.append(key)
	found.sort()
	return found


func _uses(id: String, fighter: Dictionary) -> bool:
	return id in fighter.get("techniques", []) or id == String(fighter.get("frapper", "")) \
		or (id.begins_with("frapper_") and id.trim_prefix("frapper_") in fighter.get("armes", []))
