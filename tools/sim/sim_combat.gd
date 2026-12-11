extends SceneTree
## Simulation d'équilibrage des rencontres : part de victoires d'une équipe moyenne et durée.
## Usage : godot --headless --path . -s tools/sim/sim_combat.gd -- [--combats=200]
##   [--terrain=<état>|--terrain=tous] [--defense=<joueur>|--defense=tous] [rencontre…]
## --terrain : sous un état de terrain du climat (data/climat/etats.json), ou tous les états.
## --defense : esquive et parade d'un joueur type (data/battle/defense.json → simulation), ou
##   tous les joueurs types côte à côte ; par défaut aucune (l'équilibrage visé).

func _init() -> void:
	var runs := 200
	var ids: Array[String] = []
	var terrains: Array[String] = [""]
	var players: Array[String] = [""]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--combats="):
			runs = int(arg.get_slice("=", 1))
		elif arg == "--terrain=tous":
			terrains.append_array(ClimateCatalog.shared().states.keys())
		elif arg.begins_with("--terrain="):
			terrains = [arg.get_slice("=", 1)]
		elif arg == "--defense=tous":
			players.assign((BattleDefense.data().get("simulation", {}) as Dictionary).keys().filter(
				func(k: String) -> bool: return not k.begins_with("_")))
		elif arg.begins_with("--defense="):
			players = [arg.get_slice("=", 1)]
		else:
			ids.append(arg)
	var catalog := BattleCatalog.shared()
	if ids.is_empty():
		ids.assign(catalog.encounters.keys())
	for id in ids:
		for terrain in terrains:
			for player in players:
				var r := BattleSim.win_rate(catalog, id, runs, terrain, player)
				var target: Array = catalog.encounters[id].get("victoire_visee", [0.0, 1.0])
				print("%-18s %-12s %-8s victoires %5.1f %%  (visé %d–%d %%)  tours moyens %.1f" % [id,
					terrain if not terrain.is_empty() else "-", player if not player.is_empty() else "-",
					r["victoires"] * 100.0, roundi(target[0] * 100), roundi(target[1] * 100),
					r["tours_moyens"]])
	quit()
