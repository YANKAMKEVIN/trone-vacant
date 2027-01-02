class_name DialogueLens
extends RefCounted
## Outils de caméra de [DialogueStaging], sans état : fondu entre deux plans, respiration, flou
## d'arrière-plan des plans serrés, plan d'insert sur un objet du lieu et rayon de visibilité.

## Haut du panneau de dialogue en coordonnées d'écran (−1 en bas, 1 en haut), menton sous les
## yeux en mètres, et distance au-delà de laquelle un plan n'est plus un plan de visage.
const PANEL_TOP := -0.2
const CHIN_BELOW_EYES := 0.13
const PANEL_MARGIN := 0.06
const FACE_SHOT_MAX := 5.0


## Une composition locale doit être appliquée même après une réplique tenue.
static func line_move(move: Dictionary, step: Dictionary) -> Dictionary:
	if bool(step.get("coupe_camera", false)):
		move = move.merged({"coupe": true, "duree": 0.0, "garde": false}, true)
	if not step.has("cadrage"): return move
	return move.merged({"cadrage": clampf(float(step.cadrage), 0.0, 0.45), "garde": false}, true)


## Le cadrage par réplique conserve l'œil et le champ : seuls les sujets remontent ou descendent.
static func line_frame(pose: Dictionary, face: Vector3, other: Vector3, kind: String, move: Dictionary) -> Dictionary:
	if not move.has("cadrage"): return pose
	var subject := (face + other) * 0.5 if kind == "large" else face
	return pose.merged({"vise": DialogueFrame.aim_for(pose.oeil, subject, float(pose.fov), float(move.cadrage))}, true)


## Pose entre [param a] et [param b] à l'avancement [param k] (0 à 1) : œil, visée et champ.
static func blend(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var at := ShotPlan.pose(a.oeil, a.vise, b.oeil, b.vise, k)
	at["fov"] = lerpf(float(a.fov), float(b.fov), smoothstep(0.0, 1.0, k))
	return at


## Léger flottement de la caméra à l'instant [param time] (nul en « mouvements réduits »).
static func breath(settings: Dictionary, time: float, reduced_motion: bool) -> Vector3:
	if reduced_motion:
		return Vector3.ZERO
	var data: Dictionary = settings.get("respiration", {})
	var amp := float(data.get("amplitude", 0.0))
	var w := TAU / maxf(float(data.get("periode", 6.0)), 0.1)
	return Vector3(cos(time * w * 0.7) * amp, sin(time * w) * amp, 0.0)


## Flou d'arrière-plan des plans serrés, aux niveaux listés dans `flou` (le haut : S24).
## [param context] sert à retrouver l'autoload Graphics.
static func set_focus(context: Node, camera: Camera3D, settings: Dictionary, kind: String,
		face: Vector3) -> void:
	var data: Dictionary = settings.get("flou", {})
	var graphics := context.get_node_or_null("/root/Graphics")
	var tier := str(graphics.get("tier")) if graphics != null else ""
	if not kind in DialogueCut.TIGHT or not tier in (data.get("niveaux", []) as Array):
		camera.attributes = null
		return
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = true
	attrs.dof_blur_far_distance = camera.global_position.distance_to(face) + float(data.get("derriere", 1.2))
	attrs.dof_blur_far_transition = float(data.get("fondu", 3.0))
	attrs.dof_blur_amount = float(data.get("force", 0.06))
	camera.attributes = attrs


## De combien de mètres baisser la visée de [param pose] pour que le menton du visage en
## [param face] (hauteur des yeux) remonte au-dessus du panneau de dialogue ; 0 si la bouche est
## déjà lisible. Un visage hors cadre ou lointain n'est pas un plan de visage : rien à signaler.
static func panel_drop(pose: Dictionary, face: Vector3) -> float:
	var eye: Vector3 = pose.oeil
	var forward := ((pose.vise as Vector3) - eye).normalized()
	var right := forward.cross(Vector3.UP).normalized()
	var up := right.cross(forward)
	var to_face := face - eye
	var depth := to_face.dot(forward)
	if depth < 0.2 or depth > FACE_SHOT_MAX: return 0.0
	var half := depth * tan(deg_to_rad(float(pose.fov)) * 0.5)
	if absf(to_face.dot(right)) > half * 1.6 or to_face.dot(up) < -half: return 0.0
	var chin := (to_face.dot(up) - CHIN_BELOW_EYES) / half
	return 0.0 if chin >= PANEL_TOP else (PANEL_TOP + PANEL_MARGIN - chin) * half * eye.distance_to(pose.vise) / depth


## Pose du plan d'insert sur l'objet [param id] du lieu, vu du côté de [param face] ; vide si
## l'objet n'existe pas (le plan retombe alors sur un plan rapproché).
static func insert_pose(place: Place, settings: Dictionary, id: String, face: Vector3) -> Dictionary:
	var focus: Dictionary = {}
	var target: Node3D
	# Plusieurs tableaux persistants peuvent coexister (apprentis puis courrier).
	# Le dernier repère déclaré possède le cadrage, sans dépendre du nom auto du nœud.
	var takes := place.get_children()
	takes.reverse()
	for take: Node in takes:
		if not take is ScenePerformance: continue
		var staged := take.get_node_or_null("Reperes/" + id) as Node3D
		if staged != null:
			if staged.has_meta("camera_insert"):
				var drop := panel_drop(staged.get_meta("camera_insert"), face)
				if drop > 0.0: push_warning("Visage sous le panneau : prise %s insert %s baisser %.2f" % [(take as ScenePerformance).id, id, drop])
				return staged.get_meta("camera_insert")
			return DialogueInsert.clear_pose(_object_focus(staged).centre, float(_object_focus(staged).hauteur), face,
				(settings.get("plans", {}) as Dictionary).get("insert", {}),
				func(a: Vector3, b: Vector3) -> Dictionary: return _insert_ray(place, staged, a, b))
	for branch in ["Salle/Objets/", "Salle/Batisses/"]:
		var object := place.get_node_or_null(branch + id) as Node3D
		if object != null:
			if object.has_meta("camera_insert"): return object.get_meta("camera_insert")
			focus = _object_focus(object)
			target = object
			break
	if focus.is_empty():
		focus = DialogueInsert.focus(place.layout.data.get("props", []), id)
	if focus.is_empty():
		push_warning("Plan d'insert : objet « %s » inconnu dans %s" % [id, place.layout.id])
		return {}
	return DialogueInsert.clear_pose(focus.centre, float(focus.hauteur), face,
		(settings.get("plans", {}) as Dictionary).get("insert", {}),
		func(a: Vector3, b: Vector3) -> Dictionary: return _insert_ray(place, target, a, b))


## Les pièces régionales légères n'ont pas la boîte de décoration « size » ; mesurer leur vrai modèle.
static func _object_focus(object: Node3D) -> Dictionary:
	if object.has_meta("size"):
		return DialogueInsert.live_focus(object)
	var bounds := PropPlacer.bounds(object)
	if bounds.size.y <= 0.001: return {}
	return {"centre": object.to_global(bounds.get_center()),
		"hauteur": bounds.size.y * object.global_basis.y.length()}


static func _insert_ray(place: Place, target: Node3D, from: Vector3, to: Vector3) -> Dictionary:
	if not place.is_inside_tree(): return {}
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	if target != null and target.has_meta("geste_insert"):
		query.exclude = [place.player.get_rid()]
	# La collision de l'objet ne masque pas sa propre surface ; murs et autres piles restent testés.
	if target is CollisionObject3D:
		query.exclude = [(target as CollisionObject3D).get_rid()]
	return place.get_world_3d().direct_space_state.intersect_ray(query)


## Premier obstacle entre [param from] et [param to] (vide si rien), les corps de [param bodies]
## et le héros exclus ; [param sight] écarte ce qui ne masque pas le regard.
static func ray(place: Place, bodies: Dictionary, sight: DialogueSight, from: Vector3,
		to: Vector3) -> Dictionary:
	var space := place.get_world_3d().direct_space_state if place.is_inside_tree() else null
	if space == null:
		return {}
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var skip: Array[RID] = [place.player.get_rid()]
	var ignored: Array[Node3D] = [place.player]
	for id: String in bodies:
		var frame: Variant = (bodies[id] as Dictionary).get("frame")
		if not is_instance_valid(frame):
			continue
		ignored.append(frame)
		var body: Variant = (bodies[id] as Dictionary).get("body")
		if body is CollisionObject3D:
			skip.append((body as CollisionObject3D).get_rid())
	query.exclude = skip
	return StagingCast.clear_ray(place, from, to, sight.hit(place, from, to, space.intersect_ray(query), ignored))


## Un interlocuteur au sol se filme en plongée, pas avec un objectif posé dans les dalles.
## Les candidats du dégagement gardent cette hauteur ; les autres dialogues restent inchangés.
static func clear_above_ground(place: Place, pose: Dictionary, face: Vector3, kind: String,
		other: Vector3, side: float, settings: Dictionary, cast_ray: Callable) -> Dictionary:
	var config: Dictionary = settings
	var floor_y: float = place.layout.ground_y(face.x, face.z)
	if kind in DialogueCut.TIGHT and face.y - floor_y < .65:
		config = settings.duplicate(true)
		var lens: Dictionary = config.plans[kind]
		lens.hauteur = maxf(float(lens.get("hauteur", 0.0)), 1.6)
		lens.distance = minf(float(lens.get("distance", 1.5)), 1.0)
		lens.fov_deg = maxf(float(lens.get("fov_deg", 34.0)), 38.0)
		pose = DialogueFrame.frame(kind, face, other, side, config.plans)
	return DialogueClearance.solve(pose, face, kind, other, side, config, cast_ray)
