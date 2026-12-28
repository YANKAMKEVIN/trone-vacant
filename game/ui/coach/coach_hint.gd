class_name CoachHint
extends Control
## Une aide des premières minutes à l'écran ([TutorialCoach]) : une bulle de verre courte posée
## près de la commande, et le geste dessiné dessus (pouce fantôme qui glisse dans le joystick,
## pouce qui balaie la moitié droite, anneau qui pulse autour d'un bouton). Apparaît par un fondu
## de 0,3 s ; acquise, la bulle passe au turquoise avec une coche, puis s'efface. Mouvements
## réduits : le geste ne boucle pas, seul l'anneau reste.

const FADE: float = 0.3
const LEARNED_HOLD: float = 0.6
const BUBBLE_WIDTH: float = 620.0
const LOOP: float = 1.6
const SWIPE: float = 150.0

## Aide affichée ({} = aucune) ; ancre : rectangle de la commande à l'écran.
var hint: Dictionary = {}
var anchor: Rect2 = Rect2()
## Joystick au repos : centre et rayon (geste glisser_haut / glisser_loin).
var stick_center: Vector2 = Vector2.ZERO
var stick_radius: float = 130.0
var reduced_motion: bool = false
var bubble: PanelContainer
var label: Label
var _time: float = 0.0
var _learned: bool = false
var _tween: Tween
var _exclusions: Array[Rect2] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble = PanelContainer.new()
	bubble.name = "Bulle"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_theme_stylebox_override("panel", UiStyle.flat_panel("NUIT_FORTE", "LAITON"))
	add_child(bubble)
	label = UiStyle.label("", "texte")
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = BUBBLE_WIDTH
	label.add_theme_font_size_override("font_size", UiTokens.reading_size("dialogue"))
	bubble.add_child(label)
	modulate.a = 0.0
	visible = false
	_fit()
	get_viewport().size_changed.connect(_fit)
	Manette.device_changed.connect(_on_device_changed)


func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size


## Montre [param shown] posée sur [param at] (rectangle de la commande).
func present(shown: Dictionary, at: Rect2) -> void:
	hint = shown
	anchor = at
	_learned = false
	_time = 0.0
	label.text = text_for(shown)
	bubble.add_theme_stylebox_override("panel", UiStyle.flat_panel("NUIT_FORTE", "LAITON"))
	bubble.reset_size()
	visible = true
	_fade_to(1.0, 0.0)
	_place_bubble()
	queue_redraw()


## Phrase de [param shown] pour l'appareil utilisé en dernier : à la manette, « texte_manette »
## avec le nom de ses boutons ([method Manette.fill]), sinon la phrase du toucher.
static func text_for(shown: Dictionary) -> String:
	var pad := str(shown.get("texte_manette", ""))
	if Manette.is_pad() and not pad.is_empty():
		return Manette.fill(pad)
	return str(shown.get("texte", ""))


func _on_device_changed(_kind: String) -> void:
	if hint.is_empty():
		return
	label.text = text_for(hint)
	_place_bubble()
	queue_redraw()


## L'aide est acquise : coche turquoise, puis fondu.
func learned() -> void:
	if hint.is_empty():
		return
	_learned = true
	bubble.add_theme_stylebox_override("panel", UiStyle.flat_panel("NUIT_FORTE", "TURQUOISE", true))
	_fade_to(0.0, LEARNED_HOLD)
	queue_redraw()


## Efface l'aide sans coche (temps écoulé, scène qui commence…).
func dismiss() -> void:
	if not hint.is_empty():
		_fade_to(0.0, 0.0)


func is_showing() -> bool:
	return visible and not hint.is_empty()


## Recale l'ancre (la commande a bougé : rotation de l'écran, bouton qui apparaît).
func move_anchor(at: Rect2) -> void:
	if at != anchor:
		anchor = at
		_place_bubble()


## Les notifications gardent leur place ; l’aide reste lisible et son temps de lecture continue.
func avoid(rectangles: Array[Rect2]) -> void:
	if rectangles == _exclusions: return
	_exclusions.assign(rectangles)
	_place_bubble()


func _fade_to(alpha: float, delay: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	if delay > 0.0:
		_tween.tween_interval(delay)
	_tween.tween_property(self, "modulate:a", alpha, FADE)
	if alpha <= 0.0:
		_tween.tween_callback(func() -> void:
			visible = false
			hint = {})


## Bulle à côté de l'ancre, toujours dans l'écran : au-dessus du joystick, à gauche des boutons
## de droite, au centre de la moitié droite pour la caméra.
func _place_bubble() -> void:
	bubble.reset_size()
	var b := bubble.size
	var gap := UiTokens.size("espacement") * 2.0
	var at := Vector2.ZERO
	match str(hint.get("ancre", "")):
		"joystick":
			at = Vector2(anchor.position.x, anchor.position.y - gap - b.y)
		"camera":
			at = anchor.get_center() - Vector2(b.x / 2.0, b.y + SWIPE * 0.6)
		"menu", "sceau":
			at = Vector2(anchor.position.x - gap - b.x, anchor.position.y)
		_:
			at = Vector2(anchor.position.x - gap - b.x, anchor.get_center().y - b.y / 2.0)
	var margin := UiTokens.size("marge_ecran") * 0.5
	at.x = clampf(at.x, margin + 64.0, maxf(margin + 64.0, size.x - b.x - margin))
	at.y = clampf(at.y, margin, maxf(margin, size.y - b.y - margin))
	for blocked: Rect2 in _exclusions:
		if Rect2(at, b).intersects(blocked):
			at.y = blocked.end.y + gap
	at.y = clampf(at.y, margin, maxf(margin, size.y - b.y - margin))
	bubble.position = at


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	if hint.is_empty():
		return
	if _learned:
		_check()
		return
	var t := fmod(_time, LOOP) / LOOP
	if reduced_motion:
		t = 0.5
	if Manette.is_pad():
		_pad_gesture(t)
		return
	match str(hint.get("geste", "aucun")):
		"glisser_haut":
			_thumb_in_stick(t, 0.7)
		"glisser_loin":
			_thumb_in_stick(t, 1.0)
		"glisser_cote":
			_thumb_swipe(t)
		"toucher":
			_ring(t)


## À la manette : le bouton ou le stick dessiné contre le bord gauche de la bulle, qui pulse ;
## le chapeau du stick part vers le haut (marcher, courir) ou sur le côté (regarder).
func _pad_gesture(t: float) -> void:
	var at := bubble.position + Vector2(-52.0, bubble.size.y / 2.0)
	var ease := clampf(t / 0.7, 0.0, 1.0)
	ease = ease * ease * (3.0 - 2.0 * ease)
	match str(hint.get("ancre", "")):
		"joystick":
			var reach := 1.0 if str(hint.get("geste", "")) == "glisser_loin" else 0.7
			PadGlyph.draw_stick(self, at, 34.0, Vector2(0.0, -reach * ease), "L")
		"camera":
			PadGlyph.draw_stick(self, at, 34.0, Vector2(sin(t * TAU), 0.0), "R")
		"action":
			PadGlyph.draw(self, at, 30.0, Manette.glyph("interact"))
		"menu":
			PadGlyph.draw(self, at, 30.0, Manette.glyph("menu"))
		_:
			return
	var pulse := UiTokens.color("TURQUOISE")
	pulse.a = 0.8 * (1.0 - t)
	draw_arc(at, 38.0 + 16.0 * t, 0.0, TAU, 48, pulse, 3.0, true)


## Pouce fantôme qui part du centre du joystick vers le haut ([param reach] du rayon).
func _thumb_in_stick(t: float, reach: float) -> void:
	var ring := UiTokens.color("TURQUOISE")
	ring.a = 0.55
	draw_arc(stick_center, stick_radius, 0.0, TAU, 64, ring, UiTokens.size("filet") * 3.0, true)
	var ease := clampf(t / 0.7, 0.0, 1.0)
	ease = ease * ease * (3.0 - 2.0 * ease)
	var at := stick_center + Vector2(0.0, -stick_radius * reach * ease)
	var thumb := UiTokens.color("IVOIRE")
	thumb.a = 0.55 * (1.0 - maxf(0.0, t - 0.75) / 0.25)
	draw_circle(at, UiTokens.size("joystick_pastille") / 2.0, thumb)
	if reach >= 1.0:
		var tip := stick_center + Vector2(0.0, -stick_radius)
		draw_arc(tip, 18.0 + 10.0 * t, 0.0, TAU, 32, ring, 3.0, true)


## Pouce qui balaie l'écran de gauche à droite, avec deux chevrons.
func _thumb_swipe(t: float) -> void:
	var center := anchor.get_center()
	var x := sin(t * TAU) * SWIPE
	var thumb := UiTokens.color("IVOIRE")
	thumb.a = 0.55
	draw_circle(center + Vector2(x, 0.0), UiTokens.size("joystick_pastille") / 2.0, thumb)
	var line := UiTokens.color("TURQUOISE")
	line.a = 0.6
	draw_line(center - Vector2(SWIPE, 0.0), center + Vector2(SWIPE, 0.0), line, 3.0, true)
	for side in [-1.0, 1.0]:
		var tip := center + Vector2(side * (SWIPE + 28.0), 0.0)
		draw_polyline(PackedVector2Array([tip + Vector2(-side * 18.0, -18.0), tip,
			tip + Vector2(-side * 18.0, 18.0)]), line, 4.0, true)


## Anneau qui s'élargit autour de la commande, comme une onde.
func _ring(t: float) -> void:
	var center := anchor.get_center()
	var radius := maxf(anchor.size.x, anchor.size.y) / 2.0
	var c := UiTokens.color("TURQUOISE")
	c.a = 0.8 * (1.0 - t)
	draw_arc(center, radius + 6.0 + 30.0 * t, 0.0, TAU, 72, c, 5.0, true)
	var steady := UiTokens.color("LUEUR")
	draw_arc(center, radius + 4.0, 0.0, TAU, 72, steady, 3.0, true)


## Coche turquoise dans un disque, contre le bord gauche de la bulle (dessinée : aucune police
## n'est sûre d'avoir le glyphe).
func _check() -> void:
	var r := 26.0
	var c := bubble.position + Vector2(-r - 10.0, bubble.size.y / 2.0)
	draw_circle(c, r, UiTokens.color("NUIT_FORTE"))
	draw_arc(c, r, 0.0, TAU, 48, UiTokens.color("TURQUOISE"), 3.0, true)
	draw_polyline(PackedVector2Array([c + Vector2(-11, 1), c + Vector2(-3, 9), c + Vector2(12, -8)]),
		UiTokens.color("TURQUOISE"), 5.0, true)
