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
			assert_not_null(_painting(mesh.material_override), "%s : %s est peint" % [id, path])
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
		var bodies := place.get_node("Salle/Objets").get_children()
		if place.has_node("Salle/Dehors"):
			bodies.append_array(place.get_node("Salle/Dehors").find_children("*", "StaticBody3D", false, false))
		for body: Node3D in bodies:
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


## La porte du fleuve s'ouvre sur l'eau : la baie se voit, mais le mur retient toujours (le bug :
## l'arche était plaquée sur un mur plein).
func test_river_gate_is_open_to_the_eye_and_closed_to_the_feet() -> void:
	var place := _place("jardins_fleuve")
	var wall := place.get_node("Salle/MurNord")
	var arch := place.layout.data.props[0] as Dictionary
	var eye := Vector3(arch.position[0], 1.6, -8.0) - (wall as Node3D).position
	var mesh := (wall.get_child(0) as MeshInstance3D).mesh.generate_triangle_mesh()
	assert_true(mesh.intersect_ray(eye, Vector3.FORWARD).is_empty(), "rien ne bouche l'arche")
	assert_false(mesh.intersect_ray(eye + Vector3.RIGHT * 4.0, Vector3.FORWARD).is_empty(),
		"le mur reste de chaque côté")
	assert_eq((_collider(wall).shape as BoxShape3D).size.x, place.layout.size.x + 1.0,
		"la collision du mur reste entière")
	assert_not_null(place.get_node_or_null("Salle/EauVive/fleuve"), "le fleuve est derrière")


## La forêt n'est plus une image sur un mur : ses murs retiennent sans se voir, et de vrais arbres
## tiennent derrière sur plusieurs plans.
func test_forest_walls_hold_without_being_seen() -> void:
	var place := _place("foret_fleuve")
	for id in ["MurNord", "MurSud", "MurOuest", "MurEst"]:
		var wall := place.get_node("Salle/" + id)
		assert_false((wall.get_child(0) as MeshInstance3D).visible, "%s ne se voit pas" % id)
		assert_not_null(_collider(wall), "%s retient" % id)
	for plan in ["premier_plan", "second_plan", "troisieme_plan"]:
		assert_gt((place.get_node("Salle/Dehors/" + plan) as MultiMeshInstance3D).multimesh.instance_count,
			5, plan)


## Les deux lieux de la fuite ont leur ciel de nuit peint et la lune.
func test_escape_has_a_painted_night_sky() -> void:
	for id: String in ["jardins_fleuve", "foret_fleuve"]:
		var place := _place(id)
		var world := place.get_node("Lumieres/Ambiance") as WorldEnvironment
		var sky := world.environment.sky.sky_material as ShaderMaterial
		assert_not_null(sky, "%s : ciel peint" % id)
		assert_true(sky.get_shader_parameter("a_peinture") and sky.get_shader_parameter("a_lune"), id)
		assert_lt((sky.get_shader_parameter("astre_direction") as Vector3).z, -0.9, "%s : lune au nord" % id)
		place.free()


## Second tour de critique : la nuit reste une nuit. L'eau ne passe pas la lune en clarté, la lune
## est petite, et rien ne garde le vert vif du plein jour.
func test_night_keeps_its_values() -> void:
	for id: String in ["jardins_fleuve", "foret_fleuve"]:
		var place := _place(id)
		var world := place.get_node("Lumieres/Ambiance") as WorldEnvironment
		var sky := world.environment.sky.sky_material as ShaderMaterial
		assert_lt(float(sky.get_shader_parameter("lune_rayon")), 0.03, "%s : petite lune" % id)
		var river := place.get_node("Salle/EauVive/fleuve") as MeshInstance3D
		var water := river.material_override as ShaderMaterial
		assert_lt(float(water.get_shader_parameter("moon_path")),
			float(sky.get_shader_parameter("lune_eclat")), "%s : reflet sous la valeur de la lune" % id)
		assert_gt(float(water.get_shader_parameter("moon_edge")), 0.995, "%s : traînée étroite" % id)
		for prop: Dictionary in place.layout.data.props:
			if str(prop.model).get_file() in ["fougere.glb", "palmier.glb"]:
				assert_true(prop.has("tint"), "%s : %s teinté de nuit" % [id, prop.id])
		place.free()


## Les soldats de la porte ont une lumière chaude devant eux, sans ombre ni flamme de plus.
func test_gate_soldiers_are_lit_from_the_front() -> void:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.flags = {"eclairage": "nuit"}
	var place := Place.create(state)
	add_child_autofree(place)
	var found := 0
	for light in place.get_node("Lumieres").find_children("Torche*", "OmniLight3D", true, false):
		var at := (light as OmniLight3D).position
		if absf(at.x) < 3.0 and at.z > -10.0:
			found += 1
			assert_false(bool(light.get_meta("casts_shadow")), "sans ombre")
			assert_gt(light.light_color.r, light.light_color.b, "chaude")
	assert_eq(found, 2, "un appoint par soldat")


## Le sentier de la forêt va jusqu'à l'eau pour l'œil, mais le tracé reste dans le lieu.
func test_forest_path_reaches_the_water() -> void:
	var worn: Dictionary = RoomLayout.load_place("foret_fleuve").data.trace.usure
	assert_lt(TrailBuilder.beyond(Vector2(-4.1, -21.0), worn), 0.0, "terre battue jusqu'à la rive")
	assert_eq(TrailBuilder.beyond(Vector2(-4.1, -21.0), {}), INF, "rien sans le réglage")


## Texture peinte d'un sol ou d'un mur : matériau simple, ou sol usé d'un lieu tracé.
func _painting(material: Material) -> Texture2D:
	if material is ShaderMaterial:
		return (material as ShaderMaterial).get_shader_parameter("prairie_texture")
	return (material as StandardMaterial3D).albedo_texture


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
