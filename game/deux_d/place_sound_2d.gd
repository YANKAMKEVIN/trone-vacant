class_name PlaceSound2D
extends Node2D
## Le son d'un lieu 2D : sa musique et l'ambiance de sa région (les mêmes qu'en 3D), les feux et
## les eaux entendus selon leur distance au centre de l'écran, et les pas du héros sur le sol peint.
## Sans lui, la musique de l'écran titre continuait partout (trouvé le 14/12).

const PATH: String = "res://data/deux_d/sons.json"
## Les feux et les eaux montent en douceur à l'arrivée (s) [D].
const FADE_S: float = 1.2

static var _data: Dictionary = {}

var place: Place2D
var ambience: AmbiencePlayer
## Bruitage des pas de ce sol ("" : aucun).
var steps: String = ""
var _last_step: int = 0


static func entry(place_id: String) -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return (_data.get("lieux", {}) as Dictionary).get(place_id, {})


static func attach(target: Place2D) -> PlaceSound2D:
	var node := PlaceSound2D.new()
	node.name = "Sons"
	node.place = target
	target.add_child(node)
	return node


## Conditions de climat du lieu : celles du récit 3D, sinon celles de sa fiche 2D.
static func conditions(place_id: String, state: GameState) -> Dictionary:
	var lighting := str(state.flags.get(Place.LIGHTING_FLAG, ""))
	var block: Dictionary = RoomLayout.load_place(place_id, lighting).data.get("climat", {})
	var problems: Array[String] = []
	if block.is_empty():
		# La fiche 2D dit le moment habituel ; la nuit du récit (le coup d'État) l'emporte.
		var told := {"moment": "nuit"} if lighting == "nuit" else {}
		return PlaceClimate.conditions(ClimateCatalog.shared(), entry(place_id).get("climat", {}), told, state.flags, problems)
	return PlaceClimate.conditions(ClimateCatalog.shared(), block,
		PlaceClimate.with_saved_moment({}, state.moment), state.flags, problems)


func _ready() -> void:
	var id := place.layout.id
	var told: Dictionary = RoomLayout.load_place(id).data.get("climat", {})
	var weather := conditions(id, place.state)
	# La musique d'un lieu sans climat suit l'éclairage du récit (fête, nuit), comme en 3D.
	Audio.on_place(id, weather if not told.is_empty() else {}, str(place.state.flags.get(Place.LIGHTING_FLAG, "")))
	ambience = AmbiencePlayer.create(weather)
	add_child(ambience)
	steps = str(entry(id).get("pas", ""))
	var painting := Vector2.ONE
	if not place.layout.layers.is_empty():
		painting = place.layout.size / (load(str(place.layout.layers[0].image)) as Texture2D).get_size()
	for flame: Dictionary in AmbienceData2D.load_place(id).get("flammes", []):
		if flame.has("feu"):
			_put(Audio.make_player_2d("brasero", place.layout.scale.x), flame.position, painting, "Feu")
	for point: Dictionary in entry(id).get("points", []):
		_put(_loop(point), point.position, painting, "Eau")


## Départ du lieu : ambiance, feux et eaux s'éteignent pendant le voile du voyage (même durée),
## au lieu de se couper net quand le lieu est libéré [D].
func fade_out(seconds: float) -> void:
	set_process(false)
	if ambience != null:
		ambience.fade_out(seconds)
	var tween: Tween = null
	for child in get_children():
		if child is AudioStreamPlayer2D and (child as AudioStreamPlayer2D).playing:
			tween = tween if tween != null else create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			tween.tween_property(child, "volume_db", AmbiencePlayer.SILENT_DB, seconds)


func _process(_delta: float) -> void:
	var figure := place.hero.figure
	var now := figure.steps_done() if figure != null and figure.walking else 0
	if now > _last_step and not steps.is_empty():
		Audio.play_sound(steps)
	_last_step = now


func _put(player: AudioStreamPlayer2D, at: Array, painting: Vector2, prefix: String) -> void:
	if player == null:
		return
	player.name = "%s_%d" % [prefix, get_child_count()]
	player.position = Vector2(float(at[0]), float(at[1])) * painting
	add_child(player)
	var level := player.volume_db
	player.volume_db = AmbiencePlayer.SILENT_DB
	player.create_tween().tween_property(player, "volume_db", level, FADE_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


## Boucle d'ambiance ([AmbienceMix]) posée à un endroit de la peinture.
func _loop(point: Dictionary) -> AudioStreamPlayer2D:
	var spec: Dictionary = (AmbienceMix.data().get("boucles", {}) as Dictionary).get(str(point.boucle), {})
	var stream := AmbiencePlayer._load(str(spec.get("fichier", "")), true)
	if stream == null:
		return null
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = Audio.catalog.bus("ambiances")
	player.volume_db = float(spec.get("volume_db", -8.0))
	player.max_distance = float(point.get("portee_m", 10.0)) * place.layout.scale.x
	player.autoplay = true
	return player
