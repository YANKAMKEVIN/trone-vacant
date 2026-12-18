class_name DefenseWindow
extends Control
## Fenêtre d'esquive et de parade du tour ennemi ([BattleDefense]). Pendant l'élan de l'ennemi :
## un cercle d'or se resserre sur la tête de chaque allié visé et se pose sur l'anneau au moment de
## l'impact ; deux grands boutons ronds au bord du pouce (à gauche pour un gaucher). Toucher
## ESQUIVE, ou PARADE (le bouton, ou n'importe où ailleurs sur l'écran) ; un seul toucher compte.
## Coup au sol (lot A3) : le bouton SAUTER s'allume au-dessus de la parade, et toucher ailleurs
## saute. Feinte : le cercle n'apparaît qu'après elle (un toucher pendant la feinte est trop tôt).
## Le jugement mesure l'écart avec l'impact réel (pas l'impact prévu) : une hésitation de la mise
## en scène ne fausse rien. Dessin 2D seul, et seulement pendant la fenêtre (perf mobile).
## Clavier (ordinateur) : `parade` (K), `esquive` (J), `saut` (L) ; manette : RB, X, Y [D] (data/input/manette.json),
## dessinés au-dessus des boutons.

## Toucher reçu : « esquive », « parade » ou « saut ».
signal pressed_kind(kind: String)
signal judged(result: Dictionary)

const RING_START: float = 150.0
const RING_END: float = 46.0
const PARRY_RADIUS: float = 118.0
const DODGE_RADIUS: float = 92.0
const JUMP_RADIUS: float = 84.0

## Multiplicateur des fenêtres (accessibilité : « large », « très large »).
var window_scale: float = 1.0
var left_handed: bool = false
var airy: bool = false
var _open: bool = false
var _anchors: Array[Vector2] = []
## Facultatif : les cibles suivent la caméra du duel, sans toucher à son horloge de jugement.
var anchor_provider: Callable
var _opened_us: int = 0
var _impact_us: int = 0
var _press_kind: String = ""
var _press_us: int = 0
var _flash_kind: String = ""
var _flash_until_us: int = 0
## Coup au sol en cours (bouton SAUTER) ; feinte : le cercle se montre à partir de cet instant.
var _ground: bool = false
var sequence: String = ""
var _sequence_total: int = 1
var tell: String = ""
var _ring_from_us: int = 0


func _ready() -> void:
	var host := get_parent()
	while host != null:
		if host is BattleScene:
			airy = not host.stage is BattleStage2D
			break
		host = host.get_parent()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)


func is_open() -> bool:
	return _open


## Ouvre la fenêtre : impact attendu dans [param seconds] (réelles), cercles sur [param anchors] ;
## [param hidden_s] : feinte, sans cercle au début ; [param ground] : coup au sol (SAUTER).
func open(anchors: Array[Vector2], seconds: float, hidden_s: float = 0.0, ground: bool = false) -> void:
	_anchors = anchors
	_ground = ground
	_ring_from_us = Time.get_ticks_usec() + int(maxf(hidden_s, 0.0) * 1_000_000.0)
	_opened_us = _ring_from_us
	_impact_us = Time.get_ticks_usec() + int(maxf(seconds, 0.05) * 1_000_000.0)
	_opened_us = mini(_opened_us, _impact_us - 50_000)
	_press_kind = ""
	_flash_kind = ""
	_open = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	queue_redraw()


## Recale le cercle au changement de phase, sans effacer un toucher déjà reçu.
func retime(seconds: float) -> void:
	if not _open:
		return
	var now := Time.get_ticks_usec()
	_impact_us = now + int(maxf(seconds, 0.0) * 1_000_000.0)
	_ring_from_us = mini(_ring_from_us, now)
	_opened_us = mini(_opened_us, now)
	queue_redraw()


## Un toucher (le premier seulement : appuyer au hasard ne paie pas).
func press(kind: String) -> void:
	if not _open or not _press_kind.is_empty():
		return
	_press_kind = kind
	_press_us = Time.get_ticks_usec()
	pressed_kind.emit(kind)
	queue_redraw()


## Appelé à l'impact réel : attend un toucher tardif encore valable, juge, puis ferme.
## Renvoie {resultat, toucher, ecart_s}.
func resolve() -> Dictionary:
	var impact := Time.get_ticks_usec()
	_impact_us = impact
	var limit := impact + int(BattleDefense.late_limit(window_scale) * 1_000_000.0)
	while _open and _press_kind.is_empty() and Time.get_ticks_usec() < limit and is_inside_tree():
		await get_tree().process_frame
	var offset := float(_press_us - impact) / 1_000_000.0 if not _press_kind.is_empty() else 0.0
	var result := BattleDefense.judge(_press_kind, offset, window_scale)
	if not BattleDefense.fits(result, "sol" if _ground else "coup"):
		result = "rate"
	_close(result)
	var report := {"resultat": result, "toucher": _press_kind, "ecart_s": offset,
		"diagnostic": ReactionFeedback.diagnose(result, _press_kind, offset, false, _ground)}
	judged.emit(report)
	return report


func _close(result: String) -> void:
	_open = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_kind = result
	_flash_until_us = Time.get_ticks_usec() + 260_000


func _process(_delta: float) -> void:
	if not _open and Time.get_ticks_usec() > _flash_until_us:
		visible = false
		set_process(false)
		return
	queue_redraw()


func set_sequence(current: int, total: int) -> void:
	_sequence_total = total
	sequence = BattleTiming.text("chaine").replace("{actuel}", str(current)).replace("{total}", str(total))
	queue_redraw()


func _parry_center() -> Vector2:
	var s := size if size != Vector2.ZERO else get_viewport_rect().size
	var x := s.x - 200.0 if not left_handed else 200.0
	return Vector2(x, s.y - 230.0)


func _jump_center() -> Vector2:
	var p := _parry_center()
	return Vector2(p.x, p.y - PARRY_RADIUS - JUMP_RADIUS - 24.0)


func _dodge_center() -> Vector2:
	var s := size if size != Vector2.ZERO else get_viewport_rect().size
	var x := s.x - 440.0 if not left_handed else 440.0
	return Vector2(x, s.y - 140.0)


## Reçu avant l'interface (_input) : aucun panneau ne peut avaler le toucher, et le toucher réel
## comme sa copie émulée en souris sont acceptés (le premier seul compte, voir [method press]).
func _input(event: InputEvent) -> void:
	_tap(event)


func _gui_input(event: InputEvent) -> void:
	_tap(event)


func _tap(event: InputEvent) -> void:
	if not _open:
		return
	var at := Vector2.ZERO
	var touch := event as InputEventScreenTouch
	var mouse := event as InputEventMouseButton
	if touch != null and touch.pressed:
		at = touch.position
	elif mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		at = mouse.position
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()
	if at.distance_to(_dodge_center()) <= DODGE_RADIUS * 1.15:
		press("esquive")
	elif at.distance_to(_parry_center()) <= PARRY_RADIUS * 1.15:
		press("parade")
	else:
		press("saut" if _ground else "parade")


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("parade"):
		press("parade")
	elif event.is_action_pressed("esquive"):
		press("esquive")
	elif event.is_action_pressed("saut"):
		press("saut")


## Fond sombre derrière les annonces [param lines] centrées sur [param first] : en blanc fin sur un
## ciel clair, « PAREZ » ne se lisait pas.
static func cue_panel(font: Font, fs: int, lines: Array, first: Vector2) -> Rect2:
	var wide := 0.0
	var count := 0
	for i in lines.size():
		if not String(lines[i]).is_empty():
			wide = maxf(wide, font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			count = i + 1
	var pad := UiTokens.size("espacement")
	var height := count * (fs + pad) + pad
	return Rect2(first.x - wide * 0.5 - pad * 2.0, first.y - fs - pad, wide + pad * 4.0, height)


## Bas des trois lignes d'annonce (geste, enchaînement, signal) : les plaques restent dessous.
static func cue_bottom() -> float:
	var line := UiTokens.font_size("bouton") + UiTokens.size("espacement")
	return UiTokens.size("marge_ecran") * 2.0 + 3.0 * line


## Opacité de la fenêtre : pleine tant qu'elle est ouverte, puis elle s'éteint en 0,26 s après
## le jugement (le libellé « COUP · ATTENDEZ L'IMPACT » restait plein pendant la parade réussie).
static func fade(open_: bool, now_us: int, until_us: int) -> float:
	return 1.0 if open_ else clampf(float(until_us - now_us) / 260_000.0, 0.0, 1.0)


func _draw() -> void:
	var now := Time.get_ticks_usec()
	var gold := UiTokens.color("OR")
	var turq := UiTokens.color("TURQUOISE")
	var ivory := UiTokens.color("IVOIRE")
	var night := UiTokens.color("NUIT_FORTE")
	var alpha := fade(_open, now, _flash_until_us)
	_draw_cues(alpha)
	# Cercles qui se resserrent sur les têtes visées.
	var span := float(maxi(1, _impact_us - _opened_us))
	var p := clampf(float(now - _opened_us) / span, 0.0, 1.0)
	var radius := lerpf(RING_START, RING_END, p * p)
	for at in current_anchors():
		draw_arc(at, RING_END, 0.0, TAU, 48, Color(turq, 0.85 * alpha), 4.0, true)
		if _open and now >= _ring_from_us:
			draw_arc(at, radius, 0.0, TAU, 48, Color(gold, 0.35 + 0.6 * p), 3.0 + 5.0 * p, true)
		elif _flash_kind in BattleDefense.RESULTS:
			draw_circle(at, RING_END * (1.0 + (1.0 - alpha) * 0.8), Color(gold, 0.35 * alpha))
	_button(_parry_center(), PARRY_RADIUS, I18n.t("PARADE"), "parade", gold, ivory, night, alpha)
	_button(_dodge_center(), DODGE_RADIUS, I18n.t("ESQUIVE"), "esquive", turq, ivory, night, alpha)
	if _ground:
		_button(_jump_center(), JUMP_RADIUS, I18n.t("SAUTER"), "saut", ivory, ivory, night, alpha)


func _button(at: Vector2, r: float, text: String, kind: String, tint: Color, ivory: Color,
		night: Color, alpha: float) -> void:
	var chosen := _press_kind == kind
	var success := not _open and chosen and _flash_kind in BattleDefense.RESULTS
	var missed := not _open and chosen and _flash_kind == "rate"
	var fill := Color(night, (UiTokens.size("combat_aere_defense_opacite") if airy else 0.78) * alpha)
	if airy:
		fill = Color(night, UiTokens.size("combat_defense_fond_repos") * alpha)
	elif success:
		fill = Color(tint, 0.85 * alpha)
	elif chosen:
		fill = Color(tint, 0.45 * alpha)
	draw_circle(at, r, fill)
	var rim := UiTokens.color("ETEINT") if missed else tint
	draw_arc(at, r, 0.0, TAU, 64, Color(rim, alpha), UiTokens.size("combat_aere_filet") if airy else 5.0, true)
	if airy and (success or (chosen and _open)):
		var end := -PI * 0.5 + TAU * UiTokens.size("combat_defense_arc_fraction") * alpha
		draw_arc(at, r, -PI * 0.5, end, 32, Color(tint, alpha),
			UiTokens.size("combat_defense_arc_filet"), true)
	if not airy:
		draw_arc(at, r - 12.0, 0.0, TAU, 64, Color(rim, 0.35 * alpha), 2.0, true)
	var font := UiStyle.font(UiStyle.TITLE_FONT)
	var fs := 34 if kind == "parade" else 28
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
	if airy:
		_draw_text_support(font, fs, text, at + Vector2(-w * 0.5, fs * 0.35), alpha)
		draw_string_outline(font, at + Vector2(-w * 0.5, fs * 0.35), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(UiTokens.size("combat_aere_texte_contour")), Color(night, alpha))
	draw_string(font, at + Vector2(-w * 0.5, fs * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
		Color(ivory if airy or not success else night, alpha))
	if Manette.is_pad():
		PadGlyph.draw(self, at + Vector2(0.0, -r - 30.0), 26.0, Manette.glyph(kind), alpha)


func current_anchors() -> Array[Vector2]:
	if anchor_provider.is_valid(): _anchors.assign(anchor_provider.call())
	return _anchors


func visible_cues() -> Array[String]:
	return DefenseCueLayout.lines(airy, _ground, sequence, _sequence_total, tell)


func _draw_cues(alpha: float) -> void:
	var lines := visible_cues()
	var font := UiStyle.font(UiStyle.TEXT_FONT if airy else UiStyle.BOLD_FONT)
	var fs := UiTokens.font_size("bouton")
	var pad := UiTokens.size("espacement")
	var at := Vector2(get_viewport_rect().size.x * 0.5, UiTokens.size("marge_ecran") * 2.0)
	var backing := CombatUi.airy_panel() if airy else CombatUi.panel()
	if airy:
		backing.bg_color = UiTokens.color("COMBAT_AERE_COMMANDE")
	backing.bg_color.a *= alpha
	backing.border_color.a *= alpha
	var bounds := cue_panel(font, fs, lines, at)
	if not airy:
		draw_style_box(backing, bounds)
	for i in lines.size():
		var text := lines[i]
		var text_size := UiTokens.font_size("legende") if airy and i > 0 else fs
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, text_size).x
		var origin := at - Vector2(width * 0.5, 0)
		if airy:
			_draw_text_support(font, text_size, text, origin, alpha)
		var contour := UiTokens.size("combat_aere_texte_contour" if airy else "combat_texte_contour")
		draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size,
			int(contour), Color(UiTokens.color("NUIT_FORTE"), alpha))
		draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size,
			Color(UiTokens.color("IVOIRE"), alpha))
		at.y += text_size + pad


func _draw_text_support(font: Font, fs: int, text: String, origin: Vector2, alpha: float) -> void:
	if text.is_empty():
		return
	draw_texture_rect(CombatUi.defense_scrim(), CombatUi.defense_support_bounds(font, fs, text, origin),
		false, Color(1, 1, 1, alpha))
