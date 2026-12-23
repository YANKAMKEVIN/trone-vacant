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
