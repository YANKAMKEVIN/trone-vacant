extends RefCounted
## Même duel avant/après, trois techniques sur le même corps puis vraie riposte et parade.
const OUT := "res://build/captures/duel_peint"
var _tree: SceneTree
var _control: bool
var _intermediates: bool
var _reactions: bool
var _suite: bool
var _reception_kame: bool
var _shot_frame := -1
var _shot_image: Image
var _clock := 0.0
var _rows: Array[Dictionary] = []
var _shots: Array[String] = []
var _issues: Dictionary = {}
var _cadres: Array[Dictionary] = []

func run(tree: SceneTree) -> void:
	_tree = tree
	_control = "--controle" in OS.get_cmdline_user_args()
	_reception_kame = "--reception-kame" in OS.get_cmdline_user_args()
	_suite = "--suite-garde" in OS.get_cmdline_user_args() or _reception_kame
	_reactions = "--reactions" in OS.get_cmdline_user_args() or _suite
	_intermediates = "--intermediaires" in OS.get_cmdline_user_args() or _reactions
	tree.root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(OUT)
	tree.process_frame.connect(func() -> void: _clock += tree.root.get_process_delta_time())
	I18n.set_language("fr")
	HeroNames.flags = {}
	var cases: Array[Dictionary] = [{"id": "avant", "nouveau": false}, {"id": "apres", "nouveau": true},
			{"id": "rapide", "nouveau": true, "vitesse": 2.0},
			{"id": "nuit", "nouveau": true}]
	if _reception_kame:
		cases.append({"id": "parade", "nouveau": true, "vitesse": 2.0})
	for spec in cases:
		await _duel(spec)
	var data := {"contacts_bas": true, "contacts_compacts": true, "rendu": not _control, "duree_s": _clock, "actions": _rows,
		"images": _shots, "comparaison_intermediaires": _intermediates, "comparaison_reactions": _reactions, "suite_garde": _suite, "reception_kame": _reception_kame, "issues": _issues, "cadres": _cadres, "entrainement": "Plancher à 1 PV pour comparer les techniques ; retiré avant le Balayage final du cas après. Aucun soin entre les actions."}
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
	painting.size = _tree.root.get_visible_rect().size
	background.add_child(painting)
	_cadres.append({"cas": spec.id, "fond": [painting.size.x, painting.size.y],
		"viewport_logique": [_tree.root.get_visible_rect().size.x, _tree.root.get_visible_rect().size.y]})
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
	body.set_meta("sans_reception_kame", _reception_kame and not bool(spec.nouveau))
	body.set_meta("sans_techniques_lance", not bool(spec.nouveau) and not _intermediates)
	body.set_meta("sans_intermediaires_lance", not bool(spec.nouveau) and _intermediates and not _reactions)
	var guard_body := SpearDuel2D.sprite(stage, guard.uid)
	guard_body.set_meta("sans_reactions_garde", _reactions and not _suite and not bool(spec.nouveau))
	guard_body.set_meta("sans_reprises_garde", _suite and not _reception_kame and not bool(spec.nouveau))
	guard_body.set_meta("sans_attaques_garde", _suite and not _reception_kame and not bool(spec.nouveau))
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
		if _suite and id == "percee":
			for guard_tech in ["frapper_garde", "taillade"]:
				var parry: bool = spec.id == "parade" if _reception_kame else spec.id in ["rapide", "nuit"]
				caption.text = str(spec.id).to_upper() + " — " + ("PARADE / " if parry else "RIPOSTE / ") + str(battle.catalog.techniques[guard_tech].nom)
				await _action(spec, d, hud, guard.uid, hero.uid, guard_tech, parry)
		if spec.id == "apres" and id == "balayage" and not _suite:
			caption.text = "RIPOSTE DU GARDE"
			await _action(spec, d, hud, guard.uid, hero.uid, "frapper_garde", false)
			caption.text = "PARADE DE KAMÉ"
			await _action(spec, d, hud, guard.uid, hero.uid, "frapper_garde", true)
			guard.min_hp = 0
		if spec.id == "apres" and id == "balayage":
			guard.min_hp = 0
		caption.text = str(spec.id).to_upper() + " — " + str(battle.catalog.techniques[id].nom)
		await _action(spec, d, hud, hero.uid, guard.uid, id, false)
	_issues[str(spec.id)] = battle.outcome
	if battle.outcome == "victoire":
		stage.play_clip(hero.uid, "victoire")
		hud.banner(I18n.t("VICTOIRE"), "OR", 1.5)
		await _frames(30)
		await _shot(str(spec.id) + "_victoire")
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
		"consequences": [], "degats": [], "vitesse": d.speed, "poses": [], "receptions": [], "photos_reception": [], "contacts_reception": []}
	var callback := func(_a: String, _targets: Array, _k: int, _at: int) -> void:
		var pose := str(body.get_meta("frappe_peinte", "frappe"))
		var a := SpearDuel2D.point(d.stage, actor, "main", pose)
		var b := SpearDuel2D.point(d.stage, actor, "pointe", pose)
		var x := SpearDuel2D.point(d.stage, target, "cible").x
		var y := SpearDuel2D.contact(d, actor, target).y
		var valid_height := true
		if target == "kame" and (bool(spec.nouveau) or _reception_kame):
			valid_height = y >= SpearDuel2D.point(d.stage, target, "cible_basse").y 				and y <= SpearDuel2D.point(d.stage, target, "cible_haute").y
		row.contacts.append({"t": _clock, "pose": pose, "case": body.frame,
			"pose_visible": str(body.get_meta("pose_peinte", "")),
			"derive_m": d.stage.figure(actor).position.distance_to(home.origin),
			"portee": x >= minf(a.x, b.x) and x <= maxf(a.x, b.x),
			"hauteur_valide": valid_height, "hauteur_m": y})
	d.impact_reached.connect(callback)
	var done := [false]
	_play(d, hud, intent, action, actor, target, parry, row, done)
	var windup := false
	var contact := false
	var recovery := false
	var extension := false
	var withdrawal := false
	var return_shot := false
	var second_shot := false
	var section := "techniques" if actor == "kame" else "attaques_garde"
	var recipe: Dictionary = SpearReference2D.data().get(section, {}).get(technique, {})
	var rearm_pose := str(recipe.get("rearme", "parade"))
	while not done[0]:
		await _tree.process_frame
		var pose := str(body.get_meta("pose_peinte", ""))
		if _suite:
			var victim := SpearDuel2D.sprite(d.stage, target)
			var received := str(victim.get_meta("pose_peinte", ""))
			if row.receptions.is_empty() or str(row.receptions[-1].pose) != received:
				var at := d.stage.figure(target).position
				row.receptions.append({"pose": received, "t": _clock, "racine": [at.x, at.y, at.z]})
			if _reception_kame and received.begins_with("reception_"):
				var photo := name + "_" + received + "_" + str(row.contacts.size())
				if not photo in row.photos_reception:
					row.photos_reception.append(photo)
					await _shot(photo)
			if received.begins_with("reprise_") and not return_shot:
				return_shot = true
				await _shot(name + "_reception_retour")
			if row.contacts.size() == 2 and not second_shot:
				second_shot = true
				await _shot(name + "_contact_2")
		if row.poses.is_empty() or str(row.poses[-1].pose) != pose:
			row.poses.append({"pose": pose, "t": _clock, "texture": body.texture.resource_path})
		if _intermediates and (bool(spec.nouveau) or _reactions):
			if recipe.has("transition_aller") and not extension and pose == str(recipe.transition_aller.pose):
				extension = true
				await _shot(name + "_extension")
			if recipe.has("transition_retour") and not withdrawal and pose == str(recipe.transition_retour.pose):
				withdrawal = true
				await _shot(name + "_retrait")
		if not windup and _clock - started >= 0.3 / d.speed:
			windup = true
			await _shot(name + "_elan")
		if not contact and not row.contacts.is_empty():
			contact = true
			await _shot(name + "_contact")
			if _reactions and actor == "kame":
				var victim := SpearDuel2D.sprite(d.stage, target)
				row["reaction"] = {"pose": str(victim.get_meta("pose_peinte")),
					"texture": victim.texture.resource_path, "case": victim.frame,
					"racine": [d.stage.figure(target).position.x, d.stage.figure(target).position.z]}
		if not recovery and not row.contacts.is_empty() \
				and str(body.get_meta("pose_peinte", "")) == rearm_pose:
			recovery = true
			row["pose_rearme"] = str(body.get_meta("pose_peinte"))
			await _shot(name + "_rearme")
	d.impact_reached.disconnect(callback)
	row["fin_s"] = _clock
	row["case_finale"] = body.frame
	row["pv_cible"] = d.battle.find(target).hp
	row["reaction_fin"] = str(SpearDuel2D.sprite(d.stage, target).get_meta("pose_peinte", ""))
	_rows.append(row)
	await _shot(name + "_garde")
	await _frames(12)

func _play(d: BattleDirector, hud: BattleHud, intent: Dictionary, action: BattleAction,
		actor: String, target: String, parry: bool, row: Dictionary, done: Array) -> void:
	var scripted_defense := _suite and actor != "kame"
	if scripted_defense:
		d.partition = PartitionPlay.new(d, str(action.id))
		d.impact_gate = func(_actor: String, _targets: Array) -> void:
			if parry:
				DefenseTurn.animate(d.stage, "parade", target)
			else:
				d.stage.play_hit(target, false, actor)
			if _reception_kame:
				var at := d.stage.figure(target).position
				row.contacts_reception.append({"pose": str(SpearDuel2D.sprite(d.stage, target).get_meta("pose_peinte")), "racine": [at.x, at.y, at.z]})
	await d.play(intent, [] as Array[Dictionary], func() -> void:
		var events := d.battle.perform(action, "parade" if parry else "")
		for event: Dictionary in events:
			row.consequences.append(str(event.type))
			if event.type == "degats":
				row.degats.append(int(event.montant))
		var presenter := BattleScene.new()
		presenter.battle = d.battle
		presenter.stage = d.stage
		presenter.hud = hud
		presenter.show_impact(events.filter(func(e: Dictionary) -> bool: return not scripted_defense or not str(e.type) in BattleDefense.RESULTS), not scripted_defense)
		presenter.free()
		hud.refresh())
	d.partition = null
	d.impact_gate = Callable()
	done[0] = true

func _frames(count: int) -> void:
	for i in count:
		await _tree.process_frame

func _shot(name: String) -> void:
	if _control:
		return
	# Plusieurs preuves peuvent décrire la même image : ne pas attendre un second rendu.
	if not _reception_kame or _shot_frame != Engine.get_process_frames():
		await RenderingServer.frame_post_draw
		_shot_frame = Engine.get_process_frames()
		_shot_image = _tree.root.get_texture().get_image()
	_shot_image.save_png(OUT + "/" + name + ".png")
	_shots.append(name)
