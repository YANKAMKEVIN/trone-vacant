extends GutTest
## Les lieux des chapitres 3 et 4 peints (lot B2) : la Source (cour, maison des soins, bassin,
## terrasses, gorge, chemin des pèlerins) et Kossa (village, digue, chambre d'Aya). Sols et murs
## peints, pièces TRELLIS à leur place, étalonnage de la lumière, rien de solide sur un point de
## passage ni sur une place de combat, budget de chaque niveau.

const PLACES: Array[String] = ["cour_novices", "maison_soins", "bassin_source", "terrasses_source",
	"gorge_echos", "chemin_pelerins", "kossa", "digue_kossa", "chambre_aya"]
const BOTS: Array[String] = ["res://data/bot/chapitre3.json", "res://data/bot/chapitre4.json",
	"res://data/bot/chapitre4_siege.json"]
const CLEARANCE: float = 0.3
## Places des combattants autour du centre du terrain (comme test_chapitre1.gd).
const BATTLE_SLOTS: Array[Vector2] = [Vector2(-2.1, 1.2), Vector2(-3.0, -0.2), Vector2(-3.9, -1.6),
	Vector2(2.1, 1.4), Vector2(3.0, 0.0), Vector2(3.9, -1.4), Vector2(3.7, -0.4), Vector2(4.6, -1.8)]
const FIGHTER_RADIUS: float = 0.6
## Les pièces uniques de chaque lieu (assets/decor/chapitre3, chapitre4 et marais).
const PIECES := {
	"cour_novices": ["autel_offrandes", "frangipanier", "lampe_huile"],
	"maison_soins": ["etagere_remedes", "lampe_huile"],
	"bassin_source": ["margelle_source", "pilier_glyphes_bleus", "paroi_moussue", "pierre_glyphes", "frangipanier"],
	"terrasses_source": ["mur_terrasse", "parterre_fleuri", "ruche_paille", "frangipanier", "pierre_glyphes"],
	"gorge_echos": ["pierre_glyphes"],
	"chemin_pelerins": ["autel_offrandes", "pont_emporte", "tour_guet", "frangipanier"],
	"kossa": ["case_ronde_pilotis", "jarre_kossa", "filets_peche", "passerelle_bambou"],
	"digue_kossa": ["arbre_mousse", "clayonnage_digue", "pirogue", "tour_guet", "filets_peche"],
	"chambre_aya": ["coffre_indigo"],
}
## Lieux en plein air dont la lumière est retouchée pour coller à l'image cible.
const CALIBRATED: Array[String] = ["cour_novices", "bassin_source", "terrasses_source", "gorge_echos",
	"chemin_pelerins", "kossa", "digue_kossa"]


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	state.flags = {"prologue.fini": true, "chapitre1.fini": true, "chapitre2.fini": true}
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func test_each_place_has_its_own_pieces() -> void:
	for id in PLACES:
		var models: Array[String] = []
		for prop: Dictionary in RoomLayout.load_place(id).data.get("props", []):
			models.append(str(prop.model).get_file().get_basename())
		for piece: String in PIECES[id]:
			assert_has(models, piece, "%s : %s posé" % [id, piece])
			assert_true(_piece_exists(piece), piece)


func test_each_place_has_its_own_ground() -> void:
	for id in PLACES:
		var surfaces: Dictionary = RoomLayout.load_place(id).data.get("surfaces", {})
		var painted := 0
		for key: String in surfaces:
			var albedo := str((surfaces[key] as Dictionary).get("albedo", ""))
			if albedo.begins_with("res://assets/decor/chapitre3/") \
					or albedo.begins_with("res://assets/decor/chapitre4/"):
				assert_true(ResourceLoader.exists(albedo), albedo)
				painted += 1
		assert_gt(painted, 0, "%s : au moins une surface peinte pour le lot B2" % id)


func test_every_place_builds_its_lines() -> void:
	for id in PLACES:
		var place := await _place(id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		assert_eq(place.get_node("Salle/Batisses").get_child_count(), data.get("batisses", []).size(),
			"%s : une bâtisse par ligne" % id)
		place.free()


func test_outdoor_places_are_calibrated_on_their_target() -> void:
	for id in CALIBRATED:
		var block: Dictionary = RoomLayout.load_place(id).data.get("climat", {})
		assert_false((block.get("etalonnage", {}) as Dictionary).is_empty(), "%s étalonné" % id)


func test_nothing_solid_on_a_passage_point() -> void:
	for id in PLACES:
		var place := await _place(id)
		var points := _passage_points(id)
		points.append(Vector2(place.layout.spawn.x, place.layout.spawn.z))
		for shape in _solid_shapes(place):
			for point in points:
				assert_false(_overlaps(shape, point, CLEARANCE), "%s : %s sur le point %s" % [id,
					shape.get_parent().name, point])
		place.free()


func test_battle_slots_are_clear() -> void:
	for id in PLACES:
		var place := await _place(id)
		var shapes := _solid_shapes(place)
		var path := "res://data/battle/placements/%s.json" % id
		if not FileAccess.file_exists(path):
			place.free()
			continue
		for encounter: Dictionary in DataFile.load_dict(path).get("rencontres", []):
			var field: Dictionary = encounter.terrain
			var centre := _xz(field.centre)
			var yaw := deg_to_rad(float(field.get("yaw_deg", 0.0)))
			for slot in BATTLE_SLOTS:
				var at := centre + slot.rotated(-yaw)
				for shape in shapes:
					assert_false(_overlaps(shape, at, FIGHTER_RADIUS), "%s, %s : %s sur la place %s"
						% [id, encounter.id, shape.get_parent().name, at])
		place.free()


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		var state := GameState.new()
		state.place = id
		var place := Place.create(state)
		add_child_autofree(place)
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
		place.free()


func _passage_points(id: String) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for trigger in StoryCatalog.triggers(id):
		points.append(_xz(trigger.get("position", [0.0, 0.0])))
	for actor in StoryCatalog.actors(id):
		points.append(_xz(actor.get("position", [0.0, 0.0])))
	for point in Harvest.points(RoomLayout.load_place(id).data):
		points.append(_xz(point.position))
	for find: Dictionary in RoomLayout.load_place(id).data.get("trouvailles", []):
		points.append(_xz(find.position))
	for bot in BOTS:
		for step: Dictionary in DataFile.load_dict(bot).get("etapes", []):
			if step.get("place", "") != id:
				continue
			for waypoint: Variant in step.get("waypoints", []):
				points.append(_xz(waypoint.position if waypoint is Dictionary else waypoint))
	return points


func _xz(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


## Les collisions des objets posés et des bâtisses du lieu.
func _solid_shapes(place: Place) -> Array[CollisionShape3D]:
	var shapes: Array[CollisionShape3D] = []
	for group in ["Salle/Objets", "Salle/Batisses"]:
		for body in place.get_node(group).get_children():
			for child in body.get_children():
				if child is CollisionShape3D:
					shapes.append(child)
	return shapes


## Vrai si le point (x, z), élargi de [param margin], touche la collision [param collider].
func _overlaps(collider: CollisionShape3D, point: Vector2, margin: float) -> bool:
	var local := collider.global_transform.affine_inverse() * Vector3(point.x,
		collider.global_position.y, point.y)
	if collider.shape is CylinderShape3D:
		var radius := (collider.shape as CylinderShape3D).radius
		return Vector2(local.x, local.z).length() < radius + margin
	var half := (collider.shape as BoxShape3D).size / 2.0
	return absf(local.x) < half.x + margin and absf(local.z) < half.z + margin


func _piece_exists(piece: String) -> bool:
	return ResourceLoader.exists("res://assets/decor/chapitre3/%s.glb" % piece) \
		or ResourceLoader.exists("res://assets/decor/chapitre4/%s.glb" % piece) \
		or ResourceLoader.exists("res://assets/decor/marais/%s.glb" % piece) \
		or ResourceLoader.exists("res://assets/decor/source/%s.glb" % piece)
