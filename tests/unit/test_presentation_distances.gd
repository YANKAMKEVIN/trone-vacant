extends GutTest
## Point 01/03 du programme combat : chaque technique a une distance de présentation
## cohérente (sur place, projection, contact) ; les bonds sont réservés au contact.
## Mêmes règles que `tools/capture/inventaire_attaques_impl.gd` (inventaire des attaques).

## Seules exceptions documentées : un estoc de perche qui lance une goutte, un semis de pièges sur place.
const PROJECTION_ESTOC := ["remous"]
const SUR_PLACE_TIR := ["semer_pieges"]
const CONTACT_GESTES := ["melee", "estoc", "charge_longue", "bond"]


func _plans() -> Array[Dictionary]:
	var catalog := BattleCatalog.shared()
	var staging := BattleStaging.shared()
	var out: Array[Dictionary] = []
	for id: String in catalog.techniques.keys():
		var tech := catalog.technique(id)
		var plan := staging.plan_for(id, tech, String(tech.get("arme", "")))
		out.append({"id": id, "plan": plan})
	return out


func _distance(plan: Dictionary) -> String:
	if plan.has("temps"): return "cinematique_liee"
	if String(plan.trajet) != "": return "projection"
	if String(plan.geste) in CONTACT_GESTES: return "contact"
	return "sur_place"


func test_bond_is_only_ever_a_contact_attack() -> void:
	var bonds := 0
	for entry in _plans():
		var plan: Dictionary = entry.plan
		if plan.has("temps") or String(plan.geste) != "bond": continue
		bonds += 1
		assert_eq(_distance(plan), "contact", "%s : un bond reste une attaque de contact" % entry.id)
	assert_gt(bonds, 0, "le catalogue contient des bonds")


func test_every_technique_has_a_known_distance() -> void:
	for entry in _plans():
		assert_true(_distance(entry.plan) in ["cinematique_liee", "projection", "contact", "sur_place"], entry.id)


func test_odd_pairings_are_only_the_documented_exceptions() -> void:
	for entry in _plans():
		var plan: Dictionary = entry.plan
		if plan.has("temps"): continue
		if _distance(plan) == "projection" and String(plan.geste) == "estoc":
			assert_true(entry.id in PROJECTION_ESTOC, "%s : estoc projeté non documenté" % entry.id)
		if _distance(plan) == "sur_place" and String(plan.geste) == "tir":
			assert_true(entry.id in SUR_PLACE_TIR, "%s : tir sur place non documenté" % entry.id)
