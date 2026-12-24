extends GutTest
## La cour laisse un couloir aux plans de défense et de tir, hors des volumes du toit.

func test_fort_cameras_do_not_enter_the_west_house() -> void:
	var flags := HeroNames.flags
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1170, 540)
	viewport.own_world_3d = true
	add_child_autofree(viewport)
	var state := Boot.debug_state("chapitre10_region")
	state.flags.merge({"ch10.etape":"fort", "hautes_terres.choix":"hospitalite"}, true)
	PartyEvents.apply(state.party, "quitte", {"combattant":"yande"})
	PartyEvents.apply(state.party, "rejoint", {"combattant":"tamo", "niveau_relatif":0})
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	viewport.add_child(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	var field := place.get_node("Rencontres") as EncounterField
	field.set_physics_process(false)
	await wait_physics_frames(5)
	field.engage(field.group("cour"), "normal")
	var scene := field.battle_scene
	var stage := scene.stage
	var d := scene.director
	var frames: Array[Transform3D] = []
	for actor: Combatant in scene.battle.side_of(Combatant.ENEMY):
		var tech := str(scene.battle.catalog.fighters[actor.base_id].frapper)
		for ally: Combatant in scene.battle.side_of(Combatant.ALLY):
			var plan := d.plan_of({"type":"action", "uid":actor.uid, "technique":tech, "cibles":[ally.uid]})
			var gesture := str(plan.geste)
			if gesture in ["melee", "estoc", "charge_longue"]:
				frames.append(stage.contact_frame(ally.uid, actor.uid, scene.battle))
			else:
				var focus := d._focus(gesture, actor.uid, ally.uid)
				frames.append(d.cam.cleared(d.cam.frame(d.staging.camera_shot(str(plan.camera)),
					focus, stage.figure(actor.uid).position), focus))
	var house := place.get_node("Salle/Batisses/case_fort_1")
	var intrusions := 0
	for frame in frames:
		var eye: Vector3 = stage.to_global(frame.origin)
		for mesh: MeshInstance3D in house.find_children("*", "MeshInstance3D", true, false):
			if (mesh.global_transform * mesh.get_aabb()).grow(0.15).has_point(eye):
				intrusions += 1
	assert_eq(frames.size(), 12, "les trois ennemis peuvent viser les quatre alliés")
	assert_eq(intrusions, 0, "aucun œil de caméra dans le volume du toit ou des murs")
	place.free()
	HeroNames.flags = flags
