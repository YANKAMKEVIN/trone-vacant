extends SceneTree
## Points de passage du bot qui suivent une voie d'un lieu tracé (`docs/tech/traces.md`) : un
## point tous les [pas] mètres le long de la courbe, entre deux distances depuis son départ.
## Les segments entre deux points restent dans le praticable (vérifié par test_traces).
## Usage : godot --headless --path . -s tools/traces/chemin_bot.gd -- <lieu> <voie> [pas=3] [de=0] [a=fin]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Usage : -- <lieu> <voie> [pas] [de] [a]")
		quit(1)
		return
	var layout := RoomLayout.load_place(args[0])
	var v := layout.trail.voie(args[1]) if layout.trail != null else {}
	if v.is_empty():
		printerr("Voie inconnue : %s / %s" % [args[0], args[1]])
		quit(1)
		return
	var step := float(args[2]) if args.size() > 2 else 3.0
	var from := float(args[3]) if args.size() > 3 else 0.0
	var samples: PackedVector3Array = v.samples
	var lengths: PackedFloat32Array = v.lengths
	var to := float(args[4]) if args.size() > 4 else lengths[-1]
	var out: Array = []
	var next := from
	for i in samples.size():
		if lengths[i] >= next - 0.001 and lengths[i] <= to + 0.001:
			out.append([snappedf(samples[i].x, 0.1), snappedf(samples[i].z, 0.1)])
			next = lengths[i] + step
	print(JSON.stringify(out))
	quit()
