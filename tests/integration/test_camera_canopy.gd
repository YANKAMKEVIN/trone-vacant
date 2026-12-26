extends GutTest
## La caméra d'exploration ne se loge plus dans les branches basses : film continu du chapitre 3,
## deux passages dans la cour où une fourche de frangipanier barrait un tiers de l'image.

const TREE := Vector3(-38.3, 0.0, -41.6)  # frangipanier_0, près de l'autel


func _place() -> Place:
	var state := Boot.debug_state("chapitre3_region")
	state.place = "source_region"
	state.position = TREE + Vector3(0.0, 0.0, -2.6)
	state.position.y = RoomLayout.load_place("source_region").ground_y(state.position.x, state.position.z)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.story.set_process(false)
	place.story.set_physics_process(false)
	place.player.set_physics_process(false)
	await wait_process_frames(6)
	return place


func _marks(place: Place) -> Array[Marker3D]:
	var out: Array[Marker3D] = []
	for node: Node in get_tree().get_nodes_in_group(CameraCanopy.GROUP):
		if place.is_ancestor_of(node):
			out.append(node as Marker3D)
	return out


func test_low_branched_trees_declare_a_canopy_that_is_not_a_physics_body() -> void:
	for kind: String in ["frangipanier", "arbre_marais", "acacia", "acacia_b"]:
		var spec: Array = KitWind.shape_of(kind).get("ramure", [])
		assert_true(spec.size() >= 3 and spec.size() % 3 == 0, "%s déclare rayon, bas, hauteur par étage" % kind)
		assert_gt(float(spec[0]), float(KitWind.shape_of(kind).rayon), "%s : plus large que le tronc" % kind)
		assert_gt(float(spec[1]), 1.3, "%s : la couronne commence au-dessus du héros" % kind)
	var place := await _place()
	var marks := _marks(place)
	var posed: Array[Marker3D] = []
	for mark in marks:
		if mark.get_parent() is StaticBody3D:
			posed.append(mark)
	assert_eq(posed.size(), 12, "les six frangipaniers posés de la Source : couronne et fourche")
	# Les arbres semés (sans corps) déclarent aussi la leur : ce sont eux que le film montrait.
	assert_eq(marks.size(), 2 * (6 + 150 + 46 + 52), "jeunes arbres, frangipaniers et arbres du marais semés")
	assert_eq(CameraCanopy.of_piece("fougere"), [], "une fougère n'arrête pas la caméra")
	for mark in posed:
		for sibling: Node in mark.get_parent().get_children():
			var solid := sibling as CollisionShape3D
			if solid != null and solid.shape is CylinderShape3D:
				assert_lt((solid.shape as CylinderShape3D).radius, 0.6, "seul le tronc est solide")
		var crown := mark.name == &"Ramure"
		var over := mark.global_position.y - place.layout.ground_y(mark.global_position.x, mark.global_position.z)
		if crown:
			assert_between(float(mark.get_meta("rayon")), 1.8, 2.6)
			assert_gt(over, 1.5, "la couronne passe au-dessus du héros")
		else:
			assert_between(float(mark.get_meta("rayon")), 0.9, 1.3, "la fourche : étroite, autour du tronc")
			assert_between(over, 0.9, 1.4, "elle commence là où les branches quittent le tronc")


func test_room_stops_before_the_canopy_and_is_free_elsewhere() -> void:
	var holder := Node3D.new()
	add_child_autofree(holder)
	holder.position = Vector3(500.0, 0.0, 500.0)
	var mark := CameraCanopy.attach(holder, [2.0, 1.7, 2.5], 1.0)
	var from := holder.position + Vector3(0.0, 1.0, -4.0)
	var up_back := Vector3(0.0, 0.42, 0.9).normalized()
	var room := CameraCanopy.room(get_tree(), from, up_back, 6.0)
	assert_lt(room, 4.2, "le bras s'arrête avant les branches")
	assert_gt(room, CameraCanopy.MIN_ROOM - 0.01)
	assert_false(CameraCanopy._holds(mark, from + up_back * room), "la caméra reste hors de la ramure")
	assert_false(CameraCanopy._holds(mark, from + up_back * (room + CameraCanopy.MARGIN * 0.5)), "avec sa marge")
	assert_eq(CameraCanopy.room(get_tree(), from, -up_back * Vector3(1, -1, 1), 6.0), 6.0, "dos à l'arbre : recul entier")
	assert_eq(CameraCanopy.room(get_tree(), from, Vector3(0, 0.05, 1).normalized(), 6.0), 6.0, "sous les branches : recul entier")
	assert_eq(CameraCanopy.room(get_tree(), from + Vector3(40, 0, 0), up_back, 6.0), 6.0, "loin de tout arbre")
	var under := CameraCanopy.room(get_tree(), holder.position + Vector3(0.3, 1.0, 0.0), Vector3(0, 0.87, 0.5).normalized(), 6.0)
	assert_eq(under, CameraCanopy.MIN_ROOM, "sous l'arbre, caméra plongeante : recul minimal, jamais nul")


func test_the_follow_camera_stays_out_of_the_frangipani_in_the_court() -> void:
	var place := await _place()
	var cam := place.camera_rig
	var marks := _marks(place)
	cam.set_dialogue(false)
	await wait_seconds(0.8)
	var worst_free := 0.0
	var shortened := 0
	for yaw_deg: int in range(0, 360, 20):
		for pitch_deg: float in [-14.0, -22.0, -32.0]:
			cam.pitch = deg_to_rad(pitch_deg)
			cam.arm.rotation.x = cam.arm_pitch()
			cam.yaw = deg_to_rad(float(yaw_deg))
			cam.rotation.y = cam.yaw
			cam.snap()
			await wait_physics_frames(2)
			cam._process(0.0)  # comme avant chaque image dessinée, après le bras à ressort
			var eye := cam.camera.global_position
			var length := cam.camera.position.z
			for mark in marks:
				# Sous l'arbre, caméra plongeante : le recul minimal prime (bord bas du volume, sans branche).
				assert_true(not CameraCanopy._holds(mark, eye) or length <= CameraCanopy.MIN_ROOM + 0.01,
					"caméra dans une ramure (cap %d, inclinaison %.0f)" % [yaw_deg, pitch_deg])
			assert_gt(length, CameraCanopy.MIN_ROOM - 0.05, "jamais collée au héros")
			if length < cam.arm.get_hit_length() - 0.05:
				shortened += 1
			else:
				worst_free = maxf(worst_free, length)
	assert_gt(shortened, 3, "près de l'arbre, plusieurs caps raccourcissent le bras")
	assert_gt(worst_free, 4.5, "dos à l'arbre, le recul reste entier")


func test_cinematic_and_dialogue_cameras_are_left_alone() -> void:
	var place := await _place()
	var cam := place.camera_rig
	cam.set_dialogue(false)
	await wait_seconds(0.8)
	cam.pitch = deg_to_rad(-22.0)
	cam.arm.rotation.x = cam.arm_pitch()
	cam.yaw = deg_to_rad(320.0)
	cam.rotation.y = cam.yaw
	cam.snap()
	await wait_physics_frames(2)
	cam._process(0.0)
	assert_lt(cam.camera.position.z, cam.arm.get_hit_length() - 0.3, "en exploration, ce cap passe par la ramure")
	cam.in_dialogue = true
	await wait_physics_frames(2)
	cam._process(0.0)
	assert_almost_eq(cam.camera.position.z, cam.arm.get_hit_length(), 0.01, "le plan de dialogue garde son bras")
	cam.in_dialogue = false
