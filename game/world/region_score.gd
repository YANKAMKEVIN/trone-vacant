class_name RegionScore
extends Node
## Musique et sol sous les pas d'une région ([RegionStory]) : des couches de boucle, accordées sur la
## musique du lieu, montent près du village, près d'un groupe ennemi, au retour des cristaux ; le son et
## la vibration des foulées suivent la matière du relief.
## [member with_sound] faux (tests, sans écran) : les niveaux se calculent quand même.

## Lissage des couches (par seconde) [D].
const EASE: float = 0.7
const SILENCE_DB: float = -46.0
## Matières du relief, dans l'ordre de `tools/region/savanes.py`.
const MATTERS: PackedStringArray = ["herbe", "chemin", "roche", "champ", "lit"]

var place: Place
var story: Dictionary = {}
## Niveau (0 à 1) de chaque couche, par son.
var levels: Dictionary = {}
var _players: Dictionary = {}
var _strides: int = 0


static func attach(target: Place) -> RegionScore:
	var found := RegionStory.of(target.layout.id)
	if found.is_empty():
		return null
	var node := RegionScore.new()
	node.name = "Partition"
	node.place = target
	node.story = found
	target.add_child(node)
	return node


func _ready() -> void:
	for layer: Dictionary in story.get("couches", []):
		var id := str(layer.son)
		levels[id] = 0.0
		if DisplayServer.get_name() == "headless":
			continue
		var player := Audio.make_layer(id)
		if player != null:
			_players[id] = player
			# Enfant de l'autoload Audio : il part avec le lieu.
			tree_exiting.connect(player.queue_free)


func _process(delta: float) -> void:
	if place.player == null:
		return
	var field := place.get_node_or_null("Rencontres") as EncounterField
	var fighting := field != null and field.busy
	for layer: Dictionary in story.get("couches", []):
		var id := str(layer.son)
		var goal := 0.0 if fighting else target_of(layer, field)
		levels[id] = move_toward(float(levels[id]), goal, delta * EASE)
		_apply(id)


## Niveau visé par une couche à la position du héros.
func target_of(layer: Dictionary, field: EncounterField) -> float:
	if not StoryScene.holds(str(layer.get("si", "")), place.state.flags):
		return 0.0
	var at := Vector2(place.player.global_position.x, place.player.global_position.z)
	if layer.has("gardes"):
		var near := INF
		for g: Dictionary in (field.guards if field != null else []):
			near = minf(near, at.distance_to((g["watch"] as EncounterWatch).position))
		return 1.0 - smoothstep(float(layer.gardes[0]), float(layer.gardes[1]), near)
	var centre: Array = layer.centre
	return 1.0 - smoothstep(float(layer.plein), float(layer.rayon), at.distance_to(Vector2(centre[0], centre[1])))


func _apply(id: String) -> void:
	var player := _players.get(id) as AudioStreamPlayer
	if player == null:
		return
	var level := float(levels[id])
	if level <= 0.0:
		player.stop()
		return
	if not player.playing:
		# Même temps que la musique du lieu : les couches durent 32 temps, elle 96 ou 64.
		player.play(fmod(Audio.music_position(), maxf(0.1, player.stream.get_length())))
	player.volume_db = lerpf(SILENCE_DB, Audio.layer_db(id), sqrt(level))


## Son d'une foulée du héros ici ; "" : celui du lieu.
func step_sound(at: Vector3) -> String:
	if on_wood(Vector2(at.x, at.z)):
		return "pas_bois"
	var region := place.layout.region
	if region == null:
		return ""
	var matter := region.matter(roundi(at.x + region.half()), roundi(at.z + region.half()))
	return str((story.get("pas", {}) as Dictionary).get(MATTERS[clampi(matter, 0, MATTERS.size() - 1)], ""))


func on_wood(at: Vector2) -> bool:
	for box: Array in story.get("ponts", []):
		if Rect2(box[0], box[1], float(box[2]) - float(box[0]), float(box[3]) - float(box[1])).has_point(at):
			return true
	return false


## Une foulée : la main ne la sent qu'en courant, une fois sur deux, et mieux sur le bois du pont.
func stride(at: Vector3, speed: float) -> void:
	_strides += 1
	if speed < 2.6 or _strides % 2 == 1:
		return
	UiStyle.vibrate("foulee_bois" if on_wood(Vector2(at.x, at.z)) else "foulee")
