extends RefCounted
## (Chargé par capture_partition.gd une fois les autoloads en place.) Joue une technique ennemie
## à partition avec [DefenseTurn] (bot qui pare et saute à l'impact) et garde une image à chaque
## fenêtre ouverte (élan, cercle) puis juste après chaque jugement (mot). Sortie :
## build/captures/partition/<technique>_<n>.png.

var tree: SceneTree
var root: Window
var _n: int = 0
var _name: String = ""


func run(tree_: SceneTree) -> void:
	tree = tree_
	root = tree.root
	var technique := "art_du_palais"
	var encounter := "essai_gardes"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--technique="):
			technique = arg.get_slice("=", 1)
		elif arg.begins_with("--rencontre="):
			encounter = arg.get_slice("=", 1)
	_name = technique
	root.get_node("Graphics").apply("haut")
	DirAccess.make_dir_recursive_absolute("res://build/captures/partition")
	var scene := BattleScene.create(encounter, 3, "avantage")
	scene.bot_defense = "parade"
	root.add_child(scene)
	while scene.battle.current == null or not scene.battle.current.is_ally() \
			or not scene.hud.actions.visible:
		await tree.process_frame
	scene.hud.hide_actions()
	scene.autoplay = true
	var foe: Combatant = scene.battle.side_of(Combatant.ENEMY)[0]
	var ally: Combatant = scene.battle.side_of(Combatant.ALLY)[0]
	scene.battle.current = foe
	var view := scene.defense_view
	var action := BattleAction.make("technique", foe.uid, technique, [ally.uid])
	var done := [false]
	var play := func() -> void:
		await scene._defense.play(action)
		done[0] = true
	play.call()
	var was_open := false
	while not done[0]:
		var open := view.is_open()
		if open and not was_open:
			await _after(0.35)
			_save("cercle")
		elif not open and was_open:
			await _after(0.12)
			_save("mot")
		was_open = open
		await tree.process_frame
	tree.quit()


func _after(seconds: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < seconds * 1000.0:
		await tree.process_frame


func _save(what: String) -> void:
	_n += 1
	var path := "res://build/captures/partition/%s_%d_%s.png" % [_name, _n, what]
	root.get_viewport().get_texture().get_image().save_png(path)
	print("Capture : ", path)
