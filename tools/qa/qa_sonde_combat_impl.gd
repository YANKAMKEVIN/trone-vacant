extends RefCounted
## Corps de qa_sonde_combat.gd.

var _tree: SceneTree
var _dir: String
var _bs: Node


func run(tree: SceneTree) -> void:
	_tree = tree
	var start := "chapitre14_breche"
	var fight := "breche"
	var out := "res://build/qa/sonde"
	var auto := 0.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--depart="): start = arg.get_slice("=", 1)
		elif arg.begins_with("--combat="): fight = arg.get_slice("=", 1)
		elif arg.begins_with("--sortie="): out = arg.get_slice("=", 1)
		elif arg.begins_with("--auto="): auto = float(arg.get_slice("=", 1))
	_dir = ProjectSettings.globalize_path(out)
	DirAccess.make_dir_recursive_absolute(_dir)
	# Emplacement de debug : l'âge et l'arme des corps se lisent dans la partie en cours.
	Saves.open("debug_2d")
	Saves.reset(Boot.debug_state(start))
	var place := Place2D.create(Saves.state)
	tree.root.add_child(place)
	await _wait(1.0)
	if place.story.motion != null:
		place.story.motion.skip()
	await _wait(1.0)
	place.story.layer.visible = false
	var field := place.get_node("Rencontres") as EncounterField2D
	var g := field.group(fight)
	if g.is_empty():
		g = {"id": fight, "rencontre": fight}
	field.autoplay = auto > 0.0  # --auto=<s> : l'IA joue l'équipe, puis on relève ce qui reste
	field.bot_defense = "parade"
	field.engage(g, "normal")
	await _wait(4.0)
	_bs = field.battle_scene
	_save("combat")
	for node in _bs.find_children("*", "Control", true, false):
		if node is CombatPrimer:
			var card := node.find_children("*", "PanelContainer", true, false)[0] as Control
			print("CARTE DU PREMIER COMBAT : ", card.get_global_rect(), " écran ", node.get_viewport_rect().size)
			(node as CombatPrimer).close()
	await _wait(2.0)
	_save("combat_sans_carte")
	if auto > 0.0:
		await _watch(auto)
		tree.quit(0)
		return
	for shade in _bs.stage.find_children("OmbrePortee", "Sprite3D", true, false):
		(shade as Sprite3D).visible = false
	await _wait(0.1)
	_save("combat_sans_ombres_portees")
	var stage: BattleStage = _bs.stage
	var cam: Camera3D = stage.camera
	print("MAILLAGES visibles (hors ombres au sol) :")
	for node in stage.find_children("*", "MeshInstance3D", true, false):
		var m := node as MeshInstance3D
		if not m.is_visible_in_tree() or m.name == "Ombre" or m.mesh == null:
			continue
		var mat := m.material_override if m.material_override != null else m.mesh.surface_get_material(0)
		var color := str((mat as BaseMaterial3D).albedo_color) if mat is BaseMaterial3D else "?"
		var shade := str((mat as BaseMaterial3D).shading_mode) if mat is BaseMaterial3D else "?"
		var at := cam.unproject_position(m.global_position)
		print("  %s | %s | couleur %s | ombrage %s | écran %s | monde %s" % [stage.get_path_to(m), m.mesh.get_class(), color, shade, Vector2i(at), m.global_position])
	print("LUMIÈRES : ", stage.find_children("*", "Light3D", true, false).size())
	# Pierre de fronde en plein vol, au ralenti, puis le même maillage sans éclairage.
	stage.fx.travel("pierre", Vector3(-2.0, 1.2, 0.0), Vector3(2.0, 1.2, 0.0), Color.WHITE, 3.0)
	await _wait(1.2)
	_save("pierre_en_vol")
	for child in stage.fx.get_children():
		if child is MeshInstance3D and (child as MeshInstance3D).mesh is SphereMesh:
			var at2 := cam.unproject_position((child as MeshInstance3D).global_position)
			var mat2 := (child as MeshInstance3D).material_override as StandardMaterial3D
			print("PIERRE écran %s, couleur %s, ombrage %s" % [Vector2i(at2), mat2.albedo_color, mat2.shading_mode])
			mat2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			await _wait(0.1)
			_save("pierre_sans_eclairage")
	# Qui porte les éclats noirs : les corps cachés un à un.
	for body: Sprite3D in (_bs.stage as BattleStage2D).painted_bodies():
		var who := str(body.get_parent().name)
		print("CORPS ", who, " : ", body.texture.resource_path if body.texture else "?", " ", body.hframes, "x", body.vframes, " image ", body.frame)
		body.visible = false
		await _wait(0.1)
		_save("sans_" + who)
		body.visible = true
	tree.quit(0)


## Toutes les demi-secondes pendant le combat joué : une capture, et tout volume 3D visible (les
## corps sont peints : un maillage qui reste est une arme ou un effet oublié).
func _watch(seconds: float) -> void:
	var seen := {}
	for i in int(seconds * 2.0):
		await _wait(0.5)
		if not is_instance_valid(_bs) or not _bs.is_inside_tree():
			return
		_save("coup_%02d" % i)
		for node in _bs.stage.find_children("*", "MeshInstance3D", true, false):
			var m := node as MeshInstance3D
			if not m.is_visible_in_tree() or m.name == "Ombre" or m.mesh == null or seen.has(m.get_instance_id()):
				continue
			seen[m.get_instance_id()] = true
			var mat := m.material_override
			print("RESTE t=%.1f %s | %s | %s | écran %s" % [i * 0.5, _bs.stage.get_path_to(m), m.mesh.get_class(),
				(mat as BaseMaterial3D).albedo_color if mat is BaseMaterial3D else "matière du maillage",
				Vector2i(_bs.stage.camera.unproject_position(m.global_position))])


func _wait(s: float) -> void:
	await _tree.create_timer(s, true, false, true).timeout


func _save(tag: String) -> void:
	_tree.root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_dir, tag])
