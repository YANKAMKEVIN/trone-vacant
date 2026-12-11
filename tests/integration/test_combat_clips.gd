extends GutTest
## Clips de combat communs (lot A2) : un jeu d'animations Mixamo recopié sur chaque modèle
## humain, pistes refaites pour son squelette, os absents ignorés, hanches à sa taille.


## Source d'essai : un squelette Mixamo minimal (hanches à 1 m, bras droit) et un clip
## « frappe_lance » qui lève le bras, avance les hanches et touche un os inconnu.
func _source() -> Dictionary:
	var anim := Animation.new()
	anim.length = 0.8
	var rot := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(rot, NodePath("Armature/Skeleton3D:mixamorig_RightArm"))
	anim.track_insert_key(rot, 0.0, Quaternion.IDENTITY)
	anim.track_insert_key(rot, 0.4, Quaternion(Vector3.FORWARD, 1.2))
	var pos := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(pos, NodePath("Armature/Skeleton3D:mixamorig_Hips"))
	anim.track_insert_key(pos, 0.0, Vector3(0, 1.0, 0))
	anim.track_insert_key(pos, 0.4, Vector3(0, 1.0, 0.3))
	var odd := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(odd, NodePath("Armature/Skeleton3D:mixamorig_Queue"))
	anim.track_insert_key(odd, 0.0, Quaternion.IDENTITY)
	return {"animations": {"frappe_lance": anim}, "hanches": 1.0}


func test_clips_are_retargeted_onto_each_human_model() -> void:
	for id in ["alma", "garde_essomba"]:
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_eq(CombatClips.attach(body.player, body.skeleton, _source()), 1, id)
		var anim := body.player.get_animation("combat/frappe_lance")
		assert_not_null(anim, id)
		assert_eq(anim.get_track_count(), 2, "%s : l'os inconnu est ignoré" % id)
		var root := body.player.get_node(body.player.root_node)
		for t in anim.get_track_count():
			var path := anim.track_get_path(t)
			assert_not_null(root.get_node_or_null(NodePath(path.get_concatenated_names())), "%s : %s" % [id, path])
		var hips := CombatClips.hips_height(body.skeleton)
		var moved: Vector3 = anim.track_get_key_value(1, 1)
		assert_almost_eq(moved.y, hips, 0.01, "%s : les hanches suivent sa taille" % id)


func test_a_model_plays_a_combat_gesture_then_rests() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	CombatClips.attach(body.player, body.skeleton, _source())
	var saved := CombatClips._data
	CombatClips._data = {"usages": {"frappe_lance": "frappe_lance"}}
	assert_almost_eq(body.play_combat("frappe_lance"), 0.8, 0.001)
	assert_eq(body.player.current_animation, "combat/frappe_lance")
	assert_eq(body.play_combat("victoire"), 0.0, "un geste absent ne joue rien")
	CombatClips._data = saved


func test_without_a_source_nothing_changes() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	assert_eq(CombatClips.attach(body.player, body.skeleton, {}), 0 if CombatClips.source().is_empty() else
		CombatClips.source()["animations"].size())
	if CombatClips.source().is_empty():
		assert_eq(body.play_combat("frappe_lance"), 0.0, "pas de clip : le geste garde son élan")
