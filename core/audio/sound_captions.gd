class_name SoundCaptions
extends RefCounted
## Sous-titres des sons importants (`data/audio/legendes.json`, réglage « Sous-titres ») : quand un
## son qui compte pour comprendre la scène se joue ([SoundCues]), ou quand la discrétion l'annonce
## (« pas_garde »), une courte mention part vers [member sink] ([SoundCaptionBar]). Un délai de grâce
## par légende évite de répéter la même mention. Logique pure : sans lecteur, sans écran.

const PATH: String = "res://data/audio/legendes.json"

## Reçoit (texte, durée en s) ; vide : rien n'est affiché.
static var sink: Callable = Callable()
## Reçoit (raison, durée en s) quand une légende `important` part : creux sous le son ([AudioDuck]).
static var duck_sink: Callable = Callable()
## Horloge en secondes (les tests la remplacent).
static var clock: Callable = Callable()
## Réglage « Sous-titres » (les tests le remplacent) ; vide : [member Settings.values].
static var enabled: Callable = Callable()
static var _data: Dictionary = {}
static var _last: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Légende du son [param sound_id] du catalogue ("" : aucune).
static func legend_of(sound_id: String) -> String:
	return str((data().get("sons", {}) as Dictionary).get(sound_id, ""))


## Texte affiché de la légende [param legend] ("" : légende inconnue).
static func text_of(legend: String) -> String:
	return str(((data().get("legendes", {}) as Dictionary).get(legend, {}) as Dictionary).get("texte", ""))


static func _now() -> float:
	return float(clock.call()) if clock.is_valid() else Time.get_ticks_msec() / 1000.0


static func _on() -> bool:
	if enabled.is_valid():
		return bool(enabled.call())
	var tree := Engine.get_main_loop() as SceneTree
	var settings: Node = tree.root.get_node_or_null("Settings") if tree != null else null
	return settings == null or bool(settings.values.switch("sous_titres"))


## Annonce la légende [param legend] (les légendes `important` creusent aussi la musique, même
## réglage « Sous-titres » éteint) ; rend vrai si elle part à l'écran (réglage tenu, légende connue,
## délai de grâce écoulé, affichage présent).
static func announce(legend: String) -> bool:
	var spec: Dictionary = (data().get("legendes", {}) as Dictionary).get(legend, {})
	if bool(spec.get("important", false)) and duck_sink.is_valid():
		duck_sink.call("sous_titre", float(data().get("creux_s", 1.5)))
	if spec.is_empty() or not sink.is_valid() or not _on():
		return false
	var now := _now()
	if _last.has(legend) and now - float(_last[legend]) < float(spec.get("grace", 2.0)):
		return false
	_last[legend] = now
	sink.call(str(spec.get("texte", "")), float(spec.get("duree", 2.5)))
	return true


## Annonce la légende du son [param sound_id], s'il en a une.
static func announce_sound(sound_id: String) -> bool:
	var legend := legend_of(sound_id)
	return not legend.is_empty() and announce(legend)


## Oublie les délais de grâce (changement de lieu, tests).
static func reset() -> void:
	_last.clear()
