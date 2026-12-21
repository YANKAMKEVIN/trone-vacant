class_name TensionLayer3D
extends Node
## Tension de la discrétion en 3D : la même couche que la 2D ([TensionLayer2D]), avec le même
## calcul ([TensionMix], `data/audio/tension.json`) : quand le soldat d'un passage discret
## ([StealthField]) approche ou regarde Kamé, la boucle `tension_discretion` monte PAR-DESSUS la
## musique du lieu, puis redescend. Le pas des gardes en ronde sonne près de Kamé (sol du lieu) avec
## son sous-titre ([SoundCaptions], « pas_garde »). Elle se tait pendant un récit et hors passage.
## [member with_sound] faux (tests) : rien n'est joué, le niveau et les pas se calculent quand même.

var place: Place
var mix: TensionMix
var with_sound: bool = true
## Nombre de pas de garde entendus depuis le début (tests, bilan).
var steps_heard: int = 0
## Dernier gain (dB) du pas de garde joué.
var last_step_db: float = 0.0
var _player: AudioStreamPlayer
var _base_db: float = 0.0
var _step_clock: float = 0.0
var _fading: bool = false


static func attach(target: Place) -> TensionLayer3D:
	var node := TensionLayer3D.new()
	node.name = "Tension"
	node.place = target
	target.add_child(node)
	return node


func _ready() -> void:
	mix = TensionMix.create()
	if with_sound and DisplayServer.get_name() != "headless":
		_player = Audio.make_layer("tension_discretion")
		_base_db = Audio.layer_db("tension_discretion")
		if _player != null:
			# Le lecteur est enfant de l'autoload Audio : il part avec le lieu.
			tree_exiting.connect(_player.queue_free)


func _field() -> StealthField:
	var field := place.get_node_or_null("Discretion") as StealthField
	return field if field != null and field.is_active() else null


## Les gardes du passage discret, dans le format de [TensionMix] (mètres du plan du sol).
func guards() -> Array:
	var out: Array = []
	var field := _field()
	if field == null:
		return out
	var hero := Vector2(place.player.global_position.x, place.player.global_position.z)
	var hidden := field.stealth.is_hidden() or field.stealth.is_veiled()
	var time := field.stealth.time
	for patrol in field.stealth.guards:
		var now: Dictionary = patrol.state_at(time)
		var ahead: Dictionary = patrol.state_at(time + 0.25)
		out.append({"at": now.at, "range": patrol.view_distance, "sees": patrol.sees(hero, time, hidden),
			"moving": (now.at as Vector2).distance_to(ahead.at as Vector2) > 0.01})
	return out


## Une image : cible, lissage, volume de la boucle, pas des gardes. Rend le niveau.
func tick(delta: float) -> float:
	var field := _field()
	var quiet := field == null or place.story.is_playing()
	var hero := Vector2(place.player.global_position.x, place.player.global_position.z)
	var list: Array = [] if quiet else guards()
	var hidden := field != null and (field.stealth.is_hidden() or field.stealth.is_veiled())
	mix.step(delta, 0.0 if quiet else mix.target(list, hero, hidden))
	_apply()
	_hear_steps(delta, list, hero)
	return mix.level


func _physics_process(delta: float) -> void:
	if place == null or place.player == null or _fading:
		return
	tick(delta)


func _apply() -> void:
	if _player == null or not with_sound:
		return
	if mix.audible():
		_player.volume_db = _base_db + mix.volume_db()
		if not _player.playing:
			_player.play()
	elif _player.playing:
		_player.stop()


func _hear_steps(delta: float, list: Array, hero: Vector2) -> void:
	var closest := 0.0
	for g: Dictionary in list:
		closest = maxf(closest, mix.footstep_closeness(g, hero))
	if closest <= 0.0:
		_step_clock = 0.0
		return
	_step_clock -= delta
	if _step_clock > 0.0:
		return
	_step_clock = float(mix.params.get("pas_intervalle_s", 0.6))
	steps_heard += 1
	last_step_db = mix.footstep_gain_db(closest)
	SoundCaptions.announce("pas_garde")
	var floor_sound := _floor_sound()
	if with_sound and not floor_sound.is_empty():
		var player := Audio.play_sound(floor_sound)
		if player != null:
			player.volume_db += last_step_db


## Sol du lieu : ses pas 3D (`audio.json`), sinon ceux de sa fiche 2D (`sons.json`) [D].
func _floor_sound() -> String:
	var own := Audio.catalog.place_steps(place.layout.id) if Audio.catalog != null else ""
	return own if not own.is_empty() else str(PlaceSound2D.entry(place.layout.id).get("pas", ""))


## Départ du lieu : la couche s'éteint pendant le voile du voyage au lieu de se couper net.
func fade_out(seconds: float) -> void:
	_fading = true
	if _player != null and _player.playing:
		var tween := _player.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(_player, "volume_db", AmbiencePlayer.SILENT_DB, seconds)
