extends RefCounted
## Banc de présentation : un duel isolé dans la vraie cour, règles et corps du jeu.
const OUT := "res://build/captures/duel_vivant"
var _tree: SceneTree
var _control: bool
var _clock := 0.0
var _shots: Array[Dictionary] = []
var _actions: Array[Dictionary] = []
var _reactions: Array[Dictionary] = []
var _visibility := {"images_evaluees": 0, "images_masquees": 0}


func run(tree: SceneTree) -> void:
	_tree = tree
	_control = "--controle" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = not _control
	if _control and "--apercu-cour" in OS.get_cmdline_user_args():
		# DisplayServer headless expose une fenêtre fictive64×64 : garder le canevas paysage.
		_tree.root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		_tree.root.content_scale_size = Vector2i(1920, 1080)
	DirAccess.make_dir_recursive_absolute(OUT)
	_tree.process_frame.connect(func() -> void: _clock += _tree.root.get_process_delta_time())
	I18n.set_language("fr")
	Graphics.setup("haut")
	var adult_preview := "--apercu-cour" in OS.get_cmdline_user_args()
	var court := make_court(tree, adult_preview)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	battle.fighters.assign([hero, guard])
	battle.start()
	battle.current = hero
	var stage := BattleStage.new()
	stage.process_mode = Node.PROCESS_MODE_ALWAYS
	court.add_child(stage)
	stage.build(battle, false)
	if adult_preview and (not CharacterAge.is_adult("kame") or
			not "adulte" in AuthoredCombat3D.body(stage.figure("kame")).model_path):
		push_error("L’aperçu adulte a construit le mauvais âge/modèle")
		_tree.quit(1)
		return
	Graphics.apply_to_scene(court)
	var decor := BattleDecorSight.meshes(stage)
	_tree.process_frame.connect(func() -> void:
		var bodies: Array = []
		for c in battle.fighters:
			bodies.append(BattleFraming.body(stage.figure(c.uid).position,
				float(stage.figure(c.uid).get_meta("taille"))))
		_visibility.images_evaluees += 1
		if BattleDecorSight.blocked(stage, stage.camera.transform, bodies, decor) > 0:
			_visibility.images_masquees += 1)
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	court.add_child(layer)
	var hud := BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	hud.ask(hero)
	await _frames(8)
	if "--apercu-cour" in OS.get_cmdline_user_args():
		await _frames(45)
		await _photo("cour_menu")
		await _frames(15)
		await _photo("cour_menu_suite")
		var main_shots := _shots.duplicate(true)
		var original := stage.camera.transform
		for side: int in [-1, 1]:
			stage.camera.transform = Transform3D(original.basis, original.origin + original.basis.x * side * 2.0)
			await _frames(8)
			await _photo("raccord_gauche" if side == -1 else "raccord_droite")
		stage.camera.transform = original
		var raccords := _shots.slice(main_shots.size())
		var menus: Array[Dictionary] = []
		for language: String in ["fr", "en"]:
			if language == "en":
				I18n.set_language(language)
				battle = Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
				hero = battle.find("kame")
				battle.fighters.assign([hero, battle.find("garde_essomba#1")])
				battle.start()
				battle.current = hero
				hud.queue_free()
				await _frames(2)
				hud = BattleHud.new()
				layer.add_child(hud)
				hud.setup(battle, stage)
			for command: String in ["techniques", "objets"]:
				hud.ask(hero)
				hud._on_command(command)
				await _frames(20)
				var label := "cour_" + command + "_" + language
				await _photo(label)
				var rect := hud.actions._list_panel.get_global_rect()
				menus.append({"nom": label, "langue": language,
					"alpha": hud.actions._list_panel.modulate.a,
					"cadre": [rect.position.x, rect.position.y, rect.size.x, rect.size.y],
					"lignes": hud.actions.list_buttons().size()})
		var preview := FileAccess.open(OUT + "/cour.json", FileAccess.WRITE)
		preview.store_string(JSON.stringify({"rendu": not _control, "images": main_shots,
			"raccords": raccords, "menus": menus, "decalage_controle_m": 2.0,
			"camera": "jeu, sans remplacement", "graphismes": Graphics.tier,
			"adulte": CharacterAge.is_adult("kame"),
			"modele": AuthoredCombat3D.body(stage.figure("kame")).model_path,
			"resolution": [_tree.root.size.x, _tree.root.size.y],
			"canevas": [hud.size.x, hud.size.y],
			"statistiques": SceneStats.collect(court)}, "\t"))
		preview.close()
		_tree.quit()
		return
	var body := AuthoredCombat3D.body(stage.figure(hero.uid))
	var body_id := str(body.get_instance_id())
	var spine := body.skeleton.find_bone("mixamorig_Spine2")
	var initial := body.skeleton.get_bone_global_pose(spine).origin
	var excursion := 0.0
	for frame in 240:
		await _frames(1)
		excursion = maxf(excursion, initial.distance_to(body.skeleton.get_bone_global_pose(spine).origin))
		if frame in [0, 24, 96, 192, 239]:
			await _photo("garde_%03d" % frame)
	hud.hide_actions()
	await _action(stage, battle, hud, hero.uid, guard.uid, "estoc_1")
	await _frames(30)
	await _action(stage, battle, hud, guard.uid, hero.uid, "riposte")
	await _frames(30)
	await _action(stage, battle, hud, hero.uid, guard.uid, "estoc_2")
	hud.hide_actions()
	hud.banner(I18n.t("VICTOIRE"), "OR", 2.8)
	await _frames(96)
	await _photo("garde_finale")
	var same := body_id == str(AuthoredCombat3D.body(stage.figure(hero.uid)).get_instance_id())
	var result := {"banc": "duel isolé de présentation, pas un parcours de campagne",
		"graphismes": Graphics.tier, "resolution": [_tree.root.size.x, _tree.root.size.y],
		"duree_s": _clock, "vitesse": stage.speed, "corps_id": body_id, "meme_corps": same,
		"excursion_buste_m": excursion, "actions": _actions, "images": _shots,
		"reactions": _reactions, "issue": battle.outcome, "visibilite": _visibility,
		"rendu": not _control, "camera": "jeu, sans remplacement dans le banc"}
	var file := FileAccess.open(OUT + "/duel.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(result, "\t"))
	file.close()
	var ok := same and excursion > 0.005 and _actions.size() == 3
	print("DUEL VIVANT : réussi=", ok, " durée=", _clock)
	_tree.quit(0 if ok else 1)


func _action(stage: BattleStage, battle: Battle, hud: BattleHud, actor: String,
		target: String, label: String) -> void:
	battle.current = battle.find(actor)
	hud.refresh()
	var d := BattleDirector.new(stage, battle)
	var id := battle.find(actor).strike_technique()
	var action := BattleAction.make("technique", actor, id, [target] as Array[String])
	var intent := BattleDefense.preview(battle, action)
	var contacts: Array[float] = []
	var travel: Array = []
	var done := [false]
	var events: Array[Dictionary] = []
	var start := _clock
	var figure := stage.figure(actor)
	var home := figure.transform
	d.impact_reached.connect(func(_a: String, _t: Array, _k: int, _at: int) -> void:
		contacts.append(_clock - start)
		_photo(label + "_contact")
		_recoil_photo(label, stage, battle, target))
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	if not _control:
		helper._travel_frames(_tree, figure, done, contacts, OUT, label, travel)
	_play(d, intent, action, actor, target, hud, done, events)
	while not done[0]:
		await _frames(1)
	await _photo(label + "_retour")
	_actions.append({"acteur": actor, "technique": id, "debut_s": start,
		"deplacement": str(figure.get_meta("trajet_combat", "pas")),
		"fin_s": _clock, "contacts_s": contacts, "trajet": travel,
		"derive_racine_m": figure.position.distance_to(home.origin),
		"consequences": events.map(func(event: Dictionary) -> String: return str(event.type)),
		"degats": events.filter(func(event: Dictionary) -> bool: return event.type == "degats")})


func _play(d: BattleDirector, intent: Dictionary, action: BattleAction,
		actor: String, target: String, hud: BattleHud, done: Array, saved: Array[Dictionary]) -> void:
	await d.play(intent, [] as Array[Dictionary], func() -> void:
		var events := d.battle.perform(action)
		saved.assign(events)
		var presenter := BattleScene.new()
		presenter.battle = d.battle
		presenter.stage = d.stage
		presenter.hud = hud
		presenter.show_impact(events)
		presenter.free())
	done[0] = true


func _recoil_photo(label: String, stage: BattleStage, battle: Battle, target: String) -> void:
	await _frames(3)
	var reaction := BattleHitReaction.of(stage.figure(target))
	_reactions.append({"nom": label, "angle_rad": reaction.last_angle,
		"chute": not battle.find(target).is_up()})
	await _photo(label + "_recul")


func _frames(count: int) -> void:
	for i in count:
		await _tree.process_frame


func _photo(label: String) -> void:
	_shots.append({"nom": label, "temps_s": _clock})
	if not _control:
		await RenderingServer.frame_post_draw
		_tree.root.get_texture().get_image().save_png(OUT + "/" + label + ".png")

## Place.create installe ses drapeaux : choisir l’âge après le décor, avant les combattants.
func make_court(tree: SceneTree, adult_preview: bool) -> Place:
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place = helper.make_court(tree)
	HeroNames.flags = {"chapitre1.fini": true} if adult_preview else {}
	return court
