extends GutTest
## Équilibrage sous le climat (« Climats et milieux » v1, section 7) : une rencontre qui se joue
## sous un état de terrain (`"etat_terrain"` dans `rencontres.json`) reste dans sa fourchette
## visée avec l'état actif, et l'état ne la déplace pas de plus de 8 points. Détail :
## `godot --headless --path . -s tools/sim/sim_combat.gd -- --terrain=tous`.

const RUNS: int = 200
const MAX_SHIFT: float = 0.08


func test_every_encounter_under_its_state_stays_balanced() -> void:
	var catalog := BattleCatalog.shared()
	var checked := 0
	for id: String in catalog.encounters:
		var state := String(catalog.encounters[id].get("etat_terrain", ""))
		if state.is_empty():
			continue
		assert_true(ClimateCatalog.shared().states.has(state), "%s : état %s inconnu" % [id, state])
		var target: Array = catalog.encounters[id].get("victoire_visee", [0.7, 0.9])
		var base := float(BattleSim.win_rate(catalog, id, RUNS)["victoires"])
		var under := float(BattleSim.win_rate(catalog, id, RUNS, state)["victoires"])
		assert_between(under, float(target[0]), float(target[1]),
			"%s sous %s : %.0f %%" % [id, state, under * 100.0])
		assert_lt(absf(under - base), MAX_SHIFT + 0.0001,
			"%s : %s déplace de %.0f points" % [id, state, (under - base) * 100.0])
		checked += 1
	if checked == 0:
		pass_test("aucune rencontre de province pour l'instant (salle du trône : intérieur)")


func test_a_state_is_replayable_with_the_same_seed() -> void:
	var catalog := BattleCatalog.shared()
	var id: String = catalog.encounters.keys()[0]
	var a := BattleSim.play(catalog, id, 11, "normal", "harmattan")
	var b := BattleSim.play(catalog, id, 11, "normal", "harmattan")
	assert_eq(a.log, b.log, "même graine + même état = même combat")
	assert_eq(a.outcome, b.outcome)
