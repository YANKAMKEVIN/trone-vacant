class_name AmbiencePlayer
extends Node
## Joue l'ambiance d'un lieu ([AmbienceMix]) : une boucle par couche, en fondu à chaque
## changement (moment qui passe, météo, autre lieu), et des sons ponctuels de loin en loin, à
## gauche ou à droite. Un fichier absent laisse sa couche muette (rien ne plante).

## Volume d'une couche éteinte (dB).
const SILENT_DB: float = -60.0

var mix: Dictionary = {}
var _players: Dictionary = {}
## Fondu en cours de chaque couche (un seul à la fois : un départ ou un changement reprend la main).
var _fades: Dictionary = {}
var _shot: AudioStreamPlayer
var _until_shot: float = 0.0
## Fichiers des ponctuels portés par une bête visible du lieu ([FaunaVoices]) : plus joués ici.
var carried: Array[String] = []
var _rng := RandomNumberGenerator.new()


static func create(conditions: Dictionary) -> AmbiencePlayer:
	var player := AmbiencePlayer.new()
	player.name = "Ambiance"
	player._rng.seed = hash(str(conditions.get("region", "")) + str(conditions.get("moment", "")))
	player.mix = AmbienceMix.build(conditions)
	return player


func _ready() -> void:
	var bus := _bus()
	for layer in AmbienceMix.LAYERS:
		var p := AudioStreamPlayer.new()
		p.name = "Couche_" + layer
		p.bus = bus
		p.volume_db = SILENT_DB
		add_child(p)
		_players[layer] = p
	_shot = AudioStreamPlayer.new()
	_shot.name = "Ponctuel"
	_shot.bus = bus
	add_child(_shot)
	_apply({}, mix)
	_until_shot = _next_gap()


## Nouvelles conditions (le moment passe, la météo change) : seules les couches qui changent
## se fondent.
func set_conditions(conditions: Dictionary) -> void:
	var next := AmbienceMix.build(conditions)
	_apply(mix, next)
	mix = next


## Départ du lieu : toutes les couches s'éteignent en [param seconds] et plus aucun ponctuel ne
## part (le lieu est libéré juste après ; sans cela l'ambiance se coupait net sous le voile).
func fade_out(seconds: float) -> void:
	set_process(false)
	for layer: String in _players:
		var p: AudioStreamPlayer = _players[layer]
		if p.playing:
			_stop_fade(layer)
			var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			tween.tween_property(p, "volume_db", SILENT_DB, seconds)
			_fades[layer] = tween


func _process(delta: float) -> void:
	var shots: Array = mix.get("ponctuels", [])
	if not carried.is_empty():
		shots = AmbienceMix.without_files(shots, carried)
	if shots.is_empty():
		return
	_until_shot -= delta
	if _until_shot > 0.0:
		return
	_until_shot = _next_gap()
	var id := String(shots[_rng.randi_range(0, shots.size() - 1)])
	var entry: Dictionary = (AmbienceMix.data().get("ponctuels", {}) as Dictionary).get(id, {})
	var stream := _load(String(entry.get("fichier", "")), false)
	if stream == null:
		return
	_shot.stream = stream
	_shot.volume_db = float(entry.get("volume_db", -20.0))
	_shot.pitch_scale = _rng.randf_range(0.95, 1.05)
	_shot.play()


## Couche [param layer] : id de la boucle voulue ("" si muette), même pendant le fondu.
func playing(layer: String) -> String:
	var p: AudioStreamPlayer = _players.get(layer)
	return String(p.get_meta("boucle", "")) if p != null else ""


func _apply(before: Dictionary, after: Dictionary) -> void:
	var fade := float(AmbienceMix.data().get("fondu_s", 3.0))
	var loops: Dictionary = AmbienceMix.data().get("boucles", {})
	for layer in AmbienceMix.changed_layers(before, after):
		var p: AudioStreamPlayer = _players[layer]
		var id := String((after.couches as Dictionary)[layer])
		var entry: Dictionary = loops.get(id, {})
		var stream := _load(String(entry.get("fichier", "")), true) if not id.is_empty() else null
		var target := float(entry.get("volume_db", -18.0))
		p.set_meta("boucle", id)
		var crossfade := p.playing
		if not crossfade:
			_swap(p, stream)
			if stream == null:
				continue
		_stop_fade(layer)
		var tween := create_tween()
		_fades[layer] = tween
		if crossfade:
			# Une boucle en remplace une autre : elle s'efface, puis la nouvelle monte.
			tween.tween_property(p, "volume_db", SILENT_DB, fade / 2.0)
			tween.tween_callback(_swap.bind(p, stream))
		if stream != null:
			tween.tween_property(p, "volume_db", target, fade / 2.0 if crossfade else fade)


func _stop_fade(layer: String) -> void:
	var old: Tween = _fades.get(layer)
	if old != null and old.is_valid():
		old.kill()


func _swap(p: AudioStreamPlayer, stream: AudioStream) -> void:
	p.stream = stream
	if stream == null:
		p.stop()
		return
	p.volume_db = SILENT_DB
	p.play()


func _next_gap() -> float:
	var gap: Vector2 = mix.get("intervalle_s", Vector2(10, 20))
	return _rng.randf_range(gap.x, gap.y)


func _bus() -> String:
	var name_ := String(AmbienceMix.data().get("bus", "effets"))
	return Audio.catalog.bus(name_) if Audio != null else "Master"


static func _load(path: String, looping: bool) -> AudioStream:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = looping
	return stream
