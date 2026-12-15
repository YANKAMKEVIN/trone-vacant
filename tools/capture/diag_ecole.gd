extends SceneTree
## Diagnostic temporaire : quelle pièce de l'École fige le rendu logiciel de la CI ?

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var variant := OS.get_cmdline_user_args()[0]
	# Comme la planche : trois autres lieux ouverts et libérés avant l'École.
	for before: Array in [["grande_cour", "fete"], ["couloir_servantes", "nuit"], ["grande_cour", "aube"]]:
		var earlier := GameState.new()
		earlier.place = before[0]
		earlier.flags = {"eclairage": before[1], "prologue.fini": true}
		var other: Node = load("res://game/world/place.gd").create(earlier)
		root.add_child(other)
		for i in 20:
			await process_frame
		other.queue_free()
		await process_frame
		print("DIAG %s : %s fait" % [variant, before[0]])
	var state := GameState.new()
	state.place = "ecole_monts"
	state.moment = "jour"
	state.flags = {"eclairage": "", "prologue.fini": true}
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	var removed := 0
	if variant != "tout":
		for node: Node in place.find_children("*", "", true, false):
			var name := String(node.name)
			var lightmap := variant == "sans_lumiere_cuite" and node is LightmapGI
			var piece := variant.begins_with("sans_") and name.begins_with(variant.trim_prefix("sans_"))
			if lightmap or piece:
				node.get_parent().remove_child(node)
				node.queue_free()
				removed += 1
	print("DIAG %s : lieu posé, %d nœuds retirés" % [variant, removed])
	for i in 3:
		var from := Time.get_ticks_msec()
		await process_frame
		print("DIAG %s : image %d en %d ms" % [variant, i, Time.get_ticks_msec() - from])
	print("DIAG %s : OK" % variant)
	quit()
