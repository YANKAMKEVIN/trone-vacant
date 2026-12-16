class_name PlaceTitle
extends Control
## Nom du lieu à l'arrivée (bible UI/UX) : en haut à gauche, Marcellus 64 px, avec une ligne de
## contexte dessous (« Palais d'Ekondo · le soir de la fête »). Il reste 2,5 s puis s'efface en
## 600 ms. Il ne s'affiche qu'en arrivant (voyage ou partie lancée), pas à chaque porte.

var name_label: Label
var context_label: Label
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.position = Vector2(UiTokens.size("marge_ecran"), UiTokens.size("marge_ecran"))
	add_child(column)
	name_label = UiStyle.label("", "titre", "lieu")
	column.add_child(name_label)
	context_label = UiStyle.label("", "legende")
	column.add_child(context_label)
	for l: Label in [name_label, context_label]:
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.add_theme_color_override("font_outline_color", UiTokens.color("NUIT_FORTE"))
		l.add_theme_constant_override("outline_size", int(UiTokens.size("combat_texte_contour")))
	modulate.a = 0.0


func show_place(place_name: String, context: String) -> void:
	name_label.text = place_name.to_upper()
	context_label.text = context
	context_label.visible = not context.is_empty()
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, UiTokens.duration("panneau_max"))
	_tween.tween_interval(UiTokens.duration("lieu_nom"))
	_tween.tween_property(self, "modulate:a", 0.0, UiTokens.duration("lieu_effacement"))


## Garde le nom affiché tant que [param finished] n'a pas été émis (la scène d'arrivée : le joueur
## sait où il est, retour de Kevin), puis l'efface. Sans effet si le nom ne s'affiche pas.
func keep_until(finished: Signal) -> void:
	if not is_showing():
		return
	if _tween != null:
		_tween.kill()
	modulate.a = 1.0
	finished.connect(_release, CONNECT_ONE_SHOT)


func _release(_scene_id: String = "") -> void:
	if not is_inside_tree():
		return
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, UiTokens.duration("lieu_effacement"))


## Efface tout de suite (un combat commence).
func hide_now() -> void:
	if _tween != null:
		_tween.kill()
	modulate.a = 0.0


func is_showing() -> bool:
	return modulate.a > 0.0 or (_tween != null and _tween.is_running())
