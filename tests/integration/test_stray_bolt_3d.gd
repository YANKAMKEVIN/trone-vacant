extends GutTest
## Révélation d'Alma : vrai témoin, vrais os des mains, deux cibles, restitution même à l'annulation.


func _fixture() -> Dictionary:
	var state := Boot.debug_state("prologue")
	state.place = "jardins_fleuve"
	state.flags["eclairage"] = "nuit"
	state.position = Vector3(0, 0, 10)
	var place := Place.create(state)
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	var battle := Battle.create(BattleCatalog.shared(), "prologue_jardins", 1)
	place.story.cast.suspend_for_battle({"id": "soldats_porte"}, battle)
	var stage := BattleStage.new()
	place.add_child(stage)
	stage.build(battle, false)
	return {"place": place, "stage": stage, "battle": battle}


func test_the_borrowed_body_hands_and_camera_are_restored_on_cancellation() -> void:
	var f := _fixture()
	await get_tree().process_frame
	await get_tree().physics_frame
	var place := f.place as Place
	var stage := f.stage as BattleStage
	var battle := f.battle as Battle
	var body := StagingCast.find(place, place.story.cast, "alma")
	assert_false(body.is_empty())
	if body.is_empty(): return
	var source := body.body as Node3D
	var original := source.global_transform
	var camera := stage.camera.transform
	var members := place.story.cast.members.size()
	var old_life := (body.model as CharacterModel).life.external
	var overlay := Control.new()
	add_child_autofree(overlay)
	var hp := battle.fighters.map(func(c: Combatant) -> int: return c.hp)
	for reduced in [false, true]:
		place.story.staging._ensure_camera()
		place.story.staging._leaving = true
		stage.reduced_motion = reduced
		var take := StrayBolt3D.cast(stage, "etincelle_alma", battle.side_of(Combatant.ENEMY, true), overlay)
		assert_not_null(take)
		if take == null: continue
		take.set_process(false)
		assert_same(take.source, source)
		assert_false(place.story.staging._leaving)
		assert_true(stage.camera.current)
		assert_false(overlay.visible, "les plaques hors champ ne restent pas sur le visage en gros plan")
		assert_eq(take.targets.size(), 2)
		take._apply_pose(0.45)
		await get_tree().physics_frame
		await get_tree().physics_frame
		assert_true(stage.camera.current, "le retour du dialogue ne vole pas la caméra de la prise")
		take._strike()
		assert_eq(take.paths.size(), 2)
		for path: Array in take.paths: assert_gt((path[1] as Vector3).y, 2.0, "au-dessus des alliés")
		assert_eq(take.hand_points.size(), 2, "les deux véritables mains alimentent la décharge")
		for hand: Vector3 in take.hand_points:
			assert_lt(stage.to_global(hand).distance_to(source.global_position), 2.0)
		assert_eq(battle.fighters.map(func(c: Combatant) -> int: return c.hp), hp, "présentation seule")
		take.queue_free()
		await get_tree().process_frame
		assert_almost_eq(source.global_position, original.origin, Vector3.ONE * 0.001)
		assert_eq(stage.camera.transform, camera)
		assert_true(overlay.visible, "le HUD revient à la fin de la prise")
		assert_eq(place.story.cast.members.size(), members, "aucun double ajouté")
		assert_eq((body.model as CharacterModel).life.external, old_life, "le souffle automatique revient")
	assert_null(StrayBolt3D.cast(stage, "un_autre_moment", battle.side_of(Combatant.ENEMY)))
