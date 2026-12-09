extends SceneTree
## Simulation d'équilibrage des rencontres : part de victoires d'une équipe moyenne et durée.
## Usage : godot --headless --path . -s tools/sim/sim_combat.gd -- [--combats=200] [rencontre…]

func _init() -> void:
	var runs := 200
	var ids: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--combats="):
			runs = int(arg.get_slice("=", 1))
		else:
			ids.append(arg)
	var catalog := BattleCatalog.shared()
	if ids.is_empty():
		ids.assign(catalog.encounters.keys())
	for id in ids:
		var r := BattleSim.win_rate(catalog, id, runs)
		var target: Array = catalog.encounters[id].get("victoire_visee", [0.0, 1.0])
		print("%-18s victoires %5.1f %%  (visé %d–%d %%)  tours moyens %.1f" % [id,
			r["victoires"] * 100.0, roundi(target[0] * 100), roundi(target[1] * 100), r["tours_moyens"]])
	quit()
