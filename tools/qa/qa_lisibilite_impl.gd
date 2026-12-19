extends RefCounted
## Corps de qa_lisibilite.gd (chargé après les autoloads).

var _tree: SceneTree
var _dir: String = ""


func run(tree: SceneTree) -> void:
	_tree = tree
	var fights := "ch11_grenier_chacals:chapitre11:"
	var out := "res://build/qa/lisibilite"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--combats="): fights = arg.get_slice("=", 1)
		elif arg.begins_with("--sortie="): out = arg.get_slice("=", 1)
	_dir = ProjectSettings.globalize_path(out)
	DirAccess.make_dir_recursive_absolute(_dir)
	for spec in fights.split(","):
		await _fight(spec.get_slice(":", 0), spec.get_slice(":", 1), spec.get_slice(":", 2))
	tree.quit(0)


func _frames(n: int) -> void:
	for i in n:
		await _tree.process_frame


func _shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	_tree.root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, name_])


func _fight(id: String, start: String, place_id: String) -> void:
	var state: GameState = Boot.debug_state(start)
	if not place_id.is_empty():
		state.place = place_id
		state.position = Vector3.ZERO
	var place := Place2D.create(state)
	_tree.root.add_child(place)
	await _frames(60)
	if place.story.motion != null:
		place.story.motion.skip()
	await _frames(30)
	var field := place.get_node("Rencontres") as EncounterField2D
	place.story.layer.visible = false
	var g := field.group(id)
	if g.is_empty():
		g = {"id": id, "rencontre": id}
	field.engage(g, "normal")
	await _frames(150)
	var primer := field.battle_scene.find_child("Primer", true, false) as CombatPrimer
	if primer != null:
		await _shot(id + "_0_aide")
		primer.close()
	await _frames(120)
	var scene := field.battle_scene
	await _shot(id + "_1_mise_en_place")
	var stage := scene.stage
	scene.hud.hide_actions()  # ni la pierre ni le bandeau derrière « DÉFENDRE »
	var enemy := ""
	var ally := ""
	for c in scene.battle.side_of(Combatant.ENEMY):
		enemy = c.uid if enemy.is_empty() else enemy
	for c in scene.battle.side_of(Combatant.ALLY):
		ally = c.uid if ally.is_empty() else ally
	var from := stage.figure(ally).position + Vector3.UP * 1.1
	var to := stage.figure(enemy).position + Vector3.UP * 1.0
	for shot: String in ["pierre", "fleche"]:
		stage.fx.speed = 0.15
		stage.fx.travel(shot, from, to, Color.WHITE, 0.3)
		await _frames(60)
		await _shot(id + "_2_" + shot)
		await _frames(90)
		stage.fx.speed = 1.0
	stage.fx.spawn("eclat_lourd", stage.figure(enemy).position, UiTokens.color("OR"), 1.7)
	stage.fx.spawn("poussiere", stage.figure(enemy).position, UiTokens.color("OR"), 1.7)
	stage.fx.spawn("brume", stage.figure(ally).position, UiTokens.color("TURQUOISE"), 1.7)
	stage.fx.spawn("flammes", stage.figure(ally).position, UiTokens.color("BRAISE"), 1.7)
	await _frames(12)
	await _shot(id + "_3_gerbes")
	await _frames(90)
	scene.hud.banner(I18n.t("VICTOIRE"), "OR", 3.0)
	scene.hud.float_text(enemy, BattleMomentum.text("percee"), "faiblesse")
	await _frames(24)
	await _shot(id + "_4_textes")
	scene.defense_view.open([stage.head_on_screen(ally)] as Array[Vector2], 3.0)
	scene.hud.reaction(true)
	await _frames(20)
	await _shot(id + "_5_defense")
	field.queue_free()
	place.queue_free()
	await _frames(5)
