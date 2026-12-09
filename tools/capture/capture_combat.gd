extends SceneTree
## Captures de l'écran de combat pour relecture (PR) : la rencontre d'essai, au tour de Kamé,
## puis le choix d'une cible. Usage :
##   godot --path . -s tools/capture/capture_combat.gd -- [--rencontre=essai_gardes] [--graphismes=haut]

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var encounter := "essai_gardes"
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rencontre="):
			encounter = arg.get_slice("=", 1)
		elif arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	root.get_node("Graphics").apply(tier)
	var scene := BattleScene.create(encounter, 3, "avantage")
	root.add_child(scene)
	while scene.battle.current == null or not scene.battle.current.is_ally() \
			or not scene.hud.actions.visible:
		await process_frame
	for i in 20:
		await process_frame
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	_save("combat_commandes")
	scene.hud.actions.command_pressed.emit("techniques")
	for i in 15:
		await process_frame
	_save("combat_techniques")
	scene.hud.actions.command_pressed.emit("frapper")
	for i in 15:
		await process_frame
	_save("combat_cible")
	quit()


func _save(name: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
