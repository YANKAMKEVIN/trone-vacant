class_name TensionLayer2D
extends Node
## Tension de la discrétion en 2D : quand des gardes approchent ou cherchent Kamé, une couche grave
## (`tension_discretion`) monte PAR-DESSUS la musique du lieu, puis redescend quand ils s'éloignent
## ([TensionMix], `data/audio/tension.json`). Gardes lus : ceux du passage discret ([StealthField2D],
## en ronde) et les postes visibles du lieu ([GuardPosts2D], regard en éventail). Elle se tait
## pendant un combat (sa propre musique) et un récit en cours. Les gardes en ronde qui marchent près
## de Kamé font entendre le pas du sol (de moins en moins bas à mesure qu'ils approchent) et un
## sous-titre ([SoundCaptions], « pas_garde »).
## [member with_sound] faux (tests) : rien n'est joué, le niveau et les pas se calculent quand même.

var place: Place2D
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


static func attach(target: Place2D) -> TensionLayer2D:
	var node := TensionLayer2D.new()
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
			# Le lecteur part avec le lieu (il est enfant de l'autoload Audio : on le suit).
			tree_exiting.connect(_player.queue_free)


## Les gardes du lieu, dans le format de [TensionMix].
func guards() -> Array:
	var out: Array = []
	var hero := place.hero.meters()
	var stealth := place.stealth
	if stealth != null and stealth.is_active():
		var hidden := stealth.stealth.is_hidden() or stealth.stealth.is_veiled()
		for patrol in stealth.stealth.guards:
			var now: Dictionary = patrol.state_at(stealth.stealth.time)
			var ahead: Dictionary = patrol.state_at(stealth.stealth.time + 0.25)
			out.append({"at": now.at, "range": patrol.view_distance, "sees": patrol.sees(hero, stealth.stealth.time, hidden),
				"moving": (now.at as Vector2).distance_to(ahead.at as Vector2) > 0.01})
	var field := place.get_node_or_null("Rencontres") as EncounterField2D
	if field != null and field.posts != null and field.posts.visible and not field.busy:
		for g: Dictionary in field.posts.posts:
			var watch: EncounterWatch = g["watch"]
			out.append({"at": watch.position, "range": watch.sight_range, "sees": watch.sees(hero),
				"hunting": float(g["repit"]) > 0.0})
	return out


## Une image : cible, lissage, volume de la boucle, pas des gardes. Rend le niveau.
func tick(delta: float) -> float:
	var quiet := place.story.is_playing() or _in_combat()
	var hero := place.hero.meters()
	var list: Array = [] if quiet else guards()
	var hidden := place.stealth != null and place.stealth.is_active() \
		and (place.stealth.stealth.is_hidden() or place.stealth.stealth.is_veiled())
	mix.step(delta, 0.0 if quiet else mix.target(list, hero, hidden))
	_apply()
	_hear_steps(delta, list, hero)
	return mix.level


func _physics_process(delta: float) -> void:
	if place == null or place.hero == null or _fading:
		return
	tick(delta)


func _in_combat() -> bool:
	var field := place.get_node_or_null("Rencontres") as EncounterField2D
	return field != null and field.busy


func _apply() -> void:
	if _player == null or not with_sound:
		return
	if mix.audible():
		_player.volume_db = _base_db + mix.volume_db()
		if not _player.playing:
			_player.play()
	elif _player.playing:
		_player.stop()


## Le pas du sol d'un garde en ronde qui marche près de Kamé, à sa cadence, plus fort en approchant.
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
	var floor_sound := str(PlaceSound2D.entry(place.layout.id).get("pas", ""))
	if with_sound and not floor_sound.is_empty():
		var player := Audio.play_sound(floor_sound)
		if player != null:
			player.volume_db += last_step_db


## Départ du lieu : la couche s'éteint pendant le voile du voyage au lieu de se couper net.
func fade_out(seconds: float) -> void:
	_fading = true
	if _player != null and _player.playing:
		var tween := _player.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(_player, "volume_db", AmbiencePlayer.SILENT_DB, seconds)
