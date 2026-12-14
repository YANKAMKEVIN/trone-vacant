class_name PartyFollowers2D
extends Node
## Les compagnons de l'équipe active marchent derrière le héros peint, sur ses pas ([FollowTrail],
## les mêmes réglages que le jeu 3D). Sans collision. Un compagnon s'efface quand le récit montre
## déjà ce personnage dans le lieu ; sans planche peinte, il n'est pas montré. Un personnage posé
## par le récit avec « suit » (Tidiane dans la forêt : « Reste près de moi ») marche aussi avec lui.

var place: Place2D
var trail: FollowTrail = FollowTrail.load_default()
## Un suiveur : {id, figure (nom), body: Figure2D, speed, guest (posé par le récit)}.
var followers: Array[Dictionary] = []


static func attach(target: Place2D) -> PartyFollowers2D:
	var node := PartyFollowers2D.new()
	node.name = "Compagnons"
	node.place = target
	target.add_child(node)
	node.refresh()
	target.story.scene_finished.connect(func(_id: String) -> void: node.refresh())
	return node


## Compagnons à montrer, dans l'ordre de l'équipe : {id, figure}.
static func companions(state: GameState, limit: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in state.party.active:
		var figure := CharacterAge.figure_of(id, state.flags)
		if id != state.party.chief and out.size() < limit and Figure2D.has_art(figure):
			out.append({"id": id, "figure": figure})
	return out


## Refait la troupe si l'équipe a changé (un compagnon rejoint ou part pendant une scène).
func refresh() -> void:
	var wanted := companions(place.state, trail.max_followers)
	for m in place.cast:
		var actor: Figure2D = m.figure
		if bool(m.get("suit", false)) and StoryScene.holds(str(m.si), place.state.flags) and wanted.size() < trail.max_followers:
			wanted.append({"id": m.id, "figure": actor.who, "actor": actor})
	var now := followers.map(func(f: Dictionary) -> String: return str(f.figure))
	if now == wanted.map(func(f: Dictionary) -> String: return str(f.figure)):
		return
	for f in followers:
		if not bool(f.guest):
			(f.body as Node).queue_free()
	followers.clear()
	for f in wanted:
		var body: Figure2D = f.get("actor", null)
		if body == null:
			body = Figure2D.create(str(f.figure), place.layout.scale.x, place.layout.figure_size)
			body.name = "Suiveur_" + str(f.id)
			place.world.add_child(body)
		followers.append({"id": f.id, "figure": f.figure, "body": body, "speed": 0.0, "guest": f.has("actor")})
	snap()


## Remet chacun derrière le héros, du premier côté libre (dos, flancs, face).
func snap() -> void:
	var hero := place.hero
	var at := _plan(hero.meters())
	var back := Vector3(sin(hero.facing), 0.0, cos(hero.facing))
	for turn: float in [0.0, PI / 4, -PI / 4, PI / 2, -PI / 2, PI * 0.75, -PI * 0.75, PI]:
		trail.reset(at, back.rotated(Vector3.UP, turn))
		if range(followers.size()).all(func(rank: int) -> bool: return _free(trail.slot(rank))):
			break
	for rank in followers.size():
		var f := followers[rank]
		f.speed = 0.0
		(f.body as Figure2D).position = _px(trail.slot(rank))
		(f.body as Figure2D).facing = Figure2D.yaw_name(hero.facing)
		(f.body as Figure2D).set_motion(Vector2.ZERO, false)


func _physics_process(delta: float) -> void:
	var hero := place.hero
	var at := _plan(hero.meters())
	trail.record(at)
	var hero_velocity := hero.velocity / place.layout.scale
	for rank in followers.size():
		var f := followers[rank]
		var body: Figure2D = f.body
		if not bool(f.guest):
			body.visible = hero.is_visible_in_tree() and not _shown_by_story(str(f.figure))
		body.modulate.a = hero.modulate.a
		var here := _plan(place.layout.to_m(body.position))
		var goal := trail.slot(rank)
		var aside := trail.make_way(here, at, hero_velocity)
		if aside != here and _free(aside):
			goal = aside
		var gap := Vector2(goal.x - here.x, goal.z - here.z)
		if trail.too_far(gap.length()):
			snap()
			return
		f.speed = trail.follow_speed(gap.length(), f.speed, delta)
		var step := minf(float(f.speed) * delta, gap.length())
		var walking := float(f.speed) > (0.1 if body.walking else 0.3) and step > 0.0001
		if not walking:
			body.set_motion(Vector2.ZERO, false)
			if not hero.figure.walking:
				body.facing = hero.figure.facing
			continue
		var heading := gap.normalized()
		body.position = _px(here + Vector3(heading.x, 0.0, heading.y) * step)
		body.set_motion(heading, true)
		body.advance(step, float(f.speed) > Hero2D.WALK_M_S * 1.25)


func _plan(meters: Vector2) -> Vector3:
	return Vector3(meters.x, 0.0, meters.y)


func _px(at: Vector3) -> Vector2:
	return place.layout.to_px(Vector2(at.x, at.z))


func _free(at: Vector3) -> bool:
	return not place.layout.blocked(_px(at))


func _shown_by_story(figure: String) -> bool:
	return place.cast.any(func(m: Dictionary) -> bool:
		return (m.figure as Figure2D).who == figure and (m.figure as Figure2D).visible)
