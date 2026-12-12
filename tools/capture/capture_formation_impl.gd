extends RefCounted
## Preuves reproductibles du défi, sans écrire dans une partie.

var tree: SceneTree
var language: String = "fr"


func run(target: SceneTree) -> void:
	tree = target
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--langue="):
			language = arg.trim_prefix("--langue=")
	I18n.set_language(language)
	tree.root.get_node("Graphics").apply("haut")
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var settings := SettingsScreen.create(false)
	tree.root.add_child(settings)
	settings._practice()
	await tree.create_timer(0.3).timeout
	_save("menu")
	settings.practice.start("formation")
	var scene := settings.practice.scene
	while not scene.hud.actions.visible:
		await tree.process_frame
	await tree.create_timer(0.5).timeout
	_save("roles")
	var actor := scene.battle.current
	preload("res://game/battle/battle_target_preview.gd").show(BattleMenu.new(scene.battle),
		actor, actor.strike_technique(), "pratique_tireur", scene.hud._plates)
	await tree.create_timer(0.3).timeout
	_save("interception")
	for plate: EnemyPlate in scene.hud._plates.values():
		plate.show_preview(0.0, "")
	var leader := scene.battle.find("pratique_meneur")
	var previous := scene.battle.current
	scene.battle.current = leader
	scene.battle.perform(BattleAction.make("technique", leader.uid, "pratique_rallier", []))
	scene.battle.current = previous
	scene.hud.refresh()
	await tree.create_timer(0.3).timeout
	_save("salve")
	print("HUD ", scene.hud.size)
	for uid: String in scene.hud._plates:
		print("PLAQUE ", uid, " ", scene.hud._plates[uid].get_rect())
	scene.battle.current = scene.battle.find("kame")
	scene.battle.perform(BattleAction.make("technique", "kame", "frapper_lance", [leader.uid]))
	scene.battle.current = previous
	scene.hud.refresh()
	await tree.create_timer(0.3).timeout
	_save("interruption")
	settings.practice._finish(scene.battle.results())
	await tree.create_timer(0.3).timeout
	_save("bilan")
	settings.practice.close()
	tree.quit()


func _save(name: String) -> void:
	var path := "res://build/captures/formation_%s_%s.png" % [name, language]
	tree.root.get_viewport().get_texture().get_image().save_png(path)
	print("Capture : ", path)
