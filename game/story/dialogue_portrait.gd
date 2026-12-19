class_name DialoguePortrait
extends Control
## Visage peint de celui qui parle (Trône vacant 2D), dans un cadre posé sur l'angle du panneau de
## dialogue : à gauche pour Kamé, à droite pour les autres. Il entre quand la parole change de
## bouche et change d'expression avec l'humeur quand sa planche en a plusieurs.
## Rien ne s'affiche sans visage peint (data/deux_d/portraits.json).

## Fond du cadre, accordé aux bustes peints sur fond sombre : haut et bas [D].
const BACK_TOP: Color = Color("3a2b2c")
const BACK_BOTTOM: Color = Color("171019")
## Entrée d'un nouveau visage : durée (s) et glissement (part du cadre) [D].
const ENTER_SECONDS: float = 0.22
const ENTER_SLIDE: float = 0.14

var _frame: Panel = Panel.new()
var _inside: Control = Control.new()
var _rect: TextureRect = TextureRect.new()
var _panel: DialoguePanel
var _has_art: bool = false
var _who: String = ""
var _tween: Tween
var _bust: DialogueBust
var _plate: DialogueNameplate = DialogueNameplate.new()
var _talk: Conversation2D = Conversation2D.new()
var _mood: String = ""
var _voice: String = ""
var _plate_key: String = ""


## Pose le portrait sur le récit [param director] : il suit chaque réplique et le panneau.
static func attach(director: StoryDirector) -> DialoguePortrait:
	var portrait := DialoguePortrait.new(director.panel)
	var layer := director.panel.get_parent()
	layer.add_child(portrait)
	# Juste derrière le panneau : les grands bustes passent derrière la boîte de texte (le
	# panneau est transparent hors de sa boîte) ; les choix, l'historique et les cartons devant.
	layer.move_child(portrait, director.panel.get_index())
	director.panel.width_share = float(PortraitData2D.data().get("bustes", {}).get("largeur_boite", 0.0))
	director.panel.scene_look = true
	director.choices.scene_look = true
	director.line_presented.connect(portrait.present)
	director.line_presented.connect(func(_step: Dictionary) -> void:
		if director.title != null and director.title.is_showing():
			director.title.set_centered(portrait.shows_bust()))
	director.scene_started.connect(portrait._on_scene.bind(director))
	return portrait


func _init(panel: DialoguePanel) -> void:
	_panel = panel
	name = "Portrait"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _ready() -> void:
	_bust = DialogueBust.new(_panel)
	add_child(_bust)
	_panel.add_child(_plate)  # le cartouche passe devant la boîte, à cheval sur son bord
	var style := UiStyle.flat_panel("NUIT_FORTE")
	style.set_border_width_all(0)
	_frame.add_theme_stylebox_override("panel", style)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)
	_inside.clip_contents = true
	_inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_inside)
	var glow := GradientTexture2D.new()
	glow.gradient = Gradient.new()
	glow.gradient.colors = PackedColorArray([BACK_TOP, BACK_BOTTOM])
	glow.fill_from = Vector2(0.5, 0.0)
	glow.fill_to = Vector2(0.5, 1.0)
	var back := _layer_rect(glow)
	_inside.add_child(back)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_inside.add_child(_rect)
	# Bas et bords plus sombres : le buste se fond dans le panneau.
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.offsets = PackedFloat32Array([0.62, 1.0])
	fade.gradient.colors = PackedColorArray([Color(BACK_BOTTOM, 0.0), Color(BACK_BOTTOM, 0.75)])
	fade.fill_from = Vector2(0.5, 0.0)
	fade.fill_to = Vector2(0.5, 1.0)
	_inside.add_child(_layer_rect(fade))
	var rim := Panel.new()
	var line := UiStyle.flat_panel("NUIT_FORTE")
	line.draw_center = false
	line.set_border_width_all(maxi(2, roundi(UiTokens.size("filet") * 1.5)))
	rim.add_theme_stylebox_override("panel", line)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.add_child(rim)


## Les voix de la scène qui commence, pour savoir qui écoute qui.
func _on_scene(scene_id: String, director: StoryDirector) -> void:
	var voices: Array[String] = []
	for step: Dictionary in director.catalog.scene(scene_id).steps:
		var voice := PortraitData2D.figure_of(str(step.get("dit", "")))
		if not voice.is_empty() and not voices.has(voice):
			voices.append(voice)
	_talk.set_cast(voices)


## Montre le visage de la réplique [param step] ; le cache sans visage peint.
func present(step: Dictionary) -> void:
	var who := PortraitData2D.figure_of(str(step.get("dit", "")))
	if StageDirection.covers(str(step.get("texte", ""))):
		who = ""
	_voice = who
	_mood = DialogueCut.mood_of(step) if not who.is_empty() else ""
	_plate_key = ""
	var listener := _talk.hear(who)
	var bust_path := PortraitData2D.bust_file_of(who)
	if not bust_path.is_empty() and ResourceLoader.exists(bust_path):
		_has_art = true
		_frame.visible = false
		var ear_path := PortraitData2D.bust_file_of(listener)
		var ear: Texture2D = load(ear_path) as Texture2D if not ear_path.is_empty() and ResourceLoader.exists(ear_path) else null
		_bust.show_bust(who, load(bust_path) as Texture2D, step, ear, listener)
		_who = who
		return
	_bust.hide_bust()
	_panel.cinema_look = false
	var path := PortraitData2D.file_of(who)
	_has_art = not path.is_empty() and ResourceLoader.exists(path)
	_frame.visible = _has_art
	if not _has_art:
		_who = ""
		return
	_rect.texture = _face(who, load(path) as Texture2D, step)
	_place(who)
	if who != _who or not visible:
		_enter(PortraitData2D.is_left(who))
	_who = who


func shows_bust() -> bool:
	return _bust != null and _bust.visible


## Visage de l'humeur dans une planche, ou l'image entière.
func _face(who: String, sheet: Texture2D, step: Dictionary) -> Texture2D:
	if not PortraitData2D.is_sheet(who):
		return sheet
	var settings := PortraitData2D.data()
	var columns := int(settings.get("colonnes", 3))
	var rows := ceili(float((settings.get("expressions", []) as Array).size()) / columns)
	var cell := PortraitData2D.cell_of(PortraitData2D.expression_of(DialogueCut.mood_of(step)))
	var size_px := Vector2(sheet.get_width() / float(columns), sheet.get_height() / float(rows))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2(cell % columns, floori(cell / float(columns))) * size_px, size_px)
	return atlas


## Le cadre repose sur le bord haut du panneau, du côté de celui qui parle.
func _place(who: String) -> void:
	var side := get_viewport_rect().size.y * float(PortraitData2D.data().get("hauteur_ecran", 0.27))
	var box := _panel.box
	var inset := side * 0.06
	var x := box.position.x + inset if PortraitData2D.is_left(who) else box.position.x + box.size.x - side - inset
	_frame.size = Vector2(side, side)
	_frame.position = Vector2(x, box.position.y - side + UiTokens.size("filet"))
	_inside.position = Vector2(2, 2)
	_inside.size = _frame.size - Vector2(4, 4)
	for child: Control in _inside.get_children():
		child.position = Vector2.ZERO
		child.size = _inside.size


func _enter(left: bool) -> void:
	if _tween != null:
		_tween.kill()
	_frame.modulate.a = 0.0
	var slide := 0.0 if Settings.values.switch("mouvements_reduits") else _frame.size.x * ENTER_SLIDE
	var home := _frame.position.x
	_frame.position.x = home - slide if left else home + slide
	_tween = create_tween().set_parallel()
	_tween.tween_property(_frame, "modulate:a", 1.0, ENTER_SECONDS)
	_tween.tween_property(_frame, "position:x", home, ENTER_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _layer_rect(texture: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _process(_delta: float) -> void:
	visible = _panel.visible
	if not _panel.visible:
		_talk.reset()
		_plate.visible = false
		return
	var key := "%s|%s|%s" % [_panel.speaker_raw, _mood, _bust.cinema]
	if key != _plate_key:
		_plate_key = key
		_refresh_plate()


## Écrit et pose le cartouche du nom (et de l'humeur) : sur le haut de la boîte, ou près du cadre du cinéma.
func _refresh_plate() -> void:
	var who := _voice
	_plate.visible = not _panel.speaker_raw.is_empty() and not _voice.is_empty()
	if not _plate.visible:
		return
	_plate.stacked = _bust.cinema
	_plate.set_content(_panel.speaker_raw, MoodLabels2D.label(_mood, MoodLabels2D.is_feminine(who)))
	var box := _panel.box
	if _bust.cinema:
		var frame := _bust.frame_rect()
		var overlap := _plate.size.x * 0.22
		var x := frame.position.x - _plate.size.x + overlap if not PortraitData2D.is_left(who) else frame.end.x - overlap
		_plate.position = Vector2(x, frame.end.y - _plate.size.y - 8.0)
		return
	var x_left := box.position.x + box.size.y * 0.3
	if _frame.visible and PortraitData2D.is_left(who):  # visage carré à gauche : le cartouche se pose après lui
		x_left = _frame.position.x + _frame.size.x + 24.0
	_plate.position = Vector2(x_left, box.position.y - _plate.size.y * 0.58)
