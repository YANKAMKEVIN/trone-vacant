extends SceneTree
## Propose des bassins où nager au bord du chemin d'un lieu tracé (exploration, lot 7) : chaque
## place touche le chemin en un seul endroit, reste dans le lieu, sur une eau profonde, sans
## objet dedans ([SwimCheck]) ; les plus loin des déclencheurs du récit d'abord. Le résultat se
## recopie dans `trace.nages`, à la main.
## Usage : godot --headless --path . -s tools/traces/nages.gd -- <lieu> [rayon=5] [entame=1.2] [n=8]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Usage : -- <lieu> [rayon] [entame] [n]")
		quit(1)
		return
	var layout := RoomLayout.load_place(args[0])
	var radius := float(args[1]) if args.size() > 1 else 5.0
	var bite := float(args[2]) if args.size() > 2 else 1.2
	var count := int(args[3]) if args.size() > 3 else 8
	var rules := SwimRules.load_default()
	rules.set_zones(layout.data.get("zones", []), layout.ground_y)
	var avoid: Array[Vector2] = []
	var path := "res://data/recit/declencheurs/%s.json" % args[0]
	if FileAccess.file_exists(path):
		for t: Dictionary in DataFile.load_dict(path).get("declencheurs", []):
			avoid.append(Vector2(float(t.position[0]), float(t.position[1])))
	for problem in SwimCheck.problems(layout, rules):
		print("Problème : ", problem)
	var picks := SwimCheck.propose(layout, rules, radius, bite, avoid)
	for i in mini(count, picks.size()):
		print("{\"centre\": [%.1f, %.1f], \"rayon\": %.1f}  (à %.1f m du récit)" % [picks[i].x,
			picks[i].y, radius, picks[i].z])
	print("%d places possibles" % picks.size())
	quit()
