extends GutTest
## Les six lieux du prologue, peints d'après leurs images cibles : objets posés, textures,
## ciel des lieux ouverts, budget de chaque niveau, et rien de solide sur un point de passage
## (déclencheurs, acteurs, cachettes, sorties, chemin du bot).

const PLACES: Array[String] = ["appartements_aube", "grande_cour", "couloir_servantes",
	"jardins_fleuve", "foret_fleuve", "portes_veilleuses"]
## Marge autour d'un point de passage : le rayon du joueur et un peu de jeu.
const CLEARANCE: float = 0.3


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = RoomLayout.load_place(place_id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	return place


func test_every_place_is_painted() -> void:
	for id in PLACES:
		var place := _place(id)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		for path in ["Salle/Sol", "Salle/MurNord", "Salle/MurEst"]:
			var mesh := place.get_node(path).get_child(0) as MeshInstance3D
			var material := mesh.material_override as StandardMaterial3D
			assert_not_null(material.albedo_texture, "%s : %s est peint" % [id, path])
		var open := data.has("ciel")
		assert_eq(place.get_node_or_null("Salle/Plafond") == null, open, "%s : plafond" % id)
		var environment := (place.get_node("Lumieres/Ambiance") as WorldEnvironment).environment
		assert_eq(environment.background_mode == Environment.BG_SKY, open, "%s : ciel" % id)
		place.free()


func test_no_prop_blocks_a_passage_point() -> void:
	for id in PLACES:
		var place := _place(id)
		var points := _passage_points(id)
		points.append(Vector2(place.layout.spawn.x, place.layout.spawn.z))
		for body: Node3D in place.get_node("Salle/Objets").get_children():
			var shape := _collider(body)
			if shape == null:
				continue
			for point in points:
				assert_false(_overlaps(body, shape, point), "%s : %s sur le point %s" % [id, body.name,
					point])
		place.free()


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		var place := _place(id)
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier,
				stats])
		place.free()


## Positions au sol que le joueur doit pouvoir atteindre dans [param id].
func _passage_points(id: String) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for trigger in StoryCatalog.triggers(id):
		points.append(_xz(trigger.get("position", [0.0, 0.0])))
	for actor in StoryCatalog.actors(id):
		points.append(_xz(actor.get("position", [0.0, 0.0])))
	var stealth_path := "res://data/recit/discretion/%s.json" % id
	if FileAccess.file_exists(stealth_path):
		var stealth := DataFile.load_dict(stealth_path)
		for spot: Dictionary in stealth.get("cachettes", []):
			points.append(_xz(spot.position))
		points.append(_xz(stealth.get("sortie", {}).get("position", [0.0, 0.0])))
	for step: Dictionary in DataFile.load_dict("res://data/bot/prologue.json").get("etapes", []):
		if step.get("place", "") != id:
			continue
		for waypoint: Variant in step.get("waypoints", []):
			points.append(_xz(waypoint.position if waypoint is Dictionary else waypoint))
	return points


func _xz(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


func _collider(body: Node3D) -> CollisionShape3D:
	for child in body.get_children():
		if child is CollisionShape3D:
			return child
	return null


## Vrai si le point (x, z), élargi de [constant CLEARANCE], touche la collision de l'objet.
func _overlaps(body: Node3D, collider: CollisionShape3D, point: Vector2) -> bool:
	var local := body.global_transform.affine_inverse() * Vector3(point.x, 0.1, point.y)
	if collider.shape is CylinderShape3D:
		var radius := (collider.shape as CylinderShape3D).radius
		return Vector2(local.x, local.z).length() < radius + CLEARANCE
	var half := (collider.shape as BoxShape3D).size / 2.0
	return absf(local.x) < half.x + CLEARANCE and absf(local.z) < half.z + CLEARANCE
