extends SceneTree
## QA : visite chaque lieu 3D (ou ceux de --lieux=a,b) et prend une capture de l'arrivée.
## `godot --path . --resolution 1170x540 -s tools/qa/qa3d_lieux.gd -- [--lieux=a,b] [--depart=chapitre1] [--sortie=res://build/qa3d/lieux]`


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var out := "res://build/qa3d/lieux"
	var start := "chapitre1"
	var only: Array = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortie="): out = arg.get_slice("=", 1)
		elif arg.begins_with("--depart="): start = arg.get_slice("=", 1)
		elif arg.begins_with("--lieux="): only = Array(arg.get_slice("=", 1).split(","))
	var dir := ProjectSettings.globalize_path(out)
	DirAccess.make_dir_recursive_absolute(dir)
	var ids: Array = only
	if ids.is_empty():
		for f in DirAccess.get_files_at("res://data/lieux"):
			if f.ends_with(".json"): ids.append(f.get_basename())
		ids.sort()
	var log: Array[String] = []
	for id in ids:
		var state = (load("res://game/boot/boot.gd") as GDScript).debug_state(start)
		state.place = id
		state.moment = ""
		(load("res://core/cinematic/chapter_cards.gd") as GDScript).mark_seen(state.flags)
		var room = (load("res://core/world/room_layout.gd") as GDScript).load_place(id, "")
		state.position = room.spawn
		var place = (load("res://game/world/place.gd") as GDScript).create(state)
		if place == null:
			log.append("%s : lieu inconnu" % id)
			continue
		root.add_child(place)
		root.get_node("Graphics").apply_to_scene(place)
		for i in 150: await process_frame
		if place.story != null and place.story.motion != null:
			place.story.motion.skip()
			for i in 30: await process_frame
		root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, id])
		log.append("%s : ok" % id)
		place.queue_free()
		for i in 5: await process_frame
	var f := FileAccess.open(dir + "/journal.txt", FileAccess.WRITE)
	f.store_string("\n".join(log))
	print("Visite terminée : ", ids.size(), " lieux")
	quit(0)
