extends RefCounted
## Même duel avant/après, trois techniques sur le même corps puis vraie riposte et parade.
const OUT := "res://build/captures/duel_peint"
var _tree: SceneTree
var _control: bool
var _clock := 0.0
var _rows: Array[Dictionary] = []
var _shots: Array[String] = []

func run(tree: SceneTree) -> void:
	_tree = tree
	_control = "--controle" in OS.get_cmdline_user_args()
	tree.root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(OUT)
	tree.process_frame.connect(func() -> void: _clock += tree.root.get_process_delta_time())
	I18n.set_language("fr")
	HeroNames.flags = {}
	for spec in [{"id": "avant", "nouveau": false}, {"id": "apres", "nouveau": true},
			{"id": "rapide", "nouveau": true, "vitesse": 2.0},
			{"id": "nuit", "nouveau": true}]:
		await _duel(spec)
	var data := {"rendu": not _control, "duree_s": _clock, "actions": _rows,
		"images": _shots, "entrainement": "Plancher de survie à 1 PV pour enchaîner les trois techniques ; dégâts réels, aucun soin entre les actions."}
	var file := FileAccess.open(OUT + "/duel.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	print("DUEL PEINT : ", _rows.size(), " actions, ", _shots.size(), " images")
	tree.quit()

func _duel(spec: Dictionary) -> void:
	var scene := Node.new()
	_tree.root.add_child(scene)
	var background := CanvasLayer.new()
	background.layer = -1
	scene.add_child(background)
	var painting := TextureRect.new()
	painting.texture = load("res://assets/deux_d/combat/cour_armes.webp")
	painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.size = Vector2(1280, 720)
	background.add_child(painting)
	Ambience2D.attach_backdrop(painting, "cour_armes")
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	battle.fighters.assign([hero, guard])
	hero.min_hp = 1
	guard.min_hp = 1
	battle.start()
	var stage := BattleStage2D.new()
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	stage.speed = float(spec.get("vitesse", 1.0))
	stage.light = Color(1.0, 0.94, 0.85)
	if spec.id == "nuit":
		var tint := PlaceLight2D.tint({}, "cour_armes", "", "nuit", "nuit")
		painting.modulate = tint
		stage.light = tint * PlaceLight2D.body_balance(tint) * EncounterField2D.ambient(
			{"couches": [{"image": "res://assets/deux_d/combat/cour_armes.webp"}]})
	scene.add_child(stage)
	stage.build(battle)
	var body := SpearDuel2D.sprite(stage, "kame")
	body.set_meta("sans_techniques_lance", not bool(spec.nouveau))
	var layer := CanvasLayer.new()
	layer.layer = 2
	scene.add_child(layer)
	var hud := BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	var caption := Label.new()
	caption.add_theme_font_size_override("font_size", 26)
	caption.position = Vector2(18, 60)
	layer.add_child(caption)
	var d := BattleDirector.new(stage, battle)
	d.cam.reduced_motion = true
	battle.current = hero
	hud.ask(hero)
	await _frames(18)
	await _shot(str(spec.id) + "_menu")
	hud.actions.hide()
	for id in ["frapper_lance", "percee", "balayage"]:
		caption.text = str(spec.id).to_upper() + " — " + str(battle.catalog.techniques[id].nom)
		await _action(spec, d, hud, hero.uid, guard.uid, id, false)
	if spec.id == "apres":
		caption.text = "RIPOSTE DU GARDE"
		await _action(spec, d, hud, guard.uid, hero.uid, "frapper_garde", false)
		caption.text = "PARADE DE KAMÉ"
		await _action(spec, d, hud, guard.uid, hero.uid, "frapper_garde", true)
	scene.queue_free()
	await _frames(2)

func _action(spec: Dictionary, d: BattleDirector, hud: BattleHud, actor: String,
		target: String, technique: String, parry: bool) -> void:
	d.battle.current = d.battle.find(actor)
	var action := BattleAction.make("technique", actor, technique, [target] as Array[String])
	var intent := BattleDefense.preview(d.battle, action)
	var body := SpearDuel2D.sprite(d.stage, actor)
	var home := d.stage.figure(actor).transform
	var name := "%s_%s%s" % [spec.id, technique, "_parade" if parry else ""]
	var started := _clock
	var row := {"cas": spec.id, "technique": technique, "acteur": actor, "parade": parry,
		"corps_id": body.get_instance_id(), "debut_s": started, "contacts": [],
		"consequences": [], "degats": [], "vitesse": d.speed}
	var callback := func(_a: String, _targets: Array, _k: int, _at: int) -> void:
		var pose := str(body.get_meta("frappe_peinte", "frappe"))
		var a := SpearDuel2D.point(d.stage, actor, "main", pose)
		var b := SpearDuel2D.point(d.stage, actor, "pointe", pose)
		var x := SpearDuel2D.point(d.stage, target, "cible").x
		row.contacts.append({"t": _clock, "pose": pose, "case": body.frame,
			"derive_m": d.stage.figure(actor).position.distance_to(home.origin),
			"portee": x >= minf(a.x, b.x) and x <= maxf(a.x, b.x),
			"hauteur_m": SpearDuel2D.contact(d, actor, target).y})
	d.impact_reached.connect(callback)
	var done := [false]
	_play(d, hud, intent, action, actor, target, parry, row, done)
	var windup := false
	var contact := false
	var recovery := false
	while not done[0]:
		await _tree.process_frame
		if not windup and _clock - started >= 0.3 / d.speed:
			windup = true
			await _shot(name + "_elan")
		if not contact and not row.contacts.is_empty():
			contact = true
			await _shot(name + "_contact")
		if not recovery and not row.contacts.is_empty() \
				and _clock - float(row.contacts[0].t) > 0.22 / d.speed:
			recovery = true
			await _shot(name + "_rearme")
	d.impact_reached.disconnect(callback)
	row["fin_s"] = _clock
	row["case_finale"] = body.frame
	row["pv_cible"] = d.battle.find(target).hp
	_rows.append(row)
	await _shot(name + "_garde")
	await _frames(12)

func _play(d: BattleDirector, hud: BattleHud, intent: Dictionary, action: BattleAction,
		actor: String, target: String, parry: bool, row: Dictionary, done: Array) -> void:
	await d.play(intent, [] as Array[Dictionary], func() -> void:
		var events := d.battle.perform(action, "parade" if parry else "")
		for event: Dictionary in events:
			row.consequences.append(str(event.type))
			if event.type == "degats":
				row.degats.append(int(event.montant))
				if not parry:
					d.stage.play_hit(target, bool(event.get("critique", false)), actor)
				hud.float_text(target, str(event.montant), "degats")
		if parry:
			DefenseTurn.animate(d.stage, "parade", target)
			hud.float_text(target, I18n.t("PARÉ"), "mot")
		hud.refresh())
	done[0] = true

func _frames(count: int) -> void:
	for i in count:
		await _tree.process_frame

func _shot(name: String) -> void:
	if _control:
		return
	await RenderingServer.frame_post_draw
	_tree.root.get_texture().get_image().save_png(OUT + "/" + name + ".png")
	_shots.append(name)
