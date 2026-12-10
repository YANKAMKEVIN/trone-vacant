extends SceneTree
## Captures du foyer, de la forge et de la récolte pour relecture (PR), à la taille d'écran du
## S24 (2340 × 1080) : le point PRENDRE dans la Forêt des brumes, l'écran du foyer au Refuge des
## Maîtres, la forge (banc d'essai), l'onglet Récolte du Sac. Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_foyer.gd -- [--graphismes=haut]
## Emplacement de sauvegarde « capture » : rien du joueur n'est touché.

var boot: Node
var saves: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	root.get_node("Settings").open("user://reglages_capture.json")
	saves = root.get_node("Saves")
	saves.open("capture")
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	# 1. La forêt des brumes, la nuit : un point d'herbes qui scintille, le bouton PRENDRE.
	await _enter(_state("foret_brumes", Vector3(-4.6, 0, 13.8), 2.4), tier)
	await _wait(1.0)
	_save("recolte_foret")
	boot.place.story.act()
	await _wait(0.8)
	_save("recolte_prise")
	# 2. Le foyer du Refuge des Maîtres.
	var refuge := _state("refuge_maitres", Vector3(0, 0, 1.4), 0.0)
	refuge.flags.merge({"recit.ch1_02_foyer": true, "recit.ch1_03_lance": true, "ch1.etape": "cour"})
	await _enter(refuge, tier)
	await _wait(0.8)
	boot.place.story.act()
	await _until(func() -> bool: return boot.place.camp.is_open())
	await _wait(0.4)
	_save("foyer")
	var foyer = boot.place.camp.screen
	foyer.recipe_buttons["baume"].pressed.emit()
	await _wait(0.3)
	_save("foyer_fabrique")
	# 3. La forge (banc d'essai, rang 1).
	var bench := _state("banc_foyer", Vector3(4.6, 0, -0.6), 0.0)
	bench.party.add_item("minerai_fer", 3)
	await _enter(bench, tier)
	await _wait(0.6)
	boot.place.story.act()
	await _until(func() -> bool: return boot.place.camp.is_open())
	await _wait(0.4)
	_save("forge")
	var forge = boot.place.camp.screen
	forge.forge_buttons["kame:lance"].pressed.emit()
	await _wait(0.3)
	_save("forge_rang1")
	forge.leave_button.pressed.emit()
	await _until(func() -> bool: return not boot.place.story.is_playing())
	# 4. Le Sac, onglet Récolte.
	boot.menu_layer.open()
	await _until(func() -> bool: return boot.menu_layer.menu.shown)
	boot.menu_layer.menu.open_entry("sac")
	await _until(func() -> bool: return boot.menu_layer.menu.screen != null and not boot.menu_layer.menu.busy)
	boot.menu_layer.menu.screen.show_tab("materiaux")
	await _wait(0.4)
	_save("sac_recolte")
	boot.menu_layer.menu.screen.show_tab("combat")
	await _wait(0.3)
	_save("sac_torche")
	quit(0)


## Partie du banc d'essai posée dans [param place_id], Kamé à [param at], tourné de [param yaw].
func _state(place_id: String, at: Vector3, yaw: float) -> GameState:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_foyer.json"))
	state.place = place_id
	state.position = at
	state.yaw = yaw
	state.party.add_item("herbes_altitude", 2)
	state.party.add_item("torche_resine", 2)
	state.flags["ch1.etape"] = "cour"
	return state


func _enter(state: GameState, tier: String) -> void:
	if boot == null:
		boot = load("res://game/boot/boot.tscn").instantiate()
		boot.slot_override = "capture"
		root.add_child(boot)
		root.get_node("Graphics").apply(tier)
		await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	saves.reset(state)
	boot.start_place()
	await _until(func() -> bool: return boot.place != null and boot.menu_layer != null and boot.warmup == null)
	root.get_node("Graphics").apply(tier)


func _until(done: Callable) -> void:
	while not done.call():
		await process_frame
	for i in 3:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _save(name: String) -> void:
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
