extends RefCounted
## Audit de présentation avec les vrais résolveurs du jeu, sans combat ni sauvegarde.
## Produit des fiches techniques ; une famille commune ne prouve pas une image identique.
const OUT := "res://build/audit_attaques"


func run(tree: SceneTree) -> void:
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
				"surcharges_a_verifier": ["AuthoredDuel3D", "AdultSpearDuel3D", "AdultSabreDuel3D", "AdultMasseDuel3D", "SpearProjection3D", "SpearDuel2D"],
				"pilotes_conditionnels": _pilots(id, weapon),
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
		tree.quit(1)
		return
	file.store_string(JSON.stringify(report, "\t") + "\n")
	file.close()
	print("AUDIT ATTAQUES : ", keys.size(), " techniques ; ", sheets.size(),
		" fiches ; distances=", counts, " ; ", similarities.size(), " bases partagées")
	tree.quit(0)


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


## Décrit les surcharges disponibles, sans prétendre les avoir jouées dans chaque contexte.
func _pilots(id: String, weapon: String) -> Array[Dictionary]:
	var source := ""
	var scope := "Kamé adulte, non enraciné, seul allié contre un garde d’Essomba"
	var distance := "contact"
	var clips: Array[Dictionary] = []
	var camera := ""
	if weapon == "lance" and AdultSpearAttacks3D.supports(id):
		source = AdultSpearAttacks3D.PATH
		var profile: Dictionary = AdultSpearAttacks3D.data()[id]
		clips.append(profile)
		camera = str(profile.camera)
	elif weapon == "sabre" and id == "frapper_sabre":
		source = AdultSabreDuel3D.PATH
		for cut: Dictionary in AdultSabreDuel3D.data().coupes: clips.append(cut)
		camera = "sabre_croise"
	elif weapon == "masse" and id in AdultMasseDuel3D.IDS:
		source = AdultMasseDuel3D.PATH
		var profile: Dictionary = AdultMasseDuel3D.data()[id]
		clips.append(profile)
		camera = str(profile.plan.camera)
	elif weapon == "lance" and SpearProjection3D.PROFILES.has(id):
		source = SpearProjection3D.PROFILES[id]
		var profile := SpearProjection3D.data(id)
		clips.append(profile.geste)
		camera = str(profile.plan.camera)
		scope = "Kamé adulte/lance ; déplacement du porteur nul ; effectifs variables"
		distance = "projection"
	if source.is_empty(): return []
	var phases: Array[Dictionary] = []
	for clip in clips:
		phases.append({"contact_s":clip.contact_s,"duree_s":clip.duree_s,
			"poses_ecrites":clip.get("poses",[]).size()})
	return [{"moteur":"3D","porteur":"kame_adulte","condition":scope,
		"source":source,"distance":distance,"camera":camera,"phases":phases,
		"validation_artistique":"voir journal QA par source, pas une validation du catalogue"}]
