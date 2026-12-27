extends Node
## Lecteur de la musique et des bruitages (autoload `Audio`), d'après [AudioCatalog].
## Musique : deux lecteurs en fondu enchaîné ; jingle de fin de combat à la place de la musique.
## Bruitages : une réserve de lecteurs (2D) ; sons placés dans le monde en 3D (pas, braseros).
## Le volume du joueur se règle sur les bus (écran des réglages), jamais ici.

const POOL_SIZE: int = 10
const MIX_EFFECT := "mixage_combat"
## Baisse de la musique de lieu sous un jingle de fin de chapitre [D].
const JINGLE_DUCK_DB: float = -14.0

var catalog: AudioCatalog
## Baisses en douceur, pause et arrière-plan ([AudioDuck]).
var duck: AudioDuck
var current_music: String = ""
var rng := RandomNumberGenerator.new()
var _music: Array[AudioStreamPlayer] = []
var _active: int = 0
var _pool: Array[AudioStreamPlayer] = []
var _next: int = 0
var _streams: Dictionary = {}
## Musique du lieu en cours, reprise après un combat sur place.
var place_music: String = ""
## Phase de musique du combat en cours (0 : première), voir [method on_battle_progress].
var battle_phase: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	catalog = AudioCatalog.load_default()
	rng.seed = 1
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.name = "Musique%d" % i
		player.bus = _bus("musique")
		add_child(player)
		_music.append(player)
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.name = "Son%d" % i
		add_child(player)
		_pool.append(player)
	duck = AudioDuck.new()
	duck.name = "Duck"
	add_child(duck)


## Baisse (ou rend) la musique et les ambiances pour la raison [param reason] (`ducking.json` :
## dialogue, sous_titre, pause), en douceur.
func set_duck(reason: String, on: bool) -> void:
	duck.set_duck(reason, on)


## Menu de pause : musique atténuée, effets et ambiances en pause ; faux : reprise propre.
func set_world_paused(on: bool) -> void:
	duck.set_world_paused(on)


## Joue la musique [param id] en fondu ([param fade] secondes, celui du catalogue par défaut) ;
## rien si elle joue déjà.
func play_music(id: String, fade: float = -1.0) -> void:
	if id.is_empty() or id == current_music:
		return
	var entry := catalog.music(id)
	var stream := _stream(String(entry.get("fichier", "")), bool(entry.get("boucle", false)))
	if stream == null:
		return
	current_music = id
	var old := _music[_active]
	_active = 1 - _active
	var player := _music[_active]
	player.stream = stream
	player.volume_db = -60.0
	player.play()
	var target := float(entry.get("volume_db", 0.0))
	var time := fade if fade >= 0.0 else catalog.fade()
	var tween := create_tween().set_parallel()
	tween.tween_property(player, "volume_db", target, time)
	if old.playing:
		tween.tween_property(old, "volume_db", -60.0, time)
		tween.chain().tween_callback(old.stop)


## Temps écoulé (s) dans la musique en cours : une couche s'y accorde.
func music_position() -> float:
	return _music[_active].get_playback_position() if _music[_active].playing else 0.0


func stop_music() -> void:
	current_music = ""
	for player in _music:
		if player.playing:
			var tween := create_tween()
			tween.tween_property(player, "volume_db", -60.0, catalog.fade())
			tween.tween_callback(player.stop)


## Joue le bruitage [param id] (interface, combat) ; rend le lecteur, ou null.
func play_sound(id: String) -> AudioStreamPlayer:
	var entry := catalog.sound(id)
	var stream := _stream(catalog.pick_file(id, rng), false)
	if stream == null:
		return null
	var player := _pool[_next]
	_next = (_next + 1) % _pool.size()
	player.stream = stream
	player.bus = _bus(String(entry.get("bus", "effets")))
	player.volume_db = float(entry.get("volume_db", 0.0))
	player.pitch_scale = catalog.pick_pitch(id, rng)
	player.play()
	return player


## Joue [param id] à la position de [param at] (son du monde).
func play_sound_at(id: String, at: Node3D) -> void:
	var player := make_player_3d(id)
	if player == null:
		return
	player.finished.connect(player.queue_free)
	at.add_child(player)
	player.play()


## Lecteur 3D du son [param id], à placer dans le monde (boucle si le son est en boucle).
func make_player_3d(id: String) -> AudioStreamPlayer3D:
	var entry := catalog.sound(id)
	var looping := bool(entry.get("boucle", false))
	var stream := _stream(catalog.pick_file(id, rng), looping)
	if stream == null:
		return null
	var player := AudioStreamPlayer3D.new()
	player.name = "Son_" + id
	player.stream = stream
	player.bus = _bus(String(entry.get("bus", "effets")))
	player.volume_db = float(entry.get("volume_db", 0.0))
	player.pitch_scale = catalog.pick_pitch(id, rng)
	player.unit_size = 2.0
	player.max_distance = float(entry.get("portee_m", 20.0))
	player.autoplay = looping
	return player


## Lecteur 2D du son [param id], entendu selon sa distance au centre de l'écran ; sa portée en
## mètres est convertie par [param px_per_m], l'échelle de la carte peinte.
func make_player_2d(id: String, px_per_m: float) -> AudioStreamPlayer2D:
	var entry := catalog.sound(id)
	var looping := bool(entry.get("boucle", false))
	var stream := _stream(catalog.pick_file(id, rng), looping)
	if stream == null:
		return null
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = _bus(String(entry.get("bus", "effets")))
	player.volume_db = float(entry.get("volume_db", 0.0))
	player.max_distance = float(entry.get("portee_m", 20.0)) * px_per_m
	player.autoplay = looping
	return player


## Entrée dans un lieu : sa musique, ou celle de sa région au moment donné ([param conditions]
## du climat ; [param lighting] : éclairage d'histoire d'un lieu sans climat). La même boucle
## continue sans repartir d'un lieu à l'autre de la région.
func on_place(place: String, conditions: Dictionary = {}, lighting: String = "") -> void:
	place_music = catalog.music_for(place, conditions, lighting)
	play_music(place_music)


## Retour à l'exploration après un combat sur place : la musique du lieu revient, plus lentement
## que d'ordinaire (le jingle de fin s'éteint dessous).
func resume_place() -> void:
	if place_music.is_empty() or current_music == place_music:
		return
	play_music(place_music, catalog.resume_fade())


## Début d'un combat : la musique de la rencontre [param encounter] (boss, phase 1 d'un duel,
## `declencheurs.json` → « musique »), sinon la musique de combat ordinaire.
func on_battle_start(encounter: String = "") -> void:
	battle_phase = 0
	var track := MusicCues.battle_track(encounter)
	play_music(track if not track.is_empty() and not catalog.music(track).is_empty() else catalog.battle_music())
	set_battle_mix(true)


## Les points de vie de [param enemies] ont changé : la musique passe à la phase suivante quand
## un seuil est franchi (fondu ordinaire), sans jamais revenir en arrière.
func on_battle_progress(encounter: String, enemies: Array) -> void:
	if MusicCues.phases(encounter).is_empty():
		return
	var phase := MusicCues.phase_for(encounter, MusicCues.target_ratio(encounter, enemies), battle_phase)
	if phase != battle_phase:
		battle_phase = phase
		play_music(MusicCues.battle_track(encounter, phase))


## Jingle de fin de chapitre : la musique du lieu baisse dessous puis revient.
func play_jingle(id: String) -> void:
	var entry := catalog.music(id)
	var stream := _stream(String(entry.get("fichier", "")), false)
	if stream == null:
		return
	var player := _pool[_next]
	_next = (_next + 1) % _pool.size()
	player.stream = stream
	player.bus = _bus("musique")
	player.volume_db = float(entry.get("volume_db", 0.0))
	player.pitch_scale = 1.0
	player.play()
	var tween := create_tween()
	for m in _music:
		if m.playing:
			tween.parallel().tween_property(m, "volume_db", JINGLE_DUCK_DB, catalog.fade())
	tween.tween_interval(stream.get_length())
	for m in _music:
		tween.parallel().tween_callback(_unduck.bind(m))


func _unduck(m: AudioStreamPlayer) -> void:
	if m.playing:
		var back := float(catalog.music(current_music).get("volume_db", 0.0)) if m == _music[_active] else -60.0
		create_tween().tween_property(m, "volume_db", back, catalog.resume_fade())


## Mixage du combat : la musique s'efface sous les coups (compresseur du bus Musique, déclenché
## par le bus Effets) ; retiré en exploration, où les pas ne doivent pas creuser la musique.
func set_battle_mix(on: bool) -> void:
	var bus := AudioServer.get_bus_index(_bus("musique"))
	if bus < 0 or _bus("musique") == "Master":
		return
	var index := _mix_effect(bus)
	var mix := catalog.battle_mix()
	if index < 0 and on and not mix.is_empty():
		var comp := AudioEffectCompressor.new()
		comp.resource_name = MIX_EFFECT
		comp.threshold = float(mix.get("seuil_db", -22.0))
		comp.ratio = float(mix.get("ratio", 4.0))
		comp.attack_us = float(mix.get("attaque_us", 20.0))
		comp.release_ms = float(mix.get("relache_ms", 260.0))
		comp.gain = float(mix.get("gain_db", 0.0))
		comp.sidechain = _bus("effets")
		AudioServer.add_bus_effect(bus, comp)
		index = AudioServer.get_bus_effect_count(bus) - 1
	if index >= 0:
		AudioServer.set_bus_effect_enabled(bus, index, on)


func _mix_effect(bus: int) -> int:
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i).resource_name == MIX_EFFECT:
			return i
	return -1


## Fin du combat : la musique s'efface ; sans annonce, le récit reprend sans fanfare.
func on_battle_end(outcome: String, announce: bool = true) -> void:
	stop_music()
	set_battle_mix(false)
	if not announce: return
	var id := catalog.battle_ending(outcome)
	var entry := catalog.music(id)
	var stream := _stream(String(entry.get("fichier", "")), false)
	if stream == null:
		return
	var player := _pool[_next]
	_next = (_next + 1) % _pool.size()
	player.stream = stream
	player.bus = _bus("musique")
	player.volume_db = float(entry.get("volume_db", 0.0))
	player.pitch_scale = 1.0
	player.play()


func on_battle_event(event: Dictionary, ally: bool) -> void:
	var id := catalog.battle_event(event, ally)
	if not id.is_empty():
		play_sound(id)


func on_feedback(vibration: String) -> void:
	var id := catalog.feedback(vibration)
	if not id.is_empty():
		play_sound(id)


func _bus(category: String) -> String:
	var name_ := catalog.bus(category)
	return name_ if AudioServer.get_bus_index(name_) >= 0 else "Master"


func _stream(path: String, looping: bool) -> AudioStream:
	if path.is_empty():
		return null
	var key := "%s|%s" % [path, looping]
	if not _streams.has(key):
		var stream: AudioStream = load(path)
		if stream == null:
			push_error("Son introuvable : %s" % path)
			return null
		stream = stream.duplicate() as AudioStream
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = looping
		_streams[key] = stream
	return _streams[key]


## Lecteur d'une couche de boucle du catalogue [param id] (tension de la discrétion), non joué,
## sur le bus du son, à son volume de catalogue ; null si le son est absent. À l'appelant de
## le lancer, d'en régler le volume (le volume du catalogue est [method layer_db]) et de le libérer.
func make_layer(id: String) -> AudioStreamPlayer:
	var entry := catalog.sound(id)
	var stream := _stream(catalog.pick_file(id, rng), true)
	if stream == null:
		return null
	var player := AudioStreamPlayer.new()
	player.name = "Couche_" + id
	player.stream = stream
	player.bus = _bus(String(entry.get("bus", "musique")))
	player.volume_db = -60.0
	add_child(player)
	return player


## Volume (dB) du son [param id] dans le catalogue.
func layer_db(id: String) -> float:
	return float(catalog.sound(id).get("volume_db", 0.0))
