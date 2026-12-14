class_name PadGlyph
extends RefCounted
## Dessin d'un bouton de manette (docs/tech/manette.md), dans la main de l'interface : disque
## NUIT_FORTE cerclé de LAITON, lettre en Barlow Bold IVOIRE, ou forme gravée pour les boutons
## PlayStation (croix, rond, carré, triangle) et les boutons menu et vue. Les boutons de tranche
## (LB, R1, ZL…) sont une pastille allongée. Aucune police n'est sûre d'avoir ✕○□△ : on dessine.


## Dessine [param glyph] ([method PadLayout.glyph]) centré sur [param center], de rayon
## [param radius], sur [param canvas] (dans son [method CanvasItem._draw]).
static func draw(canvas: CanvasItem, center: Vector2, radius: float, glyph: String, alpha: float = 1.0) -> void:
	if glyph.is_empty():
		return
	var night := UiTokens.color("NUIT_FORTE")
	var brass := UiTokens.color("LAITON")
	var ivory := UiTokens.color("IVOIRE")
	night.a *= alpha
	brass.a *= alpha
	ivory.a *= alpha
	var line := maxf(2.0, radius * 0.12)
	var wide := not glyph.begins_with("@") and glyph.length() >= 2
	if wide:
		var half := Vector2(radius * 1.45, radius * 0.82)
		_pill(canvas, Rect2(center - half, half * 2.0), night, brass, line)
	else:
		canvas.draw_circle(center, radius, night)
		canvas.draw_arc(center, radius - line / 2.0, 0.0, TAU, 40, brass, line, true)
	var r := radius * 0.46
	match glyph:
		"@croix":
			canvas.draw_line(center + Vector2(-r, -r), center + Vector2(r, r), ivory, line, true)
			canvas.draw_line(center + Vector2(-r, r), center + Vector2(r, -r), ivory, line, true)
		"@rond":
			canvas.draw_arc(center, r, 0.0, TAU, 32, ivory, line, true)
		"@carre":
			canvas.draw_rect(Rect2(center - Vector2(r, r) * 0.9, Vector2(r, r) * 1.8), ivory, false, line)
		"@triangle":
			var pts := PackedVector2Array([center + Vector2(0, -r * 1.05), center + Vector2(r, r * 0.75),
				center + Vector2(-r, r * 0.75), center + Vector2(0, -r * 1.05)])
			canvas.draw_polyline(pts, ivory, line, true)
		"@menu":
			for k: int in [-1, 0, 1]:
				var y := center.y + k * r * 0.62
				canvas.draw_line(Vector2(center.x - r, y), Vector2(center.x + r, y), ivory, line, true)
		"@vue":
			var s := Vector2(r * 1.1, r * 0.8)
			canvas.draw_rect(Rect2(center - s * 0.75, s), ivory, false, line)
			canvas.draw_rect(Rect2(center - s * 0.25, s), ivory, false, line)
		_:
			_text(canvas, center, radius, glyph, ivory, wide)


## Stick vu de dessus : anneau LAITON, chapeau IVOIRE déplacé de [param offset] (en part du
## rayon, longueur ≤ 1), marqué de [param letter] (« L » ou « R ») ; pour les aides des premières
## minutes.
static func draw_stick(canvas: CanvasItem, center: Vector2, radius: float, offset: Vector2, letter: String,
		alpha: float = 1.0) -> void:
	var night := UiTokens.color("NUIT_FORTE")
	var brass := UiTokens.color("LAITON")
	var ivory := UiTokens.color("IVOIRE")
	night.a *= alpha
	brass.a *= alpha
	ivory.a *= alpha
	canvas.draw_circle(center, radius, night)
	canvas.draw_arc(center, radius - 2.0, 0.0, TAU, 40, brass, maxf(2.0, radius * 0.1), true)
	var knob := center + offset.limit_length(1.0) * radius * 0.45
	canvas.draw_circle(knob, radius * 0.5, ivory)
	_text(canvas, knob, radius * 0.5, letter, night, false)


## Largeur occupée par [param glyph] dessiné au rayon [param radius] (pour poser un texte à côté).
static func width(glyph: String, radius: float) -> float:
	if glyph.is_empty():
		return 0.0
	return radius * (2.9 if not glyph.begins_with("@") and glyph.length() >= 2 else 2.0)


static func _text(canvas: CanvasItem, center: Vector2, radius: float, text: String, color: Color,
		wide: bool) -> void:
	var font := UiStyle.font(UiStyle.BOLD_FONT)
	var size := int(radius * (0.95 if wide else 1.2))
	var measured := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var at := center + Vector2(-measured.x / 2.0, font.get_ascent(size) * 0.5 - font.get_descent(size) * 0.35)
	canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func _pill(canvas: CanvasItem, rect: Rect2, fill: Color, edge: Color, line: float) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(int(line))
	box.set_corner_radius_all(int(rect.size.y / 2.0))
	box.anti_aliasing = true
	canvas.draw_style_box(box, rect)
