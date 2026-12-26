class_name DialogueLens
extends RefCounted
## Outils de caméra de [DialogueStaging], sans état : fondu entre deux plans, respiration, flou
## d'arrière-plan des plans serrés, plan d'insert sur un objet du lieu et rayon de visibilité.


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


## Pose du plan d'insert de la réplique [param step] : son « cadrage » écrit (plan fixe : ce que
## disent les images quand personne n'est à filmer), sinon l'« objet » du lieu vu du côté de
## [param face] ; vide si l'objet n'existe pas (le plan retombe alors sur un plan rapproché).
static func insert_pose(place: Place, settings: Dictionary, step: Dictionary, face: Vector3) -> Dictionary:
	var fixed := DialogueInsert.fixed(step.get("cadrage", {}),
		(settings.get("plans", {}) as Dictionary).get("insert", {}), place.player.global_position)
	if not fixed.is_empty():
		return fixed
	var id := str(step.get("objet", ""))
	var focus := DialogueInsert.focus(place.layout.data.get("props", []), id)
	if focus.is_empty():
		push_warning("Plan d'insert : objet « %s » inconnu dans %s" % [id, place.layout.id])
		return {}
	return DialogueInsert.pose(focus.centre, float(focus.hauteur), face,
		(settings.get("plans", {}) as Dictionary).get("insert", {}))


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
		ignored.append((bodies[id] as Dictionary).frame)
		var body: Variant = (bodies[id] as Dictionary).get("body")
		if body is CollisionObject3D:
			skip.append((body as CollisionObject3D).get_rid())
	query.exclude = skip
	return sight.hit(place, from, to, space.intersect_ray(query), ignored)
