extends SceneTree
## Vérifie le tracé d'un lieu (`docs/tech/traces.md`) et affiche ses problèmes, avec la hauteur de
## chaque voie au bord des clairières qu'elle traverse. Usage :
## godot --headless --path . -s tools/traces/verifier.gd -- <lieu>

func _init() -> void:
	var id := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	var layout := RoomLayout.load_place(id)
	if layout.trail == null:
		printerr("%s n'a pas de tracé" % id)
		quit(1)
		return
	var problems := layout.validate()
	problems.append_array(Finds.validate(layout.data))
	for v in layout.trail.voies:
		var samples: PackedVector3Array = v.samples
		for c in layout.trail.clairieres:
			for i in range(1, samples.size()):
				var a := Vector2(samples[i - 1].x, samples[i - 1].z).distance_to(c.centre) <= float(c.rayon)
				var b := Vector2(samples[i].x, samples[i].z).distance_to(c.centre) <= float(c.rayon)
				if a != b:
					print("%s %s %s : voie à %.2f m, palier à %.2f m" % [v.id, "entre dans" if b else "sort de",
						c.id, samples[i].y, c.y])
	print("Problèmes : %d" % problems.size())
	for p in problems:
		print("  ", p)
	quit(1 if not problems.is_empty() else 0)
