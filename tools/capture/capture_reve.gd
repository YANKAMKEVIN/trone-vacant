extends SceneTree
## Le rêve qui ouvre le chapitre 3 (calque StoryDream, lucioles) et celui du fragment 1 (voix de
## Nalé), interface comprise. Résultat : build/captures/ch3_reve_<n>.png.
## Usage : xvfb-run godot --path . --rendering-driver opengl3 -s tools/capture/capture_reve.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var shots := [
		{"lieu": "cour_novices", "position": Vector3(-7, 0, 0), "moment": "matin",
			"flags": {"ch3.etape": "reve"}},
		{"lieu": "gorge_echos", "position": Vector3(0.5, 0, -21.5), "moment": "jour",
			"flags": {"ch3.etape": "gorge", "recit.ch3_04_gorge": true}},
	]
	for i in shots.size():
		var shot: Dictionary = shots[i]
		var state := GameState.new()
		state.place = shot.lieu
		state.position = shot.position
		state.moment = shot.moment
		state.flags = {"prologue.fini": true, "chapitre1.fini": true, "heros": "sika"}
		state.flags.merge(shot.flags, true)
		var place: Node = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		var field = place.get_node_or_null("Rencontres")
		if field != null:
			field.autoplay = true
		Engine.time_scale = 6.0
		var guard := 0
		while not place.story.dream.visible and guard < 6000:
			guard += 1
			if field != null and field.busy:
				await process_frame
				continue
			if place.story.panel.visible:
				place.story.panel.tap()
				place.story.panel.tap()
			await process_frame
		Engine.time_scale = 1.0
		# Fondu d'entrée fini, première ligne écrite.
		await create_timer(2.2).timeout
		var path := "res://build/captures/ch3_reve_%d.png" % (i + 1)
		root.get_viewport().get_texture().get_image().save_png(path)
		print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()
