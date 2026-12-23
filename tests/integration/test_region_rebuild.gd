extends GutTest
## Changer d'heure rebâtit la région : son terrain, ses montagnes et les gestes déjà calculés sont repris.
## Bug du 23/12 : tout recalculer figeait l'écran 2,5 s sur un S24.


func _place() -> Place:
	var place := Place.create(Boot.debug_state("chapitre5_region"))
	add_child(place)
	return place


func _meshes(place: Place) -> Array[Mesh]:
	var out: Array[Mesh] = []
	for path: String in ["Salle/Sol/Terrain_0_0_1", "Salle/Sol/Terrain_0_0_5", "Lointain/Plaine/Terres", "Lointain/Plaine/Tables"]:
		out.append((place.get_node(path) as MeshInstance3D).mesh)
	return out


func test_the_shapes_of_a_region_survive_a_change_of_hour() -> void:
	var first := _place()
	var before := _meshes(first)
	await wait_physics_frames(2)
	first.free()
	var second := _place()
	await wait_physics_frames(2)
	assert_eq(_meshes(second), before, "les mêmes maillages, pas des copies")
	second.free()


func test_kept_shapes_are_replaced_when_what_they_depend_on_changes() -> void:
	var made: Array[int] = []
	var maker := func() -> int:
		made.append(1)
		return made.size()
	assert_eq(BuiltMeshes.keep("essai", 1, maker), 1)
	assert_eq(BuiltMeshes.keep("essai", 1, maker), 1)
	assert_eq(BuiltMeshes.keep("essai", 2, maker), 2)


func test_two_villagers_of_one_body_share_clips_but_not_their_library() -> void:
	var a := CharacterModel.create("sekou")
	var b := CharacterModel.create("sekou")
	add_child_autofree(a)
	add_child_autofree(b)
	var mine := a.player.get_animation_library(CombatClips.LIBRARY)
	var theirs := b.player.get_animation_library(CombatClips.LIBRARY)
	assert_ne(mine, theirs, "un combat ajoute ses variantes à un seul des deux")
	for clip: StringName in mine.get_animation_list():
		assert_eq(mine.get_animation(clip), theirs.get_animation(clip))


func test_a_slice_tells_what_happened_since_the_last_one() -> void:
	var probe := PerfProbe.new()
	add_child_autofree(probe)
	probe.warmup = 0.0
	for i in 3:
		probe._process(0.016)
	assert_eq(int(probe.slice().images), 3)
	assert_eq(int(probe.slice().images), 0)


func test_a_freeze_is_measured_in_real_time() -> void:
	var probe := PerfProbe.new()
	add_child_autofree(probe)
	probe.warmup = 0.0
	probe._process(0.016)
	OS.delay_msec(180)
	probe._process(0.133)
	assert_gt(float(probe.slice().max), 175.0, "le delta du moteur, plafonné à 133 ms, cachait les gels")


func test_a_villager_far_or_out_of_sight_moves_less_often_but_loses_no_time() -> void:
	assert_eq(CrowdPace.every(3.0, false), 1, "tout près, on ne se fie pas à la caméra")
	assert_eq(CrowdPace.every(10.0, true), 1)
	assert_eq(CrowdPace.every(20.0, true), 2)
	assert_eq(CrowdPace.every(45.0, true), 3)
	assert_eq(CrowdPace.every(20.0, false), CrowdPace.UNSEEN)
	var model := CharacterModel.create("sekou")
	add_child_autofree(model)
	var pace := CrowdPace.take(model, 0)
	var before := model.player.current_animation_position
	var moved := 0
	for i in 12:
		moved += 1 if pace.step(0.05, 45.0, true) else 0
	assert_eq(moved, 4)
	assert_almost_eq(model.player.current_animation_position - before, 0.6, 0.01)


func test_far_grass_has_fewer_blades() -> void:
	var place := _place()
	await wait_physics_frames(2)
	var field := place.get_node("Herbes") as RegionGrass
	field.density = 2.0
	field.reach = 44.0
	field._tuft = RegionGrass.tuft_mesh(14)
	field._thin = RegionGrass.tuft_mesh(7)
	field._tier = Graphics.tier
	var centre := Vector2(0, 120)
	field.refresh(centre, 200)
	field.refresh(centre, 0)
	var seen := {}
	for key: Vector2i in field.cells:
		for node: MultiMeshInstance3D in field.cells[key]:
			if node.material_override == field.grass:
				var thin := node.multimesh.mesh == field._thin
				seen[thin] = true
				if absf(field._away(key, centre) - RegionGrass.THIN) > 1.5:
					assert_eq(thin, field._away(key, centre) > RegionGrass.THIN, "case %s" % key)
	assert_eq(seen.size(), 2, "des touffes fines au loin, pleines de près")
	place.free()


func test_the_hidden_party_rests_during_a_fight() -> void:
	var place := _place()
	await wait_physics_frames(2)
	var field := place.get_node("Rencontres") as EncounterField
	field._set_exploring(false)
	assert_false(place.player.model.can_process(), "le Kamé caché ne s'anime plus")
	for f: Dictionary in place.followers.followers:
		assert_false((f.body as Node).can_process(), str(f.figure))
	field._set_exploring(true)
	assert_true(place.player.model.can_process())
	place.free()
