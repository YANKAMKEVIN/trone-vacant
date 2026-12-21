class_name AudioDuck
extends Node
## Ducking et coupures de l'audio (enfant de l'autoload `Audio`), d'après [DuckMix] :
## - baisses en douceur de la musique et des ambiances (dialogue, sous-titre sonore, pause) par un
##   effet « duck » (Amplify) ajouté à chaque bus concerné, en plus du réglage du joueur ;
## - menu de pause : effets et ambiances mis en pause, reprise au même endroit ;
## - mise en arrière-plan de l'appli : tout se coupe (bus Master muet, lecteurs en pause), reprise
##   au retour. `process_mode` ALWAYS : le fondu continue dans un arbre en pause.

const EFFECT := "duck"
const MASTER := "Master"
## Bus dont les lecteurs sont mis en pause avec le menu de pause (la musique continue, atténuée).
const PAUSED_BUSES: Array[String] = ["Effets", "Ambiances"]

var mix: DuckMix
var background: bool = false
var _world_pause := AudioSuspend.new()
var _all := AudioSuspend.new()
var _effects: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mix = DuckMix.create()
	_world_pause.filter = func(p: Node) -> bool: return PAUSED_BUSES.has(str(p.get("bus")))
	attach_effects()
	SoundCaptions.duck_sink = hold


## Ajoute l'effet « duck » aux bus de [member mix] (déjà présent : réutilisé).
func attach_effects() -> void:
	_effects.clear()
	for bus in mix.buses():
		var index := AudioServer.get_bus_index(bus)
		if index < 0:
			continue
		var fx: AudioEffectAmplify = null
		for i in AudioServer.get_bus_effect_count(index):
			var e := AudioServer.get_bus_effect(index, i)
			if e is AudioEffectAmplify and e.resource_name == EFFECT:
				fx = e
		if fx == null:
			fx = AudioEffectAmplify.new()
			fx.resource_name = EFFECT
			AudioServer.add_bus_effect(index, fx)
		_effects[bus] = fx


func _process(delta: float) -> void:
	if mix.step(delta):
		apply()


## Copie les niveaux lissés sur les effets des bus.
func apply() -> void:
	for bus: String in _effects:
		(_effects[bus] as AudioEffectAmplify).volume_db = float(mix.current.get(bus, 0.0))


func set_duck(reason: String, on: bool) -> void:
	mix.set_reason(reason, on)


func hold(reason: String, seconds: float) -> void:
	mix.hold(reason, seconds)


## Niveau de baisse (dB) actuellement posé sur [param bus] ; 0 sans effet.
func level_db(bus: String) -> float:
	var fx: AudioEffectAmplify = _effects.get(bus)
	return 0.0 if fx == null else fx.volume_db


## Menu de pause ouvert (vrai) ou refermé : musique atténuée, effets et ambiances en pause.
func set_world_paused(on: bool) -> void:
	mix.set_reason("pause", on)
	if on:
		_world_pause.suspend(get_tree().root)
	else:
		_world_pause.resume()


## Appli en arrière-plan (vrai) ou de retour : tout se coupe, puis reprend où il en était.
func set_background(on: bool) -> void:
	if on == background:
		return
	background = on
	var master := AudioServer.get_bus_index(MASTER)
	AudioServer.set_bus_mute(master, on)
	if on:
		_all.suspend(get_tree().root)
	else:
		_all.resume()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			set_background(true)
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			set_background(false)
