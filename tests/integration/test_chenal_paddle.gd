extends GutTest
## Contacts sur les vrais corps, rigidité et reprise de la pagaie entre les deux prises.
var names: Dictionary
var reduced: bool

func before_each() -> void:
	names = HeroNames.flags
	reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false

func after_each() -> void:
	HeroNames.flags = names
	Settings.values.switches["mouvements_reduits"] = reduced

func _place() -> Place:
	var state := Boot.debug_state("chapitre6_region")
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	await wait_process_frames(6)
	if place.story.runner != null: place.story._end(false)
	place.story.runner = StoryRunner.new(StoryCatalog.shared().scene("ch6_01_reve"), state.flags)
	place.story.cast.refresh()
	place.shots_enabled = true
	return place

func _take(place: Place, key: String) -> ScenePerformance:
	for child: Node in place.get_children():
		if child is ScenePerformance and child.id == key: return child
	return null

func test_both_palms_keep_a_rigid_shaft_during_the_stroke_and_rest() -> void:
	var place := await _place()
	var party := place.state.party.to_dict()
	ScenePerformance.play(place.story, "chenal_pirogue")
	var take := _take(place, "chenal_pirogue")
	take.set_process(false)
	assert_true(take.objects.has("pagaie_ndeye"), "une vraie pagaie accompagne le geste")
	if not take.objects.has("pagaie_ndeye"): return
	var item: Node3D = take.objects.pagaie_ndeye.node
	var attachment: SkeletonModifier3D = instance_from_id(int(item.get_meta("attache_deux_mains")))
	var model: CharacterModel = take.actors.ndeye_pirogue.model
	var pose: PerformancePose = take.actors.ndeye_pirogue.pose
	var original_scale := item.global_basis.get_scale()
	var water_contacts := 0
	for sample in 65:
		var t := float(sample) * .1
		take._apply(t)
		model.player.advance(0.)
		pose._process_modification_with_delta(0.)
		var upper := DialoguePose.bone_of(model.skeleton, "RightArm")
		var elbow := DialoguePose.bone_of(model.skeleton, "RightForeArm")
		var hand := DialoguePose.bone_of(model.skeleton, "RightHand")
		var before := PerformanceReach.point(model.skeleton, elbow).distance_to(PerformanceReach.point(model.skeleton, hand))
		var shoulder := PerformanceReach.point(model.skeleton, upper)
		attachment._process_modification_with_delta(0.)
		assert_almost_eq(PerformanceReach.point(model.skeleton, elbow).distance_to(PerformanceReach.point(model.skeleton, hand)), before, .0001, "aucun étirement du bras")
		assert_true(PerformanceReach.point(model.skeleton, upper).is_equal_approx(shoulder), "épaule à sa place")
		var origin := (item.find_child("Prise", true, false) as Node3D).global_position
		var along := item.global_basis.y.normalized()
		var hull := place.get_node("Salle/Batisses/pirogue_15") as Node3D
		var intersections := 0
		for mesh: MeshInstance3D in hull.find_children("*", "MeshInstance3D", true, false):
			var faces := mesh.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				if Geometry3D.segment_intersects_triangle(origin, origin + along * 1.65,
					mesh.global_transform * faces[i], mesh.global_transform * faces[i+1], mesh.global_transform * faces[i+2]) != null:
					intersections += 1
		assert_eq(intersections, 0, "la hampe sort par-dessus le bord et ne traverse pas la coque")
		for side in ["Left", "Right"]:
			var palm := PerformanceReach.palm(model.skeleton, side + "Hand", false)
			var delta: Vector3 = palm.center - origin
			var distance := (delta - along * delta.dot(along)).length()
			assert_almost_eq(distance, .018, .003, side + " : la peau touche la hampe, sans main flottante")
		assert_true(item.global_basis.get_scale().is_equal_approx(original_scale), "aucun étirement entre les mains")
		var blade := item.find_child("Pale", true, false) as MeshInstance3D
		var tip := blade.global_transform * Vector3(0, .33, 0)
		if tip.y <= .025 and tip.y > -.65: water_contacts += 1
	assert_gte(water_contacts, 3, "la pale atteint réellement l'eau pendant les coups, pas seulement les mains")
	assert_eq(place.state.party.to_dict(), party, "ni arc ni statistiques changés")
	take.settle()
	place.story._end(false)

func test_skip_reduced_motion_and_handoff_keep_one_paddle() -> void:
	for mode in ["passe", "reduit"]:
		var place := await _place()
		Settings.values.switches["mouvements_reduits"] = mode == "reduit"
		ScenePerformance.play(place.story, "chenal_pose")
		var first := _take(place, "chenal_pose")
		first.settle()
		assert_true(first.objects.has("pagaie_ndeye"))
		if not first.objects.has("pagaie_ndeye"): continue
		var item: Node3D = first.objects.pagaie_ndeye.node
		ScenePerformance.play(place.story, "chenal_pirogue")
		var second := _take(place, "chenal_pirogue")
		second.settle()
		assert_eq(second.objects.pagaie_ndeye.node, item, "le même accessoire traverse la reprise")
		assert_false(first.objects.has("pagaie_ndeye"), "l'ancienne prise ne possède plus l'objet")
		assert_false(place.state.flags.get("chapitre6.fini", false))
		assert_eq(place.state.party.to_dict().membres.ndeye.arme, "arc")
		place.story._end(false)
		await wait_process_frames(3)
		place.free()
