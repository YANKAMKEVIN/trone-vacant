extends GutTest
## Personnages en 3D (`data/personnages/modeles.json`) : chaque modèle déclaré se charge, a la
## taille voulue et joue ses animations ; un personnage sans modèle ne donne pas de faux corps.


func _ids() -> Array[String]:
	var ids: Array[String] = []
	for key: String in DataFile.load_dict(CharacterModel.PATH):
		if not key.begins_with("_"):
			ids.append(key)
	return ids


func test_unknown_character_has_no_body() -> void:
	assert_null(CharacterModel.create("personne_inconnue"))
	assert_false(CharacterModel.has_model("personne_inconnue"))


func test_every_declared_model_loads_and_idles() -> void:
	for id in _ids():
		assert_true(CharacterModel.has_model(id), id + " : modèle présent")
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_not_null(body.player, id + " : AnimationPlayer")
		assert_not_null(body.skeleton, id + " : squelette")
		assert_true(body.player.is_playing(), id + " : joue le repos")
		assert_eq(body.player.current_animation, String(body.entry.clips.idle), id)


func test_every_model_has_its_height() -> void:
	for id in _ids():
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var top := 0.0
		for mesh: MeshInstance3D in body.model.find_children("*", "MeshInstance3D", true, false):
			var box := mesh.global_transform * mesh.get_aabb()
			top = maxf(top, box.end.y)
		assert_almost_eq(top, body.height(), body.height() * 0.06, id + " : taille")


func test_every_declared_clip_plays() -> void:
	for id in _ids():
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		for usage: String in body.entry.clips:
			assert_eq(body.play(usage), String(body.entry.clips[usage]), id + " : " + usage)
		assert_eq(body.play("usage_inconnu"), String(body.entry.clips.idle), "repli sur le repos")


func test_battle_figure_uses_the_model_when_there_is_one() -> void:
	var with_model := BattleStage.make_figure(
		Combatant.from_profile("alma", {"figure": "alma", "taille": 1.3}, Combatant.ALLY, 0), {"figure": "alma", "taille": 1.3})
	add_child_autofree(with_model)
	assert_eq(with_model.find_children("*", "CharacterModel", true, false).size(), 1, "Alma modelée")
	var neutral := BattleStage.make_figure(
		Combatant.from_profile("x", {}, Combatant.ENEMY, 0), {"figure": "inconnu", "taille": 1.7})
	add_child_autofree(neutral)
	assert_eq(neutral.find_children("*", "MeshInstance3D", true, false).size(), 1, "volume neutre")
