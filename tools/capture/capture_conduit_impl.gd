extends RefCounted
const OUT := "res://build/captures/conduit"
var _tree: SceneTree
var control := false
var stage: BattleStage2D
var battle: Battle
var hud: BattleHud
var director: BattleDirector
var shots: Array[String] = []
var actions: Array[Dictionary] = []


func run(tree: SceneTree) -> void:
	_tree = tree
	control = "--controle" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(OUT)
	await _tree.process_frame
	I18n.set_language("fr")
	HeroNames.flags = {}
	var practice := PracticeScreen.new()
	practice.painted = true
	_tree.root.add_child(practice)
	await _frames(8)
	await _shot("exercices")
	var leave := practice._menu.get_child(practice._menu.get_child_count()-1) as Control
	practice._menu_scroll.ensure_control_visible(leave)
	await _frames(3)
	await _shot("exercices_quitter")
	practice.start("lance")
	await _frames(20)
	await _shot("exercice_lance")
	practice.close()
	await _frames(3)
	var background := CanvasLayer.new()
	background.layer = -1
	_tree.root.add_child(background)
	var painting := TextureRect.new()
	painting.texture = load("res://assets/deux_d/combat/cour_armes.webp")
	painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.size = _tree.root.get_visible_rect().size
	background.add_child(painting)
	Ambience2D.attach_backdrop(painting, "cour_armes")
	battle = Battle.create(PracticeCatalog.make("conduit"), "pratique", 33)
	battle.start()
	stage = BattleStage2D.new()
	stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
	_tree.root.add_child(stage)
	stage.build(battle)
	var layer := CanvasLayer.new()
	_tree.root.add_child(layer)
	hud = BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	director = BattleDirector.new(stage, battle)
	director.cam.reduced_motion = true
	battle.current = battle.find("kame")
	hud.ask(battle.current)
	await _frames(18)
	await _shot("menu")
	hud.actions.hide()
	await _enemy("pointe")
	await _enemy("charge")
	await _shot("cible_verrouillee")
	battle.current = battle.find("alma")
	battle.perform(BattleAction.make("defendre", "alma"))
	hud.refresh()
	await _enemy("pression")
	await _enemy("purge")
	battle.current = battle.find("alma")
	battle.perform(BattleAction.make("defendre", "alma"))
	hud.refresh()
	await _enemy("pointe_2")
	await _enemy("charge_2")
	var kame := battle.find("kame")
	kame.weapon = "masse"
	kame.energy = 100
	battle.current = kame
	var events := battle.perform(BattleAction.make("technique", "kame", "fracas", ["pilote_porte_conduit"]))
	assert(events.all(func(e: Dictionary) -> bool: return e.type != "refus"))
	assert(battle.tactics.conduit.phase == "purge")
	hud.refresh()
	await _shot("charge_interrompue")
	await _enemy("purge_apres_interruption")
	var file := FileAccess.open(OUT+"/conduit.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"rendu": not control, "images": shots, "actions": actions,
		"interruption": battle.tactics.conduit.phase == "pointe"}, "\t"))
	file.close()
	print("CONDUIT : ", actions.size(), " actions, ", shots.size(), " images")
	_tree.quit()


func _enemy(label: String) -> void:
	var actor := battle.find("pilote_porte_conduit")
	battle.current = actor
	var action := battle.tactics.choose(actor)
	var row := {"nom": label, "technique": action.id, "cibles": action.targets.duplicate(),
		"phase_avant": battle.tactics.conduit.phase, "contacts": []}
	var home := stage.figure(actor.uid).transform
	var callback := func(_a: String, _targets: Array, _beat: int, _at: int) -> void:
		var pose := str(SpearDuel2D.sprite(stage, actor.uid).get_meta("pose_peinte"))
		var reaches := true
		var valid_height := true
		if not action.targets.is_empty():
			var x := SpearDuel2D.point(stage, action.targets[0], "cible").x
			var hand := SpearDuel2D.point(stage, actor.uid, "main", pose).x
			var tip := SpearDuel2D.point(stage, actor.uid, "pointe", pose).x
			reaches = x >= minf(hand, tip) and x <= maxf(hand, tip)
			var y := SpearDuel2D.contact(director, actor.uid, action.targets[0]).y
			valid_height = y >= SpearDuel2D.point(stage, "kame", "cible_basse").y 				and y <= SpearDuel2D.point(stage, "kame", "cible_haute").y
		row.contacts.append({"pose": pose, "portee": reaches, "hauteur_valide": valid_height,
			"derive_m": stage.figure(actor.uid).position.distance_to(home.origin)})
	director.impact_reached.connect(callback)
	var done := [false]
	_play(action, row, done)
	var seen := {}
	while not done[0]:
		await _tree.process_frame
		var pose := str(SpearDuel2D.sprite(stage, actor.uid).get_meta("pose_peinte"))
		if not seen.has(pose):
			seen[pose] = true
			await _shot(label+"_"+pose)
	director.impact_reached.disconnect(callback)
	row["phase_apres"] = battle.tactics.conduit.phase
	actions.append(row)
	await _frames(8)


func _play(action: BattleAction, row: Dictionary, done: Array) -> void:
	await director.play(BattleDefense.preview(battle, action), [] as Array[Dictionary], func() -> void:
		var events := battle.perform(action)
		assert(events.all(func(e: Dictionary) -> bool: return e.type != "refus"))
		row["evenements"] = events
		var presenter := BattleScene.new()
		presenter.battle = battle
		presenter.stage = stage
		presenter.hud = hud
		presenter.show_impact(events)
		presenter.free()
		hud.refresh())
	done[0] = true


func _frames(count: int) -> void:
	for i in count:
		await _tree.process_frame


func _shot(name_: String) -> void:
	shots.append(name_)
	if control:
		return
	await RenderingServer.frame_post_draw
	_tree.root.get_texture().get_image().save_png(OUT+"/"+name_+".png")
