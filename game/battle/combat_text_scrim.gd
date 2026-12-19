class_name CombatTextScrim
extends Control
## Un fond diffus sous le texte seul ; ne change ni sa taille ni sa zone tactile.

var _texture: GradientTexture2D


static func attach(label: Label) -> void:
	var scrim := CombatTextScrim.new()
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim.show_behind_parent = true
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.offset_left = -UiTokens.size("combat_texte_soutien_x")
	scrim.offset_right = UiTokens.size("combat_texte_soutien_x")
	scrim.offset_top = -UiTokens.size("combat_texte_soutien_y")
	scrim.offset_bottom = UiTokens.size("combat_texte_soutien_y")
	label.add_child(scrim)


func _ready() -> void:
	_texture = CombatUi.text_scrim()


func _draw() -> void:
	if _texture != null:
		draw_texture_rect(_texture, Rect2(Vector2.ZERO, size), false)
