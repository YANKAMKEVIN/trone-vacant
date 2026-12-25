extends RefCounted
## Les corps, lumières et prises du jeu, à vitesse ×1. État construit ; pas un parcours joueur.

var tree: SceneTree
var timeline: Array[Dictionary] = []
var selection: String = "ensemble"


func run(target: SceneTree) -> void:
	tree = target
	Engine.set_meta("qa", true)
	I18n.set_language("fr")
	Settings.values.set_switch("mouvements_reduits", false)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--prise="): selection = arg.get_slice("=", 1)
		if arg == "--bot=chapitre5_massamba":
			await _route()
			return
	if selection == "passe":
		await load("res://tools/capture/monts_passe_impl.gd").new().run(tree)
		return
	if selection == "fleuve":
		await load("res://tools/capture/prologue_fleuve_impl.gd").new().run(tree)
		return
	if selection == "nale":
		await _nale()
		return
	if selection == "alma":
		await _alma()
		return
	if selection == "roi":
		await _royal()
		return
	if not selection in ["ensemble", "defaite", "retrouvailles", "reve"]:
		push_error("Prise inconnue : " + selection)
		tree.quit(1)
		return
	var pairs := [["chapitre5_epilogue", "massamba_defaite"], ["chapitre5_retour", "retrouvailles_issa"]]
	if selection == "defaite": pairs = pairs.slice(0, 1)
	elif selection != "ensemble": pairs = pairs.slice(1, 2)
	for pair in pairs:
		var state := Boot.debug_state(pair[0])
		ChapterCards.mark_seen(state.flags)
		state.flags["recit.ch5_11_massamba"] = true
		state.flags["recit.ch5_12_serment"] = true
		HeroNames.flags = state.flags
		var place := Place.create(state)
		place.shots_enabled = true
		tree.root.add_child(place)
		await tree.process_frame
		await tree.process_frame
		var scene_id := "ch5_11_massamba" if pair[1] == "massamba_defaite" else "ch5_12_serment"
		place.story.runner = StoryRunner.new(StoryCatalog.shared().scene(scene_id), state.flags)
		place.story._set_exploring(false)
		place.story.title.hide_now()
		place.story.subtitle.hide_now()
		if place.get_node_or_null("Energie") != null:
			(place.get_node("Energie") as RegionEnergy).awaken()
		var start := Engine.get_process_frames()
		if selection != "reve":
			await ScenePerformance.play(place.story, pair[1])
			timeline.append({"prise": pair[1], "image_debut": start, "image_fin": Engine.get_process_frames()})
		if pair[1] == "retrouvailles_issa" and selection in ["ensemble", "reve"]:
			start = Engine.get_process_frames()
			await LakeVision.play(place.story, "lac_du_lien")
			timeline.append({"prise": "lac_du_lien", "image_debut": start, "image_fin": Engine.get_process_frames()})
		place.queue_free()
		await tree.process_frame
		await tree.process_frame
	var folder := "res://build/audit_reference/natif/3d/chapitre5_epilogue"
	_save_report(folder)
	tree.quit()


func _royal() -> void:
	var mask := CanvasLayer.new()
	mask.layer = 120
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.add_child(black)
	tree.root.add_child(mask)
	var state := Boot.debug_state("prologue")
	state.place = "salle_du_trone"
	state.position = Vector3(-5.2, 0, 1)
	state.flags["eclairage"] = "nuit"
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = true
	tree.root.add_child(place)
	for frame in 3: await tree.physics_frame
	place.story.set_process(false)
	place.story.panel.hide()
	place.story.title.hide_now()
	place.story.subtitle.hide_now()
	var start := Engine.get_process_frames()
	mask.hide()
	await ScenePerformance.play(place.story, "roi_hors_champ")
	timeline.append({"prise": "roi_hors_champ", "image_debut": start, "image_fin": Engine.get_process_frames()})
	_save_report("res://build/audit_reference/natif/3d/prologue_roi")
	place.queue_free()
	await tree.process_frame
	tree.quit()


func _save_report(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var report := {"etat_construit": true, "vitesse": 1, "cadence_fixe": 24, "profilage": false,
		"audio": "Dummy", "selection": selection, "prises": timeline, "moteur": Engine.get_version_info().string}
	var file := FileAccess.open(folder + "/performance.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	print("FILM_RECIT_3D ", JSON.stringify(report))


func _route() -> void:
	tree.node_added.connect(func(node: Node) -> void:
		if node is Place:
			node.ready.connect(func() -> void: node.shots_enabled = true, CONNECT_ONE_SHOT)
		elif node is BotDriver:
			node.quit_on_finish = false)
	var boot := (load("res://game/boot/boot.tscn") as PackedScene).instantiate()
	tree.root.add_child(boot)
	for frame in 24 * 600:
		await tree.process_frame
		var driver: BotDriver = boot.get("driver")
		if driver != null and not driver.report.is_empty():
			print("FILM_PARCOURS ", JSON.stringify(driver.report))
			tree.quit(0 if driver.report.get("ok", false) else 1)
			return
	push_error("Le film du parcours dépasse dix minutes simulées")
	tree.quit(1)


func _alma() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "jardins_fleuve"
	state.flags["eclairage"] = "nuit"
	state.position = Vector3(0, 0, 10)
	var place := Place.create(state)
	tree.root.add_child(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.story.panel.hide()
	place.story.title.hide_now()
	place.story.subtitle.hide_now()
	var field := place.get_node("Rencontres") as EncounterField
	field.set_physics_process(false)
	field._set_exploring(false)
	for frame in 3: await tree.physics_frame
	if place.story.runner != null: place.story._end(false)
	place.story.panel.hide()
	place.story.title.hide_now()
	place.story.subtitle.hide_now()
	field._set_exploring(false)
	for group: Dictionary in field.guards:
		for figure: Node3D in group.figures: figure.hide()
	var battle := Battle.create(BattleCatalog.shared(), "prologue_jardins", 1)
	place.story.cast.suspend_for_battle({"id": "soldats_porte"}, battle)
	var stage := BattleStage.new()
	place.add_child(stage)
	stage.position = Vector3(0, 0, -1)
	stage.build(battle, false)
	var layer := CanvasLayer.new()
	place.add_child(layer)
	var hud := BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	hud.hide_actions()
	await tree.create_timer(0.6).timeout
	var start := Engine.get_process_frames()
	var take := StrayBolt3D.cast(stage, "etincelle_alma", battle.side_of(Combatant.ENEMY, true), hud)
	if take == null:
		push_error("Prise Alma impossible : témoin ou cibles absents")
		tree.quit(1)
		return
	await take.tree_exited
	timeline.append({"prise": "etincelle_alma", "image_debut": start, "image_fin": Engine.get_process_frames()})
	for foe in battle.side_of(Combatant.ENEMY):
		foe.hp = 0
		stage.play_fall(foe.uid)
	hud.refresh()
	await tree.create_timer(2.0).timeout
	_save_report("res://build/audit_reference/natif/3d/prologue_eclair")
	tree.quit()


func _nale() -> void:
	var state := Boot.debug_state("prologue")
	state.flags.merge({"eclairage": "nuit", "recit.prologue_04": true, "recit.prologue_06": true}, true)
	state.position = Vector3(0, 0, -3)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = true
	tree.root.add_child(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	for frame in 4: await tree.physics_frame
	place.story.play("prologue_07")
	await tree.create_timer(0.7).timeout
	place.story.panel.hide()
	var start := Engine.get_process_frames()
	await ScenePerformance.play(place.story, "nale_dernier_souffle")
	timeline.append({"prise": "nale_dernier_souffle", "image_debut": start, "image_fin": Engine.get_process_frames()})
	var step: Dictionary = StoryCatalog.shared().scene("prologue_07").steps.filter(
		func(s: Dictionary) -> bool: return s.get("dit") == "fatou")[0]
	place.story.staging._on_line(step)
	place.story.panel.show_line("Fatou", str(step.texte))
	await tree.create_timer(1.7).timeout
	_save_report("res://build/audit_reference/natif/3d/prologue_nale")
	tree.quit()
