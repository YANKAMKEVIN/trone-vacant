class_name StoryCard
extends Control
## Carton de cinéma (étape `{"evenement": "carton", "texte": "…", "duree": 3.0}`) : l'écran
## passe au noir, une ligne en Marcellus IVOIRE au centre (« Sept ans plus tard. »), puis le
## noir se lève. Le saut de 7 ans du chapitre 1 (dossier 01).

signal done

const FADE_S: float = 0.8
const DEFAULT_S: float = 3.0

var shade: ColorRect
var line: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade = ColorRect.new()
	# Opaque : le jeton NUIT laisse passer le décor, et un carton de nuit montrait la place en plein jour.
	shade.color = Color(UiTokens.color("NUIT"), 1.0)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	line = UiStyle.label("", "titre", "titre_ecran")
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(line)
	modulate.a = 0.0
	visible = false


## Montre [param text] pendant [param seconds] secondes, puis émet [signal done].
## Avec [param keep], seul le texte s'efface : le noir tient jusqu'à ce qu'un rêve le recouvre.
func play(text: String, seconds: float = DEFAULT_S, keep: bool = false, at_black: Callable = Callable()) -> void:
	line.text = text
	line.modulate.a = 1.0
	visible = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FADE_S)
	if at_black.is_valid(): tween.tween_callback(at_black)
	tween.tween_interval(maxf(0.1, seconds))
	tween.tween_property(line if keep else self, "modulate:a", 0.0, FADE_S)
	await tween.finished
	visible = keep
	done.emit()


## Lève un noir tenu (rêve terminé sans voyage, ou rêve non joué).
func release() -> void:
	if not visible: return
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_S)
	await tween.finished
	visible = false


## Tient l'écran noir, sans texte, jusqu'à ce que le lieu soit remplacé (fin de rêve avant un voyage).
func hold() -> void:
	line.text = ""
	line.modulate.a = 1.0
	modulate.a = 1.0
	visible = true


func is_showing() -> bool:
	return visible
