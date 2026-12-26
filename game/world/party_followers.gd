class_name PartyFollowers
extends Node3D
## Les compagnons de l'équipe active marchent derrière le héros en exploration (étude « face à
## Expedition 33 » : « c'est ce qui donne l'impression d'une équipe »). Ils suivent ses pas
## ([FollowTrail]), sans collision (ils ne bloquent ni le héros ni un passage), jouent marche
## ou course au rythme de leur vitesse réelle, et s'effacent quand le héros s'efface (combat sur
## place) ou quand le récit pose déjà le même personnage dans le lieu.

## Au-dessus du relief de plus que cela (m), le héros n'était plus au sol (rebord, saut).
const HIGH_STEP: float = 0.25
## Marge de vitesse des compagnons sur le héros lancé (m/s) [D].
const CATCH_UP: float = 0.9

## Un suiveur : {id, figure, body: Node3D, model: CharacterModel, speed, yaw, gait}.
var followers: Array[Dictionary] = []
var trail: FollowTrail = FollowTrail.load_default()
var place: Place
var _turn: float = 9.0
var _run_from: float = 2.3
var _max_speed: float = trail.max_speed
var _speaker_id: String = ""

## Foulées mesurées par modèle et par clip (m par seconde de clip) : mesurées une fois.
static var _natural: Dictionary = {}


## Pose les suiveurs de [param target] (aucun si le héros est seul). Rend le nœud, ou null.
static func attach(target: Place) -> PartyFollowers:
	var ids := with_guests(target.state, companions(target.state.party,
		BattleCatalog.shared().fighters, FollowTrail.load_default().max_followers))
	if ids.is_empty() and target.state.party.reserve.is_empty():
		return null
	var node := PartyFollowers.new()
	node.name = "Compagnons"
	node.place = target
	target.add_child(node)
	for id in ids:
		node._add(id)
	node.snap()
	return node


## Compagnons à montrer : l'équipe active sans le chef, dans l'ordre, seulement ceux qui ont
## un modèle, [param limit] au plus.
static func companions(party: PartyState, fighters: Dictionary, limit: int) -> Array[String]:
	var result: Array[String] = []
	for id in party.active:
		if id == party.chief or result.size() >= limit:
			continue
		var profile: Variant = fighters.get(id, {})
		var figure := str((profile as Dictionary).get("figure", "")) if profile is Dictionary else ""
		if figure != "" and CharacterModel.has_model(figure):
			result.append(id)
	return result


## Ajoute à [param ids] les compagnons de route du récit pour ce lieu (Ndèye aux Lacs) : ils
## marchent avec le héros sans faire partie de l'équipe, dans la limite des corps visibles.
static func with_guests(state: GameState, ids: Array[String]) -> Array[String]:
	var limit := FollowTrail.load_default().max_followers
	var fighters := BattleCatalog.shared().fighters
	for mate: Dictionary in StoryCatalog.travel_companions(state.place):
		var id := str(mate.get("id", ""))
		if ids.size() >= limit or id in ids or state.party.has_member(id): continue
		if not StoryScene.holds(str(mate.get("si", "")), state.flags): continue
		var figure := str((fighters.get(id, {}) as Dictionary).get("figure", ""))
		if figure != "" and CharacterModel.has_model(figure): ids.append(id)
	return ids


## La région reste chargée après un recrutement : ses corps suivent la nouvelle équipe.
static func refresh_in(target: Place) -> void:
	if target.followers == null:
		target.followers = attach(target)
	else:
		target.followers.refresh()


## Le locuteur passe dans les deux corps affichés, puis l’ordre normal revient en exploration.
static func focus_in(target: Place, who: String) -> bool:
	return target.followers.focus(who) if target.followers != null else false


func focus(who: String) -> bool:
	if who.is_empty():
		_speaker_id = ""
		refresh(false)
		return false
	if _shown_by_story(who):
		refresh(false)
		return false
	var profiles := BattleCatalog.shared().fighters
	for id: String in place.state.party.active + place.state.party.reserve:
		if id == place.state.party.chief: continue
		var profile: Dictionary = profiles.get(id, {})
		var figure := str(profile.get("figure", ""))
		if who not in [id, figure, str(profile.get("personnage_recit", id))]: continue
		if not CharacterModel.has_model(figure): return false
		if followers.any(func(f: Dictionary) -> bool: return str(f.id) == id): return false
		_speaker_id = id
		refresh(false)
		return true

	return false


func refresh(snap_all: bool = true) -> void:
	var wanted := with_guests(place.state,
		companions(place.state.party, BattleCatalog.shared().fighters, trail.max_followers))
	var travelling := place.state.party.active + place.state.party.reserve
	if _speaker_id in travelling and _speaker_id not in wanted and trail.max_followers > 0:
		if wanted.size() >= trail.max_followers: wanted.resize(trail.max_followers - 1)
		wanted.append(_speaker_id)
	var current := followers.map(func(f: Dictionary) -> String: return str(f.id))
	if current == wanted:
		for f: Dictionary in followers:
			(f.body as Node3D).visible = not _shown_by_story(str(f.figure))
		return
	for f: Dictionary in followers.duplicate():
		if str(f.id) not in wanted:
			(f.body as Node3D).hide()
			(f.body as Node).queue_free()
			followers.erase(f)
	for id: String in wanted:
		if not followers.any(func(f: Dictionary) -> bool: return str(f.id) == id):
			_add(id)
	followers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return wanted.find(str(a.id)) < wanted.find(str(b.id)))
	if snap_all:
		snap()
	else:
		for rank in followers.size():
			if str(followers[rank].id) not in current: _snap_one(rank)
	for f: Dictionary in followers:
		(f.body as Node3D).visible = not _shown_by_story(str(f.figure))


func _ready() -> void:
	var data := DataFile.load_dict(FollowTrail.PATH)
	_turn = float(data.get("virage", _turn))
	_run_from = float(data.get("course_des", _run_from))


func _add(id: String) -> void:
	var figure := str(BattleCatalog.shared().fighters.get(id, {}).get("figure", ""))
	var model := CharacterModel.create(figure)
	if model == null:
		return
	var body := Node3D.new()
	body.name = "Suiveur_" + id
	add_child(body)
	body.add_child(model)
	followers.append({"id": id, "figure": figure, "body": body, "model": model,
		"speed": 0.0, "yaw": 0.0, "gait": "idle"})


## Une prise dirige un compagnon visible : le suivi le lâche jusqu'à la fin du tableau.
func hold(who: String) -> Dictionary:
	for f: Dictionary in followers:
		var story_id := str(BattleCatalog.shared().fighters.get(str(f.id), {}).get("personnage_recit", f.id))
		if who in [str(f.id), str(f.figure), story_id] and (f.body as Node3D).is_visible_in_tree():
			f["tenu"] = true
			_set_gait(f, "idle", 0.0)
			return {"frame": f.model, "skeleton": (f.model as CharacterModel).skeleton, "model": f.model, "body": f.body}
	return {}


func release(body: Node3D) -> void:
	for f: Dictionary in followers:
		if f.body == body: f.erase("tenu")


## Remet chaque compagnon à sa place derrière le héros, sans marcher (arrivée, téléportation).
func snap() -> void:
	var hero := place.player
	var back := Vector3(sin(hero.facing), 0.0, cos(hero.facing))
	trail.reset(hero.global_position, back)
	for rank in followers.size(): _snap_one(rank)


func _snap_one(rank: int) -> void:
	var f: Dictionary = followers[rank]
	if f.has("tenu"): return
	var slot := _clear_slot(rank)
	(f.body as Node3D).global_position = _grounded(slot, slot.y)
	f.speed = 0.0
	f.yaw = place.player.facing
	(f.body as Node3D).rotation.y = f.yaw
	_set_gait(f, "idle", 0.0)


func _physics_process(delta: float) -> void:
	var hero := place.player
	visible = hero.visible
	if not visible:
		return
	# Les répliques cadrent des corps stables ; le rattrapage reprend après le panneau.
	if place.story != null and place.story.panel.visible:
		for f: Dictionary in followers:
			if f.has("tenu"): continue
			f.speed = 0.0
			if f.gait != "idle": _set_gait(f, "idle", 1.0)
			(f.body as Node3D).visible = not _shown_by_story(str(f.figure))
		return
	trail.record(hero.global_position)
	var hero_velocity := Vector2(hero.velocity.x, hero.velocity.z)
	# Quand Kamé lance sa course, ses compagnons forcent l'allure pour rester avec lui.
	trail.max_speed = maxf(_max_speed, hero_velocity.length() + CATCH_UP)
	for rank in followers.size():
		var f: Dictionary = followers[rank]
		if f.has("tenu"): continue
		var body: Node3D = f.body
		var goal := _clear_slot(rank)
		var aside := trail.make_way(body.global_position, hero.global_position, hero_velocity)
		if aside != body.global_position:
			goal = aside
		var flat := Vector2(goal.x - body.global_position.x, goal.z - body.global_position.z)
		if trail.too_far(flat.length()):
			snap()
			return
		f.speed = trail.follow_speed(flat.length(), f.speed, delta)
		var step := minf(f.speed * delta, flat.length())
		if flat.length() > 1e-4:
			var dir := flat.normalized()
			var at := body.global_position + Vector3(dir.x, 0.0, dir.y) * step
			body.global_position = _grounded(at, goal.y)
			if f.speed > 0.15:
				_turn_to(f, PlayerMotor.facing_yaw(dir), delta)
		if f.speed <= 0.15:
			_turn_to(f, hero.facing, delta * 0.5)  # à l'arrêt : regarde où regarde le héros
		body.visible = not _shown_by_story(str(f.figure))
		_animate(f)


## Place du suiveur [param rank], hors du regard de la caméra : un à droite, l'autre à gauche. Si
## un mur est de ce côté, il prend l'autre ; entre deux murs, il reste dans les pas du héros.
func _clear_slot(rank: int) -> Vector3:
	var slot := trail.slot(rank)
	if place.camera_rig == null:
		return slot
	var side := 1.0 if rank % 2 == 0 else -1.0
	for way: float in [side, -side]:
		var goal := trail.clear_view(slot, place.player.global_position, place.camera_rig.yaw, way)
		if goal == slot or _free_way(slot, goal):
			return goal
	return slot


## Vrai si rien ne sépare [param from] de [param to] à hauteur de genou.
func _free_way(from: Vector3, to: Vector3) -> bool:
	var up := Vector3.UP * 0.6
	var margin := (to - from).normalized() * 0.3
	var query := PhysicsRayQueryParameters3D.create(from + up, to + margin + up)
	query.exclude = [place.player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _turn_to(f: Dictionary, target_yaw: float, delta: float) -> void:
	f.yaw += clampf(wrapf(target_yaw - f.yaw, -PI, PI), -_turn * delta, _turn * delta)
	(f.body as Node3D).rotation.y = f.yaw


## Hauteur du compagnon : celle des pas du héros à sa place ([param path_y]) ; dans un lieu
## tracé, le relief sous lui tant que le héros y marchait au sol (il ne flotte pas dans une
## pente), ses pas dès que le héros était plus haut (rebord, saut : il refait le geste).
func _grounded(at: Vector3, path_y: float) -> Vector3:
	at.y = path_y
	if place.layout.has_relief():
		var ground := place.layout.ground_y(at.x, at.z)
		var swim := place.player.swim.rules
		var surface := swim.surface_at(Vector2(at.x, at.z))
		if swim.swims(ground, surface):
			at.y = swim.body_y(surface)  # dans l'eau profonde, il nage comme le héros
		elif path_y - ground < HIGH_STEP:
			at.y = ground
	return at


## Vrai si le compagnon [param f] est dans l'eau profonde (il nage).
func _in_water(f: Dictionary) -> bool:
	if not place.layout.has_relief():
		return false
	var at := (f.body as Node3D).global_position
	var swim := place.player.swim.rules
	return swim.swims(place.layout.ground_y(at.x, at.z), swim.surface_at(Vector2(at.x, at.z)))


## Marche ou course selon la vitesse, au rythme de la foulée du modèle (pieds qui ne glissent
## presque pas) ; repos à l'arrêt.
func _animate(f: Dictionary) -> void:
	var model: CharacterModel = f.model
	var speed: float = f.speed
	if _in_water(f):
		var swim := place.player.swim.rules
		var clip := str(swim.data.get("clip_nage" if speed > 0.2 else "clip_sur_place", ""))
		if model.play_exploration(clip):
			f.gait = "swim"
			model.position.y = -swim.sink(1.0 if speed > 0.2 else 0.0)
			model.player.speed_scale = swim.clip_rate(speed) if speed > 0.2 else 1.0
			return
	model.position.y = 0.0
	if speed < 0.12:
		_set_gait(f, "idle", 1.0)
		return
	var clips: Dictionary = model.entry.get("clips", {})
	var gait := "run" if speed >= _run_from and clips.has("run") else "walk"
	var natural := natural_speed(model, gait)
	var rate := clampf(speed / natural, 0.4, 2.2) if natural > 0.0 else 1.0
	_set_gait(f, gait, rate)


func _set_gait(f: Dictionary, gait: String, rate: float) -> void:
	var model: CharacterModel = f.model
	if model.player == null:
		return
	if f.gait != gait or model.player.current_animation.begins_with(ExplorationClips.LIBRARY):
		model.play(gait)
		f.gait = gait
	model.player.speed_scale = rate


## Vitesse naturelle (m/s) du clip [param gait] de [param model] : sa foulée mesurée
## ([StrideMeter]) ÷ sa durée, mise à l'échelle du modèle posé. Mesurée une fois par modèle.
static func natural_speed(model: CharacterModel, gait: String) -> float:
	var key := "%s/%s" % [model.id, gait]
	if not _natural.has(key):
		var clip := str(model.entry.get("clips", {}).get(gait, ""))
		var value := 0.0
		if model.player != null and model.player.has_animation(clip) and model.is_inside_tree():
			var bone := "mixamorig_LeftFoot"
			if model.skeleton != null and model.skeleton.find_bone(bone) >= 0:
				var stride := StrideMeter.measure(model.model, clip, bone)
				var scale := model.model.global_transform.basis.get_scale().y
				value = float(stride.distance) * scale / maxf(0.01, float(stride.duration))
			model.player.play(clip)
		_natural[key] = value
	return float(_natural[key])


## Vrai si le récit montre déjà ce personnage dans le lieu (pas de double).
func _shown_by_story(figure: String) -> bool:
	var story := place.story
	if story == null or story.cast == null: return false
	if story.cast.shows(figure): return true
	for f: Dictionary in followers:
		if figure not in [str(f.id), str(f.figure)]: continue
		var profile: Dictionary = BattleCatalog.shared().fighters.get(str(f.id), {})
		if story.cast.shows(str(profile.get("personnage_recit", f.id))): return true
	return false
