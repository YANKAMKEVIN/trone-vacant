class_name PlaceTitle
extends Control
## Nom du lieu à l'arrivée (bible UI/UX) : en haut à gauche, Marcellus 64 px, avec une ligne de
## contexte dessous (« Palais d'Ekondo · le soir de la fête »). Il reste 2,5 s puis s'efface en
## 600 ms. Il ne s'affiche qu'en arrivant (voyage ou partie lancée), pas à chaque porte.

## Opacité du voile au coin, et son débord autour du texte [D].
const VEIL_ALPHA: float = 0.82
const VEIL_SPREAD: Vector2 = Vector2(1.25, 1.6)

var name_label: Label
var context_label: Label
var _tween: Tween
var _veil: TextureRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil = _build_veil()
	add_child(_veil)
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


## Au centre (grands bustes des dialogues 2D : le coin du haut est pris par un visage).
func set_centered(on: bool) -> void:
	var column := name_label.get_parent() as Control
	var margin := UiTokens.size("marge_ecran")
	var x := margin
	if on:
		x = (get_viewport_rect().size.x - column.get_combined_minimum_size().x) * 0.5
	column.position = Vector2(x, margin)
	for child: Node in column.get_children():
		if child is Label:
			(child as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if on else HORIZONTAL_ALIGNMENT_LEFT
	_veil.visible = not on  # le voile est peint pour le coin ; le contour des lettres suffit au centre


func show_place(place_name: String, context: String) -> void:
	name_label.text = place_name.to_upper()
	context_label.text = context
	context_label.visible = not context.is_empty()
	_veil.size = (name_label.get_parent() as Control).get_combined_minimum_size() * VEIL_SPREAD \
		+ Vector2.ONE * UiTokens.size("marge_ecran") * 2.0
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


## Le nom seul [param hold] secondes, puis effacé en [param fade] secondes, puis [param then] :
## la première réplique n'arrive qu'une fois l'image libre.
func dismiss(hold: float, fade: float, then: Callable) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, UiTokens.duration("panneau_max"))
	_tween.tween_interval(hold)
	_tween.tween_property(self, "modulate:a", 0.0, fade)
	_tween.tween_callback(then)


## Efface tout de suite (un combat commence).
func hide_now() -> void:
	if _tween != null:
		_tween.kill()
	modulate.a = 0.0


## Voile de nuit doux dans le coin du nom : sur un ciel clair ou un sol doré, l'or ne se lisait pas.
func _build_veil() -> TextureRect:
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	var night := UiTokens.color("NUIT_FORTE")
	fade.gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	fade.gradient.colors = PackedColorArray([Color(night, VEIL_ALPHA), Color(night, VEIL_ALPHA * 0.75), Color(night, 0.0)])
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2.ZERO
	fade.fill_to = Vector2(1.0, 0.0)
	var veil := TextureRect.new()
	veil.name = "Voile"
	veil.texture = fade
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return veil


func is_showing() -> bool:
	return modulate.a > 0.0 or (_tween != null and _tween.is_running())
