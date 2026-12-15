extends RefCounted
## QA : joue un combat 2D comme une personne (menu à la manette, défenses au TOUCHER réel sur les
## boutons PARADE / ESQUIVE) et consigne chaque défense : décalage visé, résultat, écart mesuré.
## `godot --path . --resolution 1170x540 -s tools/qa/qa_combat_2d.gd -- --depart=chapitre2 --lieu=sentier_brumes --combat=ch2_loups [--offsets=-120,-60,0,60] [--genre=parade|esquive] [--sortie=res://build/qa/x]`

class QaBot extends PadCombatBot:
	var offsets: Array = [0]
	var kind: String = "parade"
	var shots_dir: String = ""
	var count: int = 0
	var _acted: bool = false
	var _shot_before: bool = false
	var log_lines: Array[String] = []

	func _physics_process(delta: float) -> void:
		if scene == null or not is_instance_valid(scene):
			return
		var d := scene.defense_view
		if d.is_open():
			var now := Time.get_ticks_usec()
			var off_us := int(float(offsets[count % offsets.size()]) * 1000.0)
			if not _shot_before and now >= d._impact_us - 250_000:
				_shot_before = true
				_shot("defense_%02d_avant" % count)
			if not _acted and now >= d._impact_us + off_us:
				_acted = true
				_touch(d)
			return
		if _acted or _shot_before:
			_acted = false
			_shot_before = false
			count += 1
		super._physics_process(delta)

	func _touch(d: DefenseWindow) -> void:
		var at: Vector2 = d._parry_center() if kind == "parade" else d._dodge_center()
		var tr: Transform2D = (Engine.get_main_loop() as SceneTree).root.get_final_transform()
		var win: Vector2 = tr * at
		for pressed in [true, false]:
			var ev := InputEventScreenTouch.new()
			ev.index = 0
			ev.position = win
			ev.pressed = pressed
			Input.parse_input_event(ev)

	func _shot(name_: String) -> void:
		if shots_dir.is_empty():
			return
		var img: Image = (Engine.get_main_loop() as SceneTree).root.get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [shots_dir, name_])



func run(tree: SceneTree) -> void:
	var start := "chapitre2"
	var place_id := ""
	var fight := ""
	var offsets: Array = [0]
	var kind := "parade"
	var out := "res://build/qa/combat"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--depart="): start = arg.get_slice("=", 1)
		elif arg.begins_with("--lieu="): place_id = arg.get_slice("=", 1)
		elif arg.begins_with("--combat="): fight = arg.get_slice("=", 1)
		elif arg.begins_with("--genre="): kind = arg.get_slice("=", 1)
		elif arg.begins_with("--sortie="): out = arg.get_slice("=", 1)
		elif arg.begins_with("--offsets="):
			offsets = []
			for s in arg.get_slice("=", 1).split(","): offsets.append(float(s))
	var dir := ProjectSettings.globalize_path(out)
	DirAccess.make_dir_recursive_absolute(dir)
	var state: GameState = Boot.debug_state(start)
	if not place_id.is_empty():
		state.place = place_id
		state.position = Vector3.ZERO
	var place := Place2D.create(state)
	tree.root.add_child(place)
	for i in 60: await tree.process_frame
	if place.story.motion != null:
		place.story.motion.skip()
	for i in 30: await tree.process_frame
	var field := place.get_node("Rencontres") as EncounterField2D
	place.story.layer.visible = false
	var g := field.group(fight)
	if g.is_empty():
		g = {"id": fight, "rencontre": fight}
	field.engage(g, "normal")
	for i in 90: await tree.process_frame
	var bs := field.battle_scene
	var bot := QaBot.new()
	bot.scene = bs
	bot.offsets = offsets
	bot.kind = kind
	bot.shots_dir = dir
	bs.defense_view.judged.connect(func(r: Dictionary) -> void:
		var line := "defense %d offset_vise=%s genre=%s toucher=%s resultat=%s ecart_ms=%d" % [bot.count,
			offsets[bot.count % offsets.size()], kind, r["toucher"], r["resultat"], int(float(r["ecart_s"]) * 1000.0)]
		print(line)
		bot._shot("defense_%02d_apres" % bot.count))
	bs.add_child(bot)
	var t := 0.0
	while is_instance_valid(field) and field.busy and t < 240.0:
		await tree.create_timer(0.5).timeout
		t += 0.5
	print("Fin du combat, ", t, " s ; ", bot.summary())
	tree.quit(0)
