extends RefCounted
## Travail de capture_bestiaire.gd, chargé après coup (il voit les autoloads).

var tree: SceneTree
var root: Window


func run(t: SceneTree) -> void:
	tree = t
	root = t.root
	for arg in OS.get_cmdline_user_args():
		if arg == "--langue=en":
			I18n.set_language("en")
	var state := GameState.new()
	var won := func(ids: Array, weak: Dictionary = {}) -> void:
		var enemies := []
		for id: String in ids:
			enemies.append({"id": id, "vaincu": true})
		state.bestiary.record_battle({"ennemis": enemies, "bestiaire": weak})
	for i in 3:
		won.call(["loup_gris", "loup_gris"], {"loup_gris": ["feu"]})
		won.call(["hyene", "eclaireur_lance", "soldat_lance"])
	won.call(["leopard_brumes"], {"leopard_brumes": ["feu"]})
	won.call(["sanglier_noir", "aigle_cretes", "chien_sauvage", "varan"])
	state.bestiary.record_battle({"ennemis": [{"id": "lycaon_neiges", "vaincu": false}]})
	for s in ["aigle", "belier", "heron"]:
		state.bestiary.note_fauna(s)
	var back := ColorRect.new()
	back.color = Color(0.06, 0.05, 0.08)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(back)
	var screen := BestiaryScreen.create(state)
	root.add_child(screen)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	await _wait(1.0)
	_save("bestiaire_loup")
	screen.choose("lycaon_neiges")
	await _wait(0.8)
	_save("bestiaire_vu")
	screen.choose("crocodile")
	await _wait(0.4)
	_save("bestiaire_inconnu")
	screen.show_tab("redoutables")
	await _wait(0.8)
	_save("bestiaire_redoutables")
	screen.show_tab("hommes")
	await _wait(0.8)
	_save("bestiaire_hommes")
	screen.show_tab("faune")
	await _wait(0.8)
	_save("bestiaire_faune")
	tree.quit()


func _save(name: String) -> void:
	var path := "res://build/captures/%s.png" % name
	root.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
	print("Capture : ", path)


func _wait(seconds: float) -> void:
	await tree.create_timer(seconds).timeout
