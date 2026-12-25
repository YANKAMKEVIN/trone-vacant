extends GutTest
var previous_flags: Dictionary
func before_each() -> void: previous_flags = HeroNames.flags
func after_each() -> void: HeroNames.flags = previous_flags

func _place(flags: Dictionary = {}) -> Place:
	var state := Boot.debug_state("chapitre2_region")
	state.flags["ch2.etape"] = "charbon"
	state.flags["ch2.charbon"] = 3
	state.flags.erase("forge.allumee")
	state.flags.erase("deblocage.feu")
	state.flags.merge(flags, true)
	state.position = Vector3(-78, 0, -76.8)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_physics_frames(4)
	return place

func _meshes(place: Place) -> Array[Node]:
	return place.get_node("Salle/Batisses/forge").find_children("*", "MeshInstance3D", true, false)

func test_the_regional_furnace_stays_cold_before_ngando_including_its_emissive_mesh() -> void:
	var place := await _place()
	var fire := place.get_node_or_null("FeuxRecit") as StoryFires
	assert_not_null(fire)
	assert_eq(fire.lit_ids(), [])
	assert_false(_meshes(place).is_empty())
	for mesh: MeshInstance3D in _meshes(place):
		assert_almost_eq(float(mesh.get_instance_shader_parameter("braise_froide")), 1.0, .001)
		assert_almost_eq(float(mesh.get_instance_shader_parameter("eclat_local")), 0.0, .001)
	var flames := place.get_node("Salle/Batisses/forge").find_children("*flotte*", "Node3D", true, false)
	assert_false(flames.is_empty(), "la flamme du modèle doit réellement être trouvée")
	for flame: Node3D in flames: assert_false(flame.visible)
	place.free()

func test_the_flag_lights_the_real_mouth_and_sends_smoke_from_the_chimney() -> void:
	var place := await _place()
	place.state.flags["forge.allumee"] = true
	await wait_seconds(.65)
	var fire := place.get_node("FeuxRecit") as StoryFires
	assert_eq(fire.lit_ids(), ["fourneau"])
	var mesh := _meshes(place)[0] as MeshInstance3D
	assert_between(float(mesh.get_instance_shader_parameter("braise_froide")), .001, .999, "la matière se réchauffe progressivement")
	var root := fire.get_node("Feu_fourneau") as Node3D
	assert_almost_eq(root.position.y - place.layout.ground_y(root.position.x, root.position.z), 1.0, .001)
	var smoke := root.get_node("Fumee") as CPUParticles3D
	var chimney := place.get_node("Salle/Batisses/forge") as Node3D
	assert_lt(Vector2(smoke.global_position.x - chimney.global_position.x, smoke.global_position.z - chimney.global_position.z).length(), .05)
	assert_gt(smoke.global_position.y - chimney.global_position.y, 6.5)
	await wait_seconds(1.7)
	assert_almost_eq(float(mesh.get_instance_shader_parameter("braise_froide")), 0.0, .001)
	assert_almost_eq(float(mesh.get_instance_shader_parameter("eclat_local")), .45, .001)
	place.free()

func test_an_older_save_restores_the_hot_forge_without_a_new_story_flag() -> void:
	var place := await _place({"deblocage.feu":true})
	assert_eq((place.get_node("FeuxRecit") as StoryFires).lit_ids(), ["fourneau"])
	for mesh: MeshInstance3D in _meshes(place):
		assert_almost_eq(float(mesh.get_instance_shader_parameter("braise_froide")), 0.0, .001)
	place.free()

func test_a_cold_forge_does_not_extinguish_other_buildings_with_the_same_material() -> void:
	var place := await _place()
	var house := place.get_node("Salle/Batisses/maison_forge")
	var meshes := house.find_children("*", "MeshInstance3D", true, false)
	assert_false(meshes.is_empty())
	for mesh: MeshInstance3D in meshes:
		var value: Variant = mesh.get_instance_shader_parameter("braise_froide")
		assert_true(value == null or is_zero_approx(float(value)), "la matière partagée n'a pas été modifiée")
	place.free()

func test_a_reversed_transition_cannot_leave_duplicate_fires_or_a_cold_emission() -> void:
	var place := await _place()
	place.state.flags["forge.allumee"] = true
	await wait_seconds(.4)
	place.state.flags.erase("forge.allumee")
	await wait_seconds(.4)
	place.state.flags["forge.allumee"] = true
	await wait_seconds(2.0)
	var fires := place.get_node("FeuxRecit") as StoryFires
	assert_eq(fires.lit_ids(), ["fourneau"])
	assert_eq(fires.find_children("Feu_fourneau", "Node3D", false, false).size(), 1)
	for mesh: MeshInstance3D in _meshes(place):
		assert_almost_eq(float(mesh.get_instance_shader_parameter("braise_froide")), 0.0, .001)
	place.free()

func test_the_mass_is_given_within_conversation_distance_of_its_actual_owner() -> void:
	var triggers := StoryCatalog.triggers("monts_region")
	var actors := StoryCatalog.actors("monts_region")
	var trigger: Dictionary
	var actor: Dictionary
	for item: Dictionary in triggers:
		if item.id == "forge": trigger = item
	for item: Dictionary in actors:
		if item.id == "ngando_forge": actor = item
	assert_false(trigger.is_empty())
	assert_false(actor.is_empty())
	var distance := Vector2(trigger.position[0], trigger.position[1]).distance_to(Vector2(actor.position[0], actor.position[1]))
	assert_lt(distance + float(trigger.rayon), 3.6, "pas de remise à 27 m du forgeron")
	var angle := deg_to_rad(float(actor.orientation_deg))
	var forward := Vector2(-sin(angle), -cos(angle))
	var toward := (Vector2(trigger.position[0], trigger.position[1]) - Vector2(actor.position[0], actor.position[1])).normalized()
	assert_gt(forward.dot(toward), .95, "Ngando fait face à l'endroit où il remet sa masse")
	assert_eq(trigger.recit, "ch2_04_forge")
