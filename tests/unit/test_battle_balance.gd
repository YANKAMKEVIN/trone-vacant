extends GutTest
## Simulation d'équilibrage (dossier des systèmes v0) : chaque rencontre est gagnée par une
## équipe moyenne dans sa fourchette visée, sur 200 combats. Une donnée qui casse l'équilibre
## casse la CI. Détail par rencontre : `godot --headless -s tools/sim/sim_combat.gd`.

const RUNS: int = 200


func test_every_encounter_is_in_its_target_win_range() -> void:
	var catalog := BattleCatalog.shared()
	for id: String in catalog.encounters:
		var target: Array = catalog.encounters[id].get("victoire_visee", [0.7, 0.9])
		var result := BattleSim.win_rate(catalog, id, RUNS)
		assert_between(float(result["victoires"]), float(target[0]), float(target[1]),
			"%s : %.0f %% de victoires" % [id, result["victoires"] * 100.0])
		assert_between(float(result["tours_moyens"]), 6.0, 60.0, "%s : durée" % id)
