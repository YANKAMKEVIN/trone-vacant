extends SceneTree
## Propose des places pour de grands objets (arbres) autour du tracé d'un lieu
## (`docs/tech/traces.md`) : points semés à une distance du bord comprise entre [min] et [max],
## une graine par case de [pas] mètres. Le résultat (x, z, yaw) se recopie dans `props`, à la
## main : la direction artistique choisit, l'outil évite le praticable.
## Usage : godot --headless --path . -s tools/traces/semis.gd -- <lieu> <min> <max> <pas> [graine=1]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 4:
		printerr("Usage : -- <lieu> <min> <max> <pas> [graine]")
		quit(1)
		return
	var layout := RoomLayout.load_place(args[0])
	var seed := int(args[4]) if args.size() > 4 else 1
	var points := layout.field().scatter(Vector2(float(args[1]), float(args[2])), float(args[3]), seed)
	var half := Vector2(layout.size.x, layout.size.z) / 2.0
	var out: Array = []
	for p in points:
		if absf(p.x) <= half.x and absf(p.z) <= half.y:
			out.append([snappedf(p.x, 0.1), snappedf(p.z, 0.1), roundi(rad_to_deg(p.y))])
	print(JSON.stringify(out))
	quit()
