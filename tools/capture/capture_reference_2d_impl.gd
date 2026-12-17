extends RefCounted
## Même combat, mêmes peintures et mêmes règles : disposition historique puis référence.

const OUT: String = "res://build/captures/reference_2d"
const CASES: Array[Dictionary] = [
	{"id": "avant", "reference": false},
	{"id": "apres", "reference": true},
	{"id": "riposte", "reference": true, "ennemi": true},
	{"id": "parade", "reference": true, "ennemi": true, "parade": true},
	{"id": "rapide", "reference": true, "vitesse": 2.0},
	{"id": "nuit", "reference": true, "ennemi": true},
	{"id": "groupe", "reference": true, "ennemi": true},
]
var _tree: SceneTree
var _control: bool = false
var _results: Array[Dictionary] = []
var _pose_results: Array[Dictionary] = []
var _clock: float = 0.0


func run(tree: SceneTree) -> void:
	_tree = tree
	_control = "--controle" in OS.get_cmdline_user_args()
	_tree.root.size = Vector2i(1280, 720)  # même paysage dans le pilote headless et sous Xvfb
	await _frames(2)
	DirAccess.make_dir_recursive_absolute(OUT)
	_tree.process_frame.connect(func() -> void: _clock += _tree.root.get_process_delta_time())
	I18n.set_language("fr")
	HeroNames.flags = {}
	for item in CASES:
		await _case(item)
	var file := FileAccess.open(OUT + "/reference.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(_results, "\t"))
	file.close()
	file = FileAccess.open(OUT + "/poses.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(_pose_results, "\t"))
	file.close()
	var ok := _results.size() == CASES.size() and _results.all(
		func(r: Dictionary) -> bool: return bool(r.ok))
	print("REFERENCE 2D : ", _results.size(), " cas ; réussi=", ok)
	_tree.quit(0 if ok else 1)


func _case(item: Dictionary) -> void:
	var scene := Node.new()
	_tree.root.add_child(scene)
	var background := CanvasLayer.new()
	background.layer = -1
	scene.add_child(background)
	var painting := TextureRect.new()
	painting.texture = load("res://assets/deux_d/combat/cour_armes.webp")
	painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.size = _tree.root.get_visible_rect().size
	background.add_child(painting)
	Ambience2D.attach_backdrop(painting, "cour_armes")
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	if item.id != "groupe":
		battle.fighters.assign([hero, guard])
	battle.start()
	var stage := BattleStage2D.new()
	stage.reference_lance = bool(item.reference)
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	stage.speed = float(item.get("vitesse", 1.0))
	stage.light = Color(1.0, 0.94, 0.85)
	if item.id == "nuit":
		var shade := PlaceLight2D.tint({}, "cour_armes", "", "nuit", "nuit")
		painting.modulate = shade
		stage.light = shade * PlaceLight2D.body_balance(shade) * EncounterField2D.ambient(
			{"couches": [{"image": "res://assets/deux_d/combat/cour_armes.webp"}]})
	scene.add_child(stage)
	stage.build(battle)
	var layer := CanvasLayer.new()
	layer.layer = 2
	scene.add_child(layer)
	var hud := BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	hud.actions.hide()
	var caption := Label.new()
	caption.text = str(item.id).to_upper()
	caption.add_theme_font_size_override("font_size", 28)
	caption.position = Vector2(18, 60)
	layer.add_child(caption)
	var actor := guard.uid if item.get("ennemi", false) else hero.uid
	var target := hero.uid if actor == guard.uid else guard.uid
	battle.current = battle.find(actor)
	var id := battle.current.strike_technique()
	var action := BattleAction.make("technique", actor, id, [target] as Array[String])
	var intent := BattleDefense.preview(battle, action)
	var d := BattleDirector.new(stage, battle)
	d.cam.reduced_motion = true
	if actor == hero.uid or item.id == "groupe":
		hud.ask(hero)
	await _frames(18)
	await _photo(str(item.id), "garde")
	if item.id == "apres" and not _control:
		await _menu_photos(hud, hero)
	var menu := _menu_measure(hud, stage)
	hud.actions.hide()
	if item.id in ["apres", "nuit"] and (not _control or "--catalogue" in OS.get_cmdline_user_args()):
		await _guard_poses(stage, caption, "nuit" if item.id == "nuit" else "jour", hud)
	var home := stage.figure(actor).transform
	var due := [-1.0]
	var contacts: Array[Dictionary] = []
	d.impact_ahead.connect(func(_a: String, _targets: Array, seconds: float) -> void:
		due[0] = _clock + seconds)
	d.impact_reached.connect(func(_a: String, _targets: Array, _k: int, _at: int) -> void:
		contacts.append({"t": _clock, "derive_m": stage.figure(actor).position.distance_to(home.origin)}))
	var done := [false]
	_play(d, intent, actor, target, action, hud, bool(item.get("parade", false)), done)
	var photo := false
	while not done[0]:
		await _tree.process_frame
		if not photo and not contacts.is_empty():
			photo = true
			await _photo(str(item.id), "impact")
	await _photo(str(item.id), "retour")
	var ok := not contacts.is_empty()
	if ok and item.reference:
		ok = float(contacts[0].derive_m) < 0.01 and absf(float(contacts[0].t) - due[0]) < 0.1
	_results.append({"cas": item.id, "ok": ok, "contacts": contacts, "annonce": due[0],
		"rendu": not _control, "menu": menu})
	await _frames(18)
	scene.queue_free()
	await _frames(2)


func _play(d: BattleDirector, intent: Dictionary, actor: String, target: String,
		action: BattleAction, hud: BattleHud, parry: bool, done: Array) -> void:
	await d.play(intent, [] as Array[Dictionary], func() -> void:
		var events := d.battle.perform(action, "parade" if parry else "")
		for e: Dictionary in events:
			if e.type == "degats":
				if not parry:
					d.stage.play_hit(target, bool(e.get("critique", false)), actor)
				hud.float_text(target, str(e.montant), "degats")
		if parry:
			DefenseTurn.animate(d.stage, "parade", target)
			hud.float_text(target, I18n.t("PARÉ"), "mot")
		hud.refresh())
	done[0] = true


func _frames(count: int) -> void:
	for i in count:
		await _tree.process_frame


func _photo(id: String, phase: String) -> void:
	if not _control:
		await RenderingServer.frame_post_draw
		_tree.root.get_texture().get_image().save_png(OUT + "/" + id + "_" + phase + ".png")


func _menu_measure(hud: BattleHud, stage: BattleStage2D) -> Dictionary:
	if not hud.actions.visible:
		return {}
	var rect := hud.actions.get_global_rect()
	var bodies: Array[Dictionary] = []
	for c in hud.battle.fighters:
		var figure := stage.figure(c.uid)
		if figure != null and figure.visible and c.active:
			var body := figure.get_node_or_null("Peint") as Sprite3D
			var painted := Painted2D.screen_rect(body, stage.camera)
			bodies.append({"uid": c.uid, "x": painted.position.x, "droite": painted.end.x})
	return {"ancrage": hud.actions.anchor_right, "x": rect.position.x,
		"droite": rect.end.x, "ecran": hud.size.x, "corps": bodies}


## Les douze cases dans le vrai décor, puis sous la teinte nocturne du jeu.
func _guard_poses(stage: BattleStage2D, caption: Label, moment: String, hud: BattleHud) -> void:
	var body := SpearDuel2D.sprite(stage, "garde_essomba#1")
	var sheet: Dictionary = body.get_meta("planche_combat")
	var original := caption.text
	var figure := stage.figure("garde_essomba#1")
	var home := figure.transform
	var hero := stage.figure("kame")
	var hero_visible := hero.visible
	var hud_visible := hud.visible
	var fov := stage.camera.fov
	var offset := stage.camera.h_offset
	stage.camera.fov = stage.camera_fov
	stage.camera.h_offset = 0.0
	figure.position.x = stage.shift_x
	hero.hide()
	hud.hide()
	for row in ["gauche", "droite"]:
		CombatPoses2D.wear(body, sheet, row)
		for pose in CombatPoses2D.POSES:
			caption.text = "GARDE — %s / %s / %s" % [moment, row, pose]
			CombatPoses2D.show(body, pose)
			await _frames(6)
			var rect := _painted_bounds(stage, body)
			var view := _tree.root.get_visible_rect()
			_pose_results.append({"moment": moment, "cote": row, "pose": pose,
				"rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y],
				"ecran": [view.size.x, view.size.y]})
			await _photo("poses_%s_%s" % [moment, row], pose)
	CombatPoses2D.wear(body, sheet, "gauche")
	figure.transform = home
	stage.camera.fov = fov
	stage.camera.h_offset = offset
	hero.visible = hero_visible
	hud.visible = hud_visible
	caption.text = original
	await _frames(6)


## Rectangle projeté de la peinture utile, lance comprise ; pas celui de sa case transparente.
func _painted_bounds(stage: BattleStage2D, body: Sprite3D) -> Rect2:
	return Painted2D.screen_rect(body, stage.camera)


## Menus réels en français, au focus manette, puis en anglais ; aucune fenêtre locale.
func _menu_photos(hud: BattleHud, hero: Combatant) -> void:
	Manette.force_device(PadDevice.PAD)
	Manette.navigator.refresh()
	var secondary := hud.actions.command_buttons()[1] as Control
	Manette.navigator._set_focus(secondary)
	await _frames(8)
	await _photo("menu", "manette")
	Manette.force_device(PadDevice.TOUCH)
	I18n.set_language("en")
	hud.actions.set_defend_label(I18n.t("DÉFENDRE"))
	var translated := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	hud.actions.show_commands(BattleMenu.new(translated).commands(translated.find("kame")))
	await _frames(12)
	await _photo("menu", "anglais")
	I18n.set_language("fr")
	hud.actions.set_defend_label(I18n.t("DÉFENDRE"))
	hud.ask(hero)
	await _frames(12)
