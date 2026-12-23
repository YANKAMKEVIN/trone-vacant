extends RefCounted
## (Chargé par capture_recit.gd une fois les autoloads en place.)

const LIMIT: int = 16
var tree: SceneTree
var label: String = ""
var shot: int = 0


func run(tree_: SceneTree) -> void:
	tree = tree_
	var args := OS.get_cmdline_user_args()
	label = args[0]
	tree.root.get_node("Graphics").apply("haut")
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var state := Boot.debug_state("chapitre5_region")
	state.position = Vector3(float(args[1]), 0.0, float(args[2]))
	for pair in args.slice(4):
		var key := pair.get_slice("=", 0)
		var value := pair.get_slice("=", 1)
		if key == "lieu":
			state.place = value
		elif key == "moment":
			state.moment = value
		else:
			state.flags[key] = value if not value.is_valid_int() and value != "true" else (true if value == "true" else value.to_int())
	HeroNames.flags = state.flags
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	place.shots_enabled = not args[3].begins_with("combat:")
	tree.root.add_child(place)
	tree.root.get_node("Graphics").apply_to_scene(place)
	await _frames(20)
	if args[3].begins_with("combat:"):
		await _fight(place, args[3].get_slice(":", 1))
	else:
		await _scene(place, args[3])
	tree.quit()


func _scene(place: Place, id: String) -> void:
	place.story.play(id)
	while place.story.is_playing() and shot < LIMIT:
		await _frames(20)
		_save()
		if place.story.choices.visible:
			place.story.choices.chosen.emit(0)
		elif place.story.panel.visible:
			for i in 2:
				place.story.panel.advanced.emit()
		await _frames(4)


func _fight(place: Place, group: String) -> void:
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	field.bot_defense = "parade"
	var found := field.group(group)
	await _frames(20)
	_save()
	field.engage(found, "normal")
	field.battle_scene.stage.speed = 1.6
	while field.battle_scene != null and shot < LIMIT:
		await _frames(14)
		_save()


func _frames(count: int) -> void:
	for i in count:
		await tree.process_frame


func _save() -> void:
	tree.root.get_texture().get_image().save_png("res://build/captures/recit_%s_%02d.png" % [label, shot])
	shot += 1
