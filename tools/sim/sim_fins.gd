extends SceneTree
## Simulation des seuils des fins (dossier 11, section 12.3) : parcourt toutes les combinaisons
## (chaque province jurée, favorable ou absente ; chaque frère rejoint, à l'écart ou chez
## Essomba ; Bakary ; les trois unités de cœur ; la seconde trahison) et donne la répartition des
## fins, toutes combinaisons confondues puis par nombre de provinces jurées. Les forces viennent
## de data/armee/armee.json, les seuils de data/armee/fins.json (SiegeEnding.issue_for).
## Usage : godot --headless --path . -s tools/sim/sim_fins.gd

func _init() -> void:
	var army := ArmyForce.data()
	var prov: Dictionary = army.provinces
	var states := [int(prov.jure.force), int(prov.favorable.force), 0]
	var n := ProvinceAllegiance.ids().size()
	var traitor := ProvinceAllegiance.ids().find(str(army.trahison.province))
	var brother: Dictionary = army.freres
	var b_force := [int(brother.rejoint.force), 0, 0]
	var heart := (army.unites as Array).size()
	var by_sworn: Dictionary = {}
	var total := {"couronnement": 0, "prix_fort": 0, "exil": 0}
	var count := 0
	for code in int(pow(3, n)):
		var force := 0
		var sworn := 0
		var c := code
		var betrayable := false
		for i in n:
			force += states[c % 3]
			if c % 3 == 0:
				sworn += 1
			if i == traitor and c % 3 != 2:
				betrayable = true
			c /= 3
		for k in 9:
			var bf: int = b_force[k % 3] + b_force[k / 3]
			var won := k % 3 == 0 or k / 3 == 0
			for bak in 2:
				for h in heart + 1:
					for betray in 2:
						var f := force + bf + bak * int(army.bakary.force) + h
						if betray == 1 and betrayable:
							f += int(army.trahison.force)
						var issue := SiegeEnding.issue_for(f, won)
						total[issue] += 1
						if not by_sworn.has(sworn):
							by_sworn[sworn] = {"couronnement": 0, "prix_fort": 0, "exil": 0}
						by_sworn[sworn][issue] += 1
						count += 1
	print("Combinaisons : %d (%d provinces)" % [count, n])
	_print("toutes", total)
	for s in range(n, -1, -1):
		_print("%d jurée(s)" % s, by_sworn[s])
	quit()


func _print(label: String, d: Dictionary) -> void:
	var sum := float(d.couronnement + d.prix_fort + d.exil)
	print("%-12s couronnement %5.1f %%   prix fort %5.1f %%   exil %5.1f %%" % [label,
		100.0 * d.couronnement / sum, 100.0 * d.prix_fort / sum, 100.0 * d.exil / sum])
