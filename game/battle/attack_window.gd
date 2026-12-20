class_name AttackWindow
extends Control
## Un toucher par impact. Le premier seul compte, le cercle suit le temps annoncé par le clip.

signal opened
signal judged(result: Dictionary)
var last_result: Dictionary = {}
var left_handed: bool = false
var airy: bool = false
var _combo_total: int = 1
var window_scale: float = 1.0
var _open: bool = false
var _pressed: bool = false
var _press_us: int = 0
var _start_us: int = 0
var _impact_us: int = 0
var _grade: String = ""
var _count: String = ""
var _until_us: int = 0


func _ready() -> void:
	add_to_group(PauseRules.WINDOW_GROUP)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)


func is_open() -> bool:
	return _open


func open(seconds: float, current: int, total: int) -> void:
	_combo_total = total
	_start_us = Time.get_ticks_usec()
	_impact_us = _start_us + int(maxf(seconds, 0.05) * 1_000_000.0)
	_pressed = false
	_grade = ""
	_open = true
	_count = BattleTiming.text("combo").replace("{actuel}", str(current)).replace("{total}", str(total))
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	queue_redraw()
	opened.emit()


## Ajuste la prévision après un déplacement, une feinte ou un trajet réel.
func retime(seconds: float) -> void:
	if not _open:
		return
	var now := Time.get_ticks_usec()
	_impact_us = now + int(maxf(seconds, 0.0) * 1_000_000.0)
	queue_redraw()


func press() -> void:
	if _open and not _pressed:
		_pressed = true
		_press_us = Time.get_ticks_usec()
		UiStyle.vibrate("toucher")
		queue_redraw()


func resolve() -> String:
	var impact := Time.get_ticks_usec()
	_impact_us = impact
	var late := float(BattleTiming.data().get("fenetres_s", {}).get("bien", 0.16)) * window_scale
	late += float(BattleTiming.data().get("latence_s", 0.03))
	while _open and not _pressed and Time.get_ticks_usec() < impact + int(late * 1_000_000):
		if not is_inside_tree():
			break
		await get_tree().process_frame
	var offset := float(_press_us - impact) / 1_000_000.0 if _pressed else 0.0
	_grade = BattleTiming.judge(_pressed, offset, window_scale)
	last_result = {"resultat": _grade, "toucher": "attaque" if _pressed else "",
		"ecart_s": offset, "diagnostic": ReactionFeedback.diagnose(_grade,
			"attaque" if _pressed else "", offset, true)}
	judged.emit(last_result)
	_open = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_until_us = Time.get_ticks_usec() + int(float(BattleTiming.data().get("feedback_s", 0.26)) * 1_000_000)
	queue_redraw()
	return _grade


func _gui_input(event: InputEvent) -> void:
	if _open and UiStyle.is_tap(event) and event.is_pressed():
		accept_event()
		press()


func _unhandled_input(event: InputEvent) -> void:
	if _open and event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		press()


func _process(_delta: float) -> void:
	if not _open and Time.get_ticks_usec() > _until_us:
		visible = false
		set_process(false)
	queue_redraw()


func _draw() -> void:
	var rect := button_rect()
	var button_size := rect.size
	var backing := CombatUi.airy_panel(true) if airy else CombatUi.panel(true)
	if airy:
		backing.bg_color = UiTokens.color("COMBAT_AERE_COMMANDE")
	draw_style_box(backing, rect)
	var center := ring_center()
	var progress := clampf(float(Time.get_ticks_usec() - _start_us) / maxi(1, _impact_us - _start_us), 0.0, 1.0)
	var ring := UiTokens.size("attaque_anneau")
	var radius := lerpf(UiTokens.size("attaque_anneau_depart"), ring, progress)
	draw_arc(center, ring, 0.0, TAU, 48, UiTokens.color("TURQUOISE"), UiTokens.size("filet") * 2.0, true)
	draw_arc(center, radius, 0.0, TAU, 48, UiTokens.color("OR"), UiTokens.size("filet") * 3.0, true)
	if _open and _pressed and not airy:
		draw_circle(center, radius, Color(UiTokens.color("OR"), 0.35))
	var pad := Manette.is_pad()
	if airy:
		_draw_compact()
	else:
		_label(BattleTiming.text("action"), rect.get_center())
		_label(_count, center - Vector2(0, UiTokens.size("attaque_anneau_depart") + UiTokens.size("espacement")))
		_draw_verdict()
		_label(BattleTiming.text("aide_manette" if pad else "aide"), Vector2(size.x * 0.5, size.y - UiTokens.size("marge_ecran")))
	if pad:
		var r := button_size.y * 0.3
		PadGlyph.draw(self, Vector2(rect.position.x - r - 12.0, rect.get_center().y), r, Manette.glyph("interact"))


func _label(text: String, center: Vector2) -> void:
	var font := UiStyle.font(UiStyle.BOLD_FONT)
	var fs := UiTokens.font_size("bouton")
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	var at := center + Vector2(-width * 0.5, fs * 0.35)
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		int(UiTokens.size("combat_texte_contour")), UiTokens.color("NUIT_FORTE"))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTokens.color("IVOIRE"))


## Le verdict en grand au centre, pour qu'on voie la différence entre toucher juste et manquer.
func _draw_verdict() -> void:
	if _open or _grade == "" or Time.get_ticks_usec() > _until_us:
		return
	var word := ReactionFeedback.word(last_result) if _grade == "rate" else BattleTiming.text(_grade)
	if _grade != "rate":
		var mult := float(BattleTiming.data().get("multiplicateurs", {}).get(_grade, 1.0))
		word += "  +%d %%" % int(round((mult - 1.0) * 100.0))
	var tint := UiTokens.color({"parfait": "OR", "bien": "TURQUOISE"}.get(_grade, "BRAISE"))
	var font := UiStyle.font(UiStyle.BOLD_FONT)
	var fs := int(UiTokens.font_size("bouton") * 2.2)
	var width := font.get_string_size(word, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	var at := Vector2(size.x * 0.5 - width * 0.5, size.y * 0.32)
	draw_string_outline(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		int(UiTokens.size("combat_titre_contour")), UiTokens.color("NUIT_FORTE"))
	draw_string(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tint)


## Géométrie historique, identique dans les deux présentations et pour un gaucher.
func button_rect() -> Rect2:
	var extent := Vector2(UiTokens.size("attaque_bouton_largeur"), UiTokens.size("attaque_bouton_hauteur"))
	var edge := UiTokens.size("attaque_bord")
	var x := edge if left_handed else size.x - edge - extent.x
	return Rect2(Vector2(x, size.y - UiTokens.size("attaque_bas") - extent.y), extent)


func ring_center() -> Vector2:
	var rect := button_rect()
	return rect.position - Vector2(-rect.size.x * 0.5, UiTokens.size("attaque_anneau_depart"))


## Toutes les inscriptions 3D restent près du même timing, sans verdict sur les têtes.
func compact_labels() -> Array[Dictionary]:
	var center := button_rect().get_center()
	var step := UiTokens.size("attaque_texte_ecart")
	var out: Array[Dictionary] = []
	if _open:
		out.append({"text": BattleTiming.text("action_3d"), "center": center - Vector2(0, step), "fs": UiTokens.font_size("bouton"), "tint": UiTokens.color("IVOIRE")})
		if not _pressed:
			out.append({"text": BattleTiming.text("aide_3d"), "center": center + Vector2(0, step), "fs": UiTokens.font_size("legende"), "tint": UiTokens.color("IVOIRE")})
	elif not _grade.is_empty() and Time.get_ticks_usec() <= _until_us:
		var word := ReactionFeedback.word(last_result) if _grade == "rate" else BattleTiming.text(_grade)
		out.append({"text": word, "center": center - Vector2(0, step), "fs": UiTokens.font_size("bouton"), "tint": UiTokens.color({"parfait": "OR", "bien": "TURQUOISE"}.get(_grade, "BRAISE"))})
		if _grade != "rate":
			var mult := float(BattleTiming.data().get("multiplicateurs", {}).get(_grade, 1.0))
			out.append({"text": "+%d %%" % int(round((mult - 1.0) * 100.0)), "center": center + Vector2(0, step), "fs": UiTokens.font_size("legende"), "tint": UiTokens.color("IVOIRE")})
	if _combo_total > 1:
		out.append({"text": _count, "center": ring_center() - Vector2(0, UiTokens.size("attaque_anneau_depart") + UiTokens.size("espacement")), "fs": UiTokens.font_size("legende"), "tint": UiTokens.color("IVOIRE")})
	return out


func _draw_compact() -> void:
	var font := UiStyle.font(UiStyle.TEXT_FONT)
	for label in compact_labels():
		var text := String(label.text)
		var fs := int(label.fs)
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		var origin: Vector2 = label.center + Vector2(-width * 0.5, fs * 0.35)
		CombatUi.draw_word_support(self, font, fs, text, origin, 1.0, fs < UiTokens.font_size("bouton"))
		draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
			int(UiTokens.size("combat_aere_texte_contour")), UiTokens.color("NUIT_FORTE"))
		draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, label.tint)
