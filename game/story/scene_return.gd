class_name SceneReturn
extends RefCounted
## Marque de fin de scène : au retour en jeu, la caméra d'exploration regarde un point choisi
## (`retours` de interpretation_3d.json) au lieu de garder l'angle hérité du dialogue.


## Lacet de caméra qui regarde [param toward] depuis [param from] ; INF sans marque.
static func yaw_for(scene_id: String, from: Vector2, marks: Dictionary) -> float:
	var mark: Dictionary = marks.get(scene_id, {})
	var point: Array = mark.get("vers", [])
	if point.size() < 2: return INF
	var toward := Vector2(float(point[0]), float(point[1]))
	if toward.distance_to(from) < 0.05: return INF
	return PlayerMotor.facing_yaw(toward - from)


static func apply(d: StoryDirector, scene_id: String) -> void:
	if d.place == null or d.place.camera_rig == null or d.place.player == null: return
	var marks: Dictionary = DataFile.load_dict(ScenePerformance.STORY_PATH).get("retours", {})
	if d.staging != null: d.staging.cut_return = bool((marks.get(scene_id, {}) as Dictionary).get("coupe", false))
	var companion := str((marks.get(scene_id, {}) as Dictionary).get("compagnon", ""))
	preload("res://game/story/recruit_handoff_3d.gd").prepare(d.place, companion)
	var at := d.place.player.global_position
	var yaw := yaw_for(scene_id, Vector2(at.x, at.z), marks)
	if yaw == INF: return
	# Avant le retour au jeu : la caméra glisse ensuite vers ce lacet, dégagé des obstacles.
	d.place.camera_rig.yaw = wrapf(yaw, -PI, PI)
