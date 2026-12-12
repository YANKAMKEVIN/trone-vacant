class_name Bot2D
extends Node
## Le bot du jeu 2D : il joue l'histoire sans parcours écrit à la main. À chaque instant, il
## marche (vraies commandes du héros, chemin de [WalkGrid]) vers le déclencheur disponible le
## plus proche, agit, lit les répliques et prend le premier choix. Il réussit quand le drapeau
## but de son parcours (`data/deux_d/bot/<id>.json`) est posé ; il sauvegarde alors, relit la
## sauvegarde depuis le disque et compare lieu et position. `BOT RÉUSSI` / `BOT ÉCHEC` en sortie.

const ROOT: String = "res://data/deux_d/bot/"
const POSITION_TOLERANCE: float = 0.01

var route: Dictionary = {}
var boot: Boot2D
var elapsed: float = 0.0
var scenes_played: Array[String] = []
var places_seen: Array[String] = []
var done: bool = false
var _grid: WalkGrid
var _grid_place: Place2D
var _path: PackedVector2Array = PackedVector2Array()
var _target: int = -1
var _stuck: float = 0.0


static func load_route(id: String) -> Dictionary:
	return DataFile.load_dict(ROOT + id + ".json")


func setup(id: String, target: Boot2D) -> void:
	route = load_route(id)
	boot = target


func _physics_process(delta: float) -> void:
	if done or boot.place == null or not is_instance_valid(boot.place) or boot.traveling:
		return
	elapsed += delta
	var place := boot.place
	if not places_seen.has(place.layout.id):
		places_seen.append(place.layout.id)
	if Saves.state.flags.get(str(route.get("but", "")), false) and not place.story.is_playing():
		_succeed()
		return
	if elapsed > float(route.get("delai_s", 120.0)):
		_fail("délai dépassé ; scènes : %s" % ", ".join(scenes_played))
		return
	var story := place.story
	if story.motion != null:
		story.motion.skip()
		return
	if story.is_playing():
		var id := story.runner.scene.id
		if scenes_played.is_empty() or scenes_played[-1] != id:
			scenes_played.append(id)
		if story.choices.visible:
			story.choices.tap(0)
			story.choices.tap(0)
		elif story.panel.visible:
			story.panel.tap()
			story.panel.tap()
		_path = PackedVector2Array()
		return
	_walk(place, delta)


func _walk(place: Place2D, delta: float) -> void:
	if _grid_place != place:
		_grid_place = place
		_grid = WalkGrid.build(place.layout, Hero2D.BODY_RADIUS)
		_path = PackedVector2Array()
	var story := place.story
	if story.offered != -1:
		place.hero.forced_input = Vector2.ZERO
		story.act()
		_path = PackedVector2Array()
		return
	var target := _nearest_trigger(place)
	if target == -1:
		place.hero.forced_input = Vector2.ZERO
		return
	var spot_m := Vector2(story.triggers[target].position[0], story.triggers[target].position[1])
	var spot := place.layout.to_px(spot_m)
	if target != _target or _path.is_empty():
		_target = target
		_path = _grid.path(place.hero.position, spot)
		_stuck = 0.0
	while _path.size() > 1 and place.hero.position.distance_to(_path[0]) < 14.0:
		_path.remove_at(0)
	if _path.is_empty():
		_fail("aucun chemin vers %s" % story.triggers[target].get("id", "?"))
		return
	var offset := _path[0] - place.hero.position
	if offset.length() < 6.0:
		# Au bout du chemin : se tourner vers le déclencheur pour qu'il soit offert.
		place.hero.forced_input = Vector2.ZERO
		place.hero.set_facing(PlayerMotor.facing_yaw(spot_m - place.hero.meters()))
		_stuck += delta
		if _stuck > 3.0:
			_fail("déclencheur jamais offert : %s" % story.triggers[target].get("id", "?"))
		return
	var dir := offset.normalized()
	place.hero.forced_input = Vector2(dir.x, -dir.y)


## Déclencheur disponible le plus proche (sauf ceux d'arrivée), ou -1.
func _nearest_trigger(place: Place2D) -> int:
	var story := place.story
	var at := place.hero.meters()
	var best := -1
	var best_d := INF
	for i in story.triggers.size():
		var trigger := story.triggers[i]
		if trigger.get("arrivee", false) or not story.available(trigger):
			continue
		var d := at.distance_to(Vector2(trigger.position[0], trigger.position[1]))
		if d < best_d:
			best_d = d
			best = i
	return best


func _succeed() -> void:
	done = true
	boot.place.hero.forced_input = Vector2.ZERO
	var expected := Saves.state.place
	Saves.save_now()
	var at := boot.place.hero.meters()
	var reread := GameState.from_dict(SaveSystem.new(Saves.slot_path(Saves.slot)).read())
	var gap := Vector2(reread.position.x, reread.position.z).distance_to(at)
	if reread.place != expected or gap > POSITION_TOLERANCE:
		_fail("sauvegarde relue différente (%s, écart %.3f m)" % [reread.place, gap])
		return
	print("BOT RÉUSSI : %s en %.1f s ; lieux : %s ; scènes : %s" % [route.get("but", ""), elapsed,
		", ".join(places_seen), ", ".join(scenes_played)])
	get_tree().quit(0)


func _fail(reason: String) -> void:
	done = true
	push_error("BOT ÉCHEC : " + reason)
	print("BOT ÉCHEC : " + reason)
	get_tree().quit(1)
