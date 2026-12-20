class_name WalkingSubtitle
extends Control
## Sous-titre d'une réplique en marchant ([WalkingLines], voie C, lot C4) : en bas, au centre,
## le nom en or puis la phrase, sans panneau ni arrêt du joueur. Apparaît en 250 ms, reste le
## temps de la réplique, s'efface en 400 ms [D]. Une seule à la fois.

const FADE_IN: float = 0.25
const FADE_OUT: float = 0.4
## Hauteur du sous-titre : part de l'écran depuis le haut [D] (au-dessus du joystick et du bouton).
const HEIGHT_SHARE: float = 0.72

var line_label: RichTextLabel
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line_label = RichTextLabel.new()
	line_label.name = "Replique"
	line_label.bbcode_enabled = true
	line_label.fit_content = true
	line_label.scroll_active = false
	line_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line_label.add_theme_font_override("normal_font", UiStyle.font(UiStyle.TEXT_FONT))
	line_label.add_theme_font_size_override("normal_font_size", UiTokens.reading_size("dialogue"))
	line_label.add_theme_color_override("default_color", UiTokens.color("IVOIRE"))
	line_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	line_label.add_theme_constant_override("shadow_offset_y", 2)
	line_label.add_theme_constant_override("shadow_outline_size", 6)
	add_child(line_label)
	modulate.a = 0.0
	_layout()
	resized.connect(_layout)


func _layout() -> void:
	var width := size.x * 0.62
	line_label.custom_minimum_size = Vector2(width, 0)
	line_label.size.x = width
	line_label.position = Vector2((size.x - width) * 0.5, size.y * HEIGHT_SHARE)


## Montre [param text] dit par [param speaker] (nom affiché) pendant [param seconds].
func say(speaker: String, text: String, seconds: float) -> void:
	# Sous-titres coupés (Réglages → Accessibilité) : la réplique reste dans l'historique.
	if not Settings.values.switch("sous_titres"):
		return
	var gold := UiTokens.color("OR").to_html(false)
	line_label.text = "[center][color=#%s]%s[/color]  %s[/center]" % [gold, speaker, text]
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE_IN)
	_tween.tween_interval(seconds)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_OUT)


## Efface tout de suite (une scène commence).
func hide_now() -> void:
	if _tween != null:
		_tween.kill()
	modulate.a = 0.0


func is_showing() -> bool:
	return modulate.a > 0.0 or (_tween != null and _tween.is_running())
