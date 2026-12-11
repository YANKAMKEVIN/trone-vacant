extends RefCounted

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
	for tab in ["jeu", "son", "affichage", "accessibilite"]:
		settings.select_tab(tab)
		await tree.create_timer(0.25).timeout
		_save("reglages_" + tab)
	settings._practice()
	await tree.create_timer(0.2).timeout
	_save("pratique_exercices")
	settings.practice.start("boss")
	var scene := settings.practice.scene
	while not scene.hud.actions.visible:
		await tree.process_frame
	await tree.create_timer(0.4).timeout
	print("État capture : ", scene.hud.actions.visible, " / ", scene.practice_defend, " / ",
		scene.battle.current.uid if scene.battle.current != null else "entre les tours")
	_save("pratique_capitaine")
	var captain := scene.battle.find("capitaine_essomba")
	var events: Array[Dictionary] = []
	scene.battle.momentum.add(captain, 100, events)
	scene.hud.refresh()
	await tree.create_timer(0.25).timeout
	_save("pratique_ouverture")
	settings.practice.close()
	tree.quit()


func _save(name: String) -> void:
	name += "_" + language if language != "fr" else ""
	tree.root.get_viewport().get_texture().get_image().save_png("res://build/captures/%s.png" % name)
	print("Capture : ", name)
