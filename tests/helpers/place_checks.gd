class_name PlaceChecks
extends RefCounted
## Contrôles communs aux lieux d'un chapitre (le chapitre 4 et les suivants) : points de passage
## (déclencheurs, acteurs, récolte, trouvailles, chemin du bot), collisions des objets et des
## bâtisses, places des combattants autour d'un terrain de combat.

const CLEARANCE: float = 0.3
## Places des combattants autour du centre du terrain (BattleStage.layout : trois alliés, trois
## ennemis devant, deux derrière), et la place qu'il leur faut.
const BATTLE_SLOTS: Array[Vector2] = [Vector2(-2.1, 1.2), Vector2(-3.0, -0.2), Vector2(-3.9, -1.6),
	Vector2(2.1, 1.4), Vector2(3.0, 0.0), Vector2(3.9, -1.4), Vector2(3.7, -0.4), Vector2(4.6, -1.8)]
const FIGHTER_RADIUS: float = 0.6


## Points où le joueur doit pouvoir se tenir dans le lieu [param id] ; [param bot_path] : le
## parcours du bot du chapitre (vide = aucun).
static func passage_points(id: String, bot_path: String = "") -> Array[Vector2]:
	var points: Array[Vector2] = []
	var data := RoomLayout.load_place(id).data
	for trigger in StoryCatalog.triggers(id):
		points.append(xz(trigger.get("position", [0.0, 0.0])))
	for actor in StoryCatalog.actors(id):
		points.append(xz(actor.get("position", [0.0, 0.0])))
	for point in Harvest.points(data):
		points.append(xz(point.position))
	for find: Dictionary in data.get("trouvailles", []):
		points.append(xz(find.position))
	var spawn: Vector3 = RoomLayout.load_place(id).spawn
	points.append(Vector2(spawn.x, spawn.z))
	if bot_path.is_empty() or not FileAccess.file_exists(bot_path):
		return points
	for step: Dictionary in DataFile.load_dict(bot_path).get("etapes", []):
		if step.get("place", "") != id:
			continue
		for waypoint: Variant in step.get("waypoints", []):
			points.append(xz(waypoint.position if waypoint is Dictionary else waypoint))
	return points


## Places des combattants de chaque terrain de combat du lieu : {rencontre, point}.
static func battle_slots(id: String) -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	var path := "res://data/battle/placements/%s.json" % id
	if not FileAccess.file_exists(path):
		return slots
	for encounter: Dictionary in DataFile.load_dict(path).get("rencontres", []):
		var field: Dictionary = encounter.terrain
		var yaw := deg_to_rad(float(field.get("yaw_deg", 0.0)))
		for slot in BATTLE_SLOTS:
			slots.append({"rencontre": encounter.id, "point": xz(field.centre) + slot.rotated(-yaw)})
	return slots


static func xz(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


## Les collisions des objets posés et des bâtisses du lieu.
static func solid_shapes(place: Place) -> Array[CollisionShape3D]:
	var shapes: Array[CollisionShape3D] = []
	for group in ["Salle/Objets", "Salle/Batisses"]:
		for body in place.get_node(group).get_children():
			for child in body.get_children():
				if child is CollisionShape3D:
					shapes.append(child)
	return shapes


## Vrai si le point (x, z), élargi de [param margin], touche la collision [param collider].
static func overlaps(collider: CollisionShape3D, point: Vector2, margin: float) -> bool:
	var local := collider.global_transform.affine_inverse() * Vector3(point.x,
		collider.global_position.y, point.y)
	if collider.shape is CylinderShape3D:
		var radius := (collider.shape as CylinderShape3D).radius
		return Vector2(local.x, local.z).length() < radius + margin
	var half := (collider.shape as BoxShape3D).size / 2.0
	return absf(local.x) < half.x + margin and absf(local.z) < half.z + margin
