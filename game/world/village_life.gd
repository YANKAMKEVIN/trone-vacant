class_name VillageLife
extends Node3D
## Vie d'un lieu (`data/monde/habitants/<lieu>.json`) : habitants qui travaillent, vont et viennent selon
## le moment du jour, regardent passer le héros et le saluent ; enfants qui courent derrière lui ; zébus au
## pâturage, voiliers dans les tours, sons placés. Décor vivant : aucune collision, rien de sauvegardé.

const PATH: String = "res://data/monde/habitants/%s.json"
## Au-delà, un habitant n'est ni animé ni dessiné, selon le niveau (m) ; et combien au plus à la fois [D].
const REACH := {"haut": 52.0, "moyen": 34.0, "bas": 22.0}
const CROWD := {"haut": 16, "moyen": 9, "bas": 4}
## Le héros est remarqué, puis salué (m) ; un enfant le suit sur cette durée (s) [D].
const NOTICE: float = 7.0
const GREET: float = 3.4
const CHASE_TIME: float = 11.0
## Zone réservée aux combattants (m) ; les figurants restent visibles au-delà. [D]
const BATTLE_CLEARANCE: float = 12.0

var place: Place
var spec: Dictionary = {}
## Habitants : {id, body, model, pose, route, spec, usage, greeted, chase, at}.
var people: Array[Dictionary] = []
var herd: Array[Dictionary] = []
var birds: Array[TowerBird] = []
var _sounds: Array[Dictionary] = []
var _clock: float = 0.0
var _sort: float = 0.0


static func attach(target: Place) -> VillageLife:
	if not FileAccess.file_exists(PATH % target.layout.id):
		return null
	var life := VillageLife.new()
	life.name = "Vie"
	life.place = target
	life.spec = DataFile.load_dict(PATH % target.layout.id)
	target.add_child(life)
	return life


func _ready() -> void:
	var moment := str(place.climate.get("moment", "jour"))
	for entry: Dictionary in spec.get("habitants", []):
		if moment in (entry.get("moments", [moment]) as Array):
			_add_person(entry)
	for group: Dictionary in spec.get("troupeaux", []):
		_add_herd(group, moment)
	for nest: Dictionary in spec.get("voiliers", []):
		var spots: Array[Vector3] = []
		for p: Array in nest.perchoirs:
			spots.append(Vector3(p[0], place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2]))
		for i in int(nest.get("nombre", 1)):
			var bird := TowerBird.create(spots, place.player, hash(str(nest.id)) + i)
			add_child(bird)
			birds.append(bird)
	for sound: Dictionary in spec.get("sons", []):
		if moment in (sound.get("moments", [moment]) as Array):
			_add_sound(sound)


func _process(delta: float) -> void:
	_clock += delta
	var hero := place.player.global_position
	var flat := Vector2(hero.x, hero.z)
	_sort += delta
	if _sort > 0.5:
		_sort = 0.0
		choose(flat)
		_follow_sounds()
	var camera := get_viewport().get_camera_3d()
	for person in people:
		var body := person.body as Node3D
		if body.visible:
			_live(person, delta, flat)
			var seen := camera == null or camera.is_position_in_frustum(body.global_position + Vector3.UP)
			(person.pace as CrowdPace).step(delta, (person.at as Vector2).distance_to(flat), seen)
	for beast in herd:
		_graze(beast, delta, flat)


## Garde visibles les plus proches de [param hero], dans la limite du niveau.
func choose(hero: Vector2) -> void:
	var tier := Graphics.tier if REACH.has(Graphics.tier) else "moyen"
	for person in people:
		var activity: Dictionary = (person.spec as Dictionary).duplicate()
		for rule: Dictionary in (person.spec as Dictionary).get("activites", []):
			if StoryScene.holds(str(rule.get("si", "")), place.state.flags):
				activity.merge(rule, true)
				break
		person["activity"] = activity
	var near := people.filter(func(p: Dictionary) -> bool:
		return ((p.at as Vector2).distance_to(hero) < float(REACH[tier]) and
			StoryScene.holds(str((p.spec as Dictionary).get("si", "")), place.state.flags)))
	var field := place.get_node_or_null("Rencontres") as EncounterField
	var arena := Vector2.INF
	if field != null and field.busy and is_instance_valid(field.battle_scene):
		var origin := field.battle_scene.stage.global_position
		arena = Vector2(origin.x, origin.z)
		near = near.filter(func(p: Dictionary) -> bool:
			return (p.at as Vector2).distance_to(arena) > BATTLE_CLEARANCE)
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a.at as Vector2).distance_squared_to(hero) < (b.at as Vector2).distance_squared_to(hero))
	near = near.slice(0, int(CROWD[tier]))
	# Une cérémonie dispose déjà de ses témoins : les travailleurs du décor cèdent la place
	# avant l'ouverture filmée, sans faire disparaître les acteurs qui prennent la parole.
	var yield_when := str(spec.get("cede_la_place_si", ""))
	if not yield_when.is_empty() and StoryScene.holds(yield_when, place.state.flags):
		near.clear()
	for person in people:
		var shown := person in near
		var body := person.body as Node3D
		if body.visible != shown:
			body.visible = shown
			body.process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
		# Un figurant écarté du combat ne revient pas au tri suivant sur un autre point de sa ronde.
		var cleared := arena != Vector2.INF and (person.at as Vector2).distance_to(arena) <= BATTLE_CLEARANCE
		if not shown and person.route != null and not cleared:
			person.at = (person.route as VillagerRoute).sample(_clock + float(person.shift)).position


func _add_person(entry: Dictionary) -> void:
	var model := CharacterModel.create(str(entry.corps))
	if model == null:
		return
	var body := Node3D.new()
	body.name = "Habitant_" + str(entry.id)
	add_child(body)
	body.add_child(model)
	for mesh: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		if Graphics.model_detail() != ModelVariants.HIGH:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var route: VillagerRoute = VillagerRoute.create(entry) if entry.has("trajet") else null
	var at := route.points[0] if route != null else Vector2(entry.position[0], entry.position[1])
	var person := {"id": str(entry.id), "body": body, "model": model, "pose": WorkPose.attach(model.skeleton, str(entry.id)),
		"route": route, "spec": entry, "usage": "", "greeted": false, "chase": 0.0, "at": at,
		"pace": CrowdPace.take(model, people.size()),
		"shift": float(hash(str(entry.id)) % 600) / 10.0, "yaw": deg_to_rad(float(entry.get("orientation_deg", 0.0)))}
	if str(entry.get("geste", "")) == "piler":
		HeldPestle.attach(body, model.skeleton)
	people.append(person)
	_stand(person, person.yaw)
	body.visible = false
	body.process_mode = Node.PROCESS_MODE_DISABLED


func _live(person: Dictionary, delta: float, hero: Vector2) -> void:
	var entry: Dictionary = person.get("activity", person.spec)
	var away := (person.at as Vector2).distance_to(hero)
	var gesture := str(entry.get("geste", ""))
	var usage := "idle"
	var yaw: float = person.yaw
	var rate := 1.0
	var chasing := bool(entry.get("suit", false)) and _chase(person, delta, hero, away)
	if chasing:
		usage = "walk" if away > 2.4 else "idle"
		rate = 1.9
		gesture = "" if usage == "walk" else "saluer"
		yaw = _heading(hero - (person.at as Vector2), yaw)
	elif person.route != null and not bool(entry.get("arrete", false)):
		if not (away < GREET and bool(entry.get("poli", true))):
			person.shift = float(person.shift) + delta
		var now := (person.route as VillagerRoute).sample(float(person.shift))
		person.at = (person.at as Vector2).move_toward(now.position, delta * 3.0)
		var walking := bool(now.marche) and not (away < GREET and bool(entry.get("poli", true)))
		usage = "walk" if walking else "idle"
		rate = (person.route as VillagerRoute).speed / 1.25
		if walking:
			yaw = _heading(now.direction, yaw)
			gesture = str(entry.get("geste_marche", ""))
	var watching := away < NOTICE and usage == "idle"
	if away < GREET and not person.greeted and usage == "idle" and bool(entry.get("poli", true)):
		person.greeted = true
		person["bonjour"] = 2.2
	elif away > NOTICE * 2.0:
		person.greeted = false
	if float(person.get("bonjour", 0.0)) > 0.0:
		person["bonjour"] = float(person.bonjour) - delta
		gesture = "saluer"
	person.yaw = lerp_angle(float(person.yaw), yaw, clampf(delta * 6.0, 0.0, 1.0)) if usage == "walk" or chasing else person.yaw
	var pose := person.pose as WorkPose
	if pose != null:
		pose.gesture = gesture
		pose.look = clampf(angle_difference(float(person.yaw), _heading(hero - (person.at as Vector2), 0.0)), -1.1, 1.1) if watching else 0.0
	if usage != str(person.usage):
		person.usage = usage
		(person.model as CharacterModel).play(usage)
	if (person.model as CharacterModel).player != null:
		(person.model as CharacterModel).player.speed_scale = rate if usage == "walk" else 1.0
	_stand(person, person.yaw)


## Un enfant suit le héros quelques secondes, puis retourne jouer ; vrai tant qu'il le suit.
func _chase(person: Dictionary, delta: float, hero: Vector2, away: float) -> bool:
	var home := (person.route as VillagerRoute).points[0] if person.route != null else Vector2(person.spec.position[0], person.spec.position[1])
	if float(person.chase) <= 0.0:
		person.chase = minf(float(person.chase) + delta, 0.0)
		if away < NOTICE and float(person.chase) == 0.0 and home.distance_to(hero) < 18.0:
			person.chase = CHASE_TIME
		return false
	person.chase = float(person.chase) - delta
	if float(person.chase) <= 0.0:
		person.chase = -14.0  # il souffle avant de recommencer
		return false
	if away > 2.4:
		person.at = (person.at as Vector2).move_toward(hero, delta * 2.6)
	return true


static func _heading(direction: Vector2, fallback: float) -> float:
	return atan2(-direction.x, -direction.y) if direction.length() > 0.01 else fallback


func _stand(person: Dictionary, yaw: float) -> void:
	var at: Vector2 = person.at
	(person.body as Node3D).position = Vector3(at.x, place.layout.ground_y(at.x, at.y), at.y)
	(person.body as Node3D).rotation.y = yaw


func _add_herd(group: Dictionary, moment: String) -> void:
	var centre: Array = (group.get("moments", {}) as Dictionary).get(moment, group.centre)
	# Une place de moment peut resserrer le troupeau : [x, z, rayon] (l'enclos).
	var room := float(centre[2]) if centre.size() > 2 else float(group.rayon)
	for i in int(group.nombre):
		var turn := TAU * i / float(group.nombre) + 0.6
		var home := Vector2(centre[0], centre[1]) + Vector2.from_angle(turn) * room * (0.45 + 0.4 * float(i % 2))
		var mind := FaunaMind.create(home, {"fuite": 1.9, "pature": room * 0.3, "vitesse": [0.55, 1.3]}, hash(str(group.id)) + i)
		var piece := LivingPiece.create(str(group.piece), i * 37)
		piece.scale = Vector3.ONE * (float(group.get("taille", 1.0)) * (1.0 - 0.07 * (i % 3)))
		add_child(piece)
		herd.append({"piece": piece, "mind": mind, "last": home})


func _graze(beast: Dictionary, delta: float, hero: Vector2) -> void:
	var mind := beast.mind as FaunaMind
	var piece := beast.piece as LivingPiece
	if mind.position.distance_to(hero) > 70.0 and piece.position != Vector3.ZERO:
		return
	mind.step(delta, hero)
	var pace := mind.position.distance_to(beast.last) / maxf(delta, 0.001)
	beast.last = mind.position
	piece.position = Vector3(mind.position.x, place.layout.ground_y(mind.position.x, mind.position.y), mind.position.y)
	piece.rotation.y = mind.heading + PI
	piece.walk(delta, pace)


func _add_sound(sound: Dictionary) -> void:
	var player := Audio.make_player_3d(str(sound.son))
	if player == null:
		return
	var at: Array = sound.position
	player.position = Vector3(at[0], place.layout.ground_y(at[0], at[1]) + 1.2, at[1])
	if sound.has("si"):
		player.autoplay = false
		_sounds.append({"player": player, "si": str(sound.si)})
	add_child(player)
	_follow_sounds()


## Une pompe à sec reste silencieuse ; son activité sonore reprend avec son cristal.
func _follow_sounds() -> void:
	for sound in _sounds:
		var player := sound.player as AudioStreamPlayer3D
		var on := StoryScene.holds(str(sound.si), place.state.flags)
		if on and not player.playing:
			player.play()
		elif not on and player.playing:
			player.stop()
