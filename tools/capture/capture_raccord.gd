extends SceneTree
## Le raccord de l'arche à l'arène (prologue_08) : la caméra du jeu, image par image, de la
## dernière réplique avant le combat à la première image du combat. Résultat :
## build/captures/raccord_<n>_<état>.png.
## Le drapeau « aide.combat » évite le panneau « Comment se battre » du tout premier combat.
## Usage : godot --path . --rendering-driver opengl3 --fixed-fps 30 -s tools/capture/capture_raccord.gd

## Images entre deux captures (0,5 s de jeu à 30 images/s).
const EVERY: int = 15

var _n: int = 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	root.get_node("Graphics").apply("haut")
	var state: RefCounted = load("res://core/state/game_state.gd").new()
	state.place = "jardins_fleuve"
	state.position = Vector3(0.0, 0.0, 10.0)
	state.flags = {"eclairage": "nuit", "prologue.en_cours": true, "aide.combat": true}
	load("res://core/party/hero_names.gd").set("flags", state.flags)
	var place: Node = load("res://game/world/place.gd").create(state)
	root.add_child(place)
	root.get_node("Graphics").apply_to_scene(place)
	var story: Node
	var lines := 0
	for i in 900:
		await process_frame
		story = place.story
		if story.panel.visible and story.panel.is_waiting():
			if lines == 1:
				break
			story.panel.tap()
			await process_frame
			lines += 1
		elif story.panel.visible:
			story.panel.tap()
	# La réplique est lue 1,5 s : les soldats sont partis en course dès son début.
	for i in 3:
		await _shot("replique")
		for j in EVERY:
			await process_frame
	story.panel.tap()
	var field: Node = place.get_node("Rencontres")
	while not field.busy:
		await _shot("course")
		for j in EVERY:
			await process_frame
	for i in 3:
		await _shot("combat")
		for j in EVERY:
			await process_frame
	quit()


func _shot(what: String) -> void:
	await RenderingServer.frame_post_draw
	_n += 1
	var path := "res://build/captures/raccord_%02d_%s.png" % [_n, what]
	root.get_viewport().get_texture().get_image().save_png(path)
	print("Capture : ", path)
