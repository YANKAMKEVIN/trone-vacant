extends RefCounted
## (Chargé par capture_combat.gd une fois les autoloads en place.)
## Captures de l'écran de combat pour relecture (PR) : la rencontre d'essai, au tour de Kamé,
## puis le choix d'une cible. Usage :
##   godot --path . -s tools/capture/capture_combat.gd -- [--rencontre=essai_gardes] [--graphismes=haut]
## Avec --sur-place : la salle du trône et ses gardes, le combat joué dans la salle, le bilan.
## --piste=<id> : piste de DA des panneaux (`data/ui/skins.json`), nom ajouté aux captures.
## --defense : la fenêtre d'esquive et de parade pendant l'élan d'un ennemi, puis la parade parfaite.

var tree: SceneTree
var root: Window


func run(tree_: SceneTree) -> void:
	tree = tree_
	root = tree.root
	var encounter := "essai_gardes"
	var tier := "haut"
	var on_site := false
	var defense := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--sur-place":
			on_site = true
		elif arg == "--defense":
			defense = true
		elif arg.begins_with("--piste="):
			UiStyle.skin = arg.get_slice("=", 1)
		if arg.begins_with("--rencontre="):
			encounter = arg.get_slice("=", 1)
		elif arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	root.get_node("Graphics").apply(tier)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	if on_site or defense:
		if on_site:
			await _on_site()
		else:
			await _defense(encounter)
		tree.quit()
		return
	var scene := BattleScene.create(encounter, 3, "avantage")
	root.add_child(scene)
	while scene.battle.current == null or not scene.battle.current.is_ally() \
			or not scene.hud.actions.visible:
		await tree.process_frame
	for i in 20:
		await tree.process_frame
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	_save("combat_commandes")
	scene.hud.actions.command_pressed.emit("techniques")
	for i in 15:
		await tree.process_frame
	_save("combat_techniques")
	scene.hud.actions.command_pressed.emit("frapper")
	for i in 15:
		await tree.process_frame
	_save("combat_cible")
	tree.quit()


func _on_site() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone_combat.json"))
	state.position = Vector3(0, 0, 9.0)
	var place := Place.create(state)
	root.add_child(place)
	root.get_node("Graphics").apply_to_scene(place)
	for i in 40:
		await tree.process_frame
	_save("sur_place_garde")
	var field: EncounterField = place.get_node("Rencontres")
	if not field.busy:  # le guet a pu voir Kamé pendant l'attente : un seul combat
		field.engage(field.guards[0], "normal")
	var scene := field.battle_scene
	while scene.battle.current == null or not scene.battle.current.is_ally() \
			or not scene.hud.actions.visible:
		await tree.process_frame
	for i in 30:
		await tree.process_frame
	_save("sur_place_combat")
	_measure(scene)
	# Le plan de base (lot A1) : celui où la caméra revient après chaque action.
	scene.director.cam.back()
	for i in 120:
		await tree.process_frame
	_save("sur_place_base")
	scene.hud.actions.command_pressed.emit("techniques")
	for i in 15:
		await tree.process_frame
	_save("sur_place_techniques")
	var panel := ResultsPanel.create({"resultat": "victoire", "tours": 9, "equipe": [
		{"id": "kame", "pv": 164, "pv_max": 230}, {"id": "alma", "pv": 97, "pv_max": 180}],
		"bestiaire": {"garde_essomba": ["foudre"], "porte_brandon": ["eau"]}},
		BattleCatalog.shared(), ["garde_essomba", "porte_brandon"])
	scene.hud.add_child(panel)
	for i in 30:
		await tree.process_frame
	_save("sur_place_bilan")


## Critères du lot A1 : part de l'écran prise par l'interface, taille du héros à l'écran.
func _measure(scene: BattleScene) -> void:
	var screen := scene.hud.get_viewport_rect().size
	var area := 0.0
	for r: Rect2 in scene.hud.footprint():
		area += r.get_area()
	var hero := scene.battle.side_of(Combatant.ALLY)[0]
	var feet := scene.stage.camera.unproject_position(scene.stage.figure(hero.uid).global_position)
	var head := scene.stage.head_on_screen(hero.uid, 0.0)
	print("Mesure : interface %.1f %% de l'écran %s ; %s fait %.0f %% de la hauteur" % [
		100.0 * area / (screen.x * screen.y), screen, hero.display_name, 100.0 * (feet.y - head.y) / screen.y])


func _save(name: String) -> void:
	if UiStyle.skin != "bible":
		name += "_" + UiStyle.skin
	root.get_viewport().get_texture().get_image().save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)


## Le bot pare pile à l'impact (vitesse ×1) : la fenêtre ouverte, puis le retour de la parade.
func _defense(encounter: String) -> void:
	var scene := BattleScene.create(encounter, 3, "normal", true, 1.0)
	scene.bot_defense = "parade"
	root.add_child(scene)
	while scene.defense_view == null or not scene.defense_view.is_open():
		await tree.process_frame
	var opened := Time.get_ticks_msec()
	while Time.get_ticks_msec() - opened < 420:
		await tree.process_frame
	_save("combat_defense_fenetre")
	while scene.defense_view.is_open():
		await tree.process_frame
	for i in 6:
		await tree.process_frame
	_save("combat_defense_parade")
