extends SceneTree
## Durcissement des ennemis (choix de Kevin du 11 décembre, après l'esquive et la parade) : pour
## chaque rencontre, le plus fort multiplicateur de dégâts ennemis (`regles.json` →
## `degats_ennemis`, puis par pas de 0,05 vers 1) qui garde la part de victoires SANS défense dans
## sa fourchette (`victoire_visee`, marge 2 points), sur les 200 combats de test_battle_balance.
## Écrit une ligne JSON par rencontre : {"id", "mult", "victoires"}.
## Usage : godot --headless --path . -s tools/sim/calibre_durete.gd -- [--part=i/n] [rencontre…]

const RUNS: int = 200
const MARGIN: float = 0.02


func _init() -> void:
	var ids: Array[String] = []
	var part := 0
	var parts := 1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="):
			part = int(arg.get_slice("=", 1).get_slice("/", 0))
			parts = int(arg.get_slice("=", 1).get_slice("/", 1))
		else:
			ids.append(arg)
	var catalog := BattleCatalog.shared()
	if ids.is_empty():
		ids.assign(catalog.encounters.keys())
		ids.sort()
	var top := catalog.rule_f("degats_ennemis", 1.0)
	for i in ids.size():
		if i % parts != part:
			continue
		var id := ids[i]
		var data: Dictionary = catalog.encounters[id]
		var target: Array = data.get("victoire_visee", [0.7, 0.9])
		var mult := top
		var rate := 0.0
		while true:
			data["degats_ennemis"] = mult
			rate = float(BattleSim.win_rate(catalog, id, RUNS)["victoires"])
			var floor_ := float(target[0]) + (MARGIN if float(target[0]) > 0.0 else 0.0)
			if rate >= minf(floor_, float(target[1])) or mult <= 1.0:
				break
			mult = maxf(1.0, snappedf(mult - 0.05, 0.01))
		print(JSON.stringify({"id": id, "mult": mult, "victoires": rate}))
	quit()
