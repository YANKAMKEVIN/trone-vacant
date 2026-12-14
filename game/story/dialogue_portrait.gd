class_name DialoguePortrait
extends Control
## Portrait peint de celui qui parle (Trône vacant 2D) : une case de sa grille d'expressions,
## posée sur l'angle du panneau de dialogue, à gauche pour Kamé, à droite pour les autres.
## Rien ne s'affiche sans portrait peint (data/deux_d/portraits.json).

var _rect: TextureRect = TextureRect.new()
var _panel: DialoguePanel
var _has_art: bool = false


## Pose le portrait sur le récit [param director] : il suit chaque réplique et le panneau.
static func attach(director: StoryDirector) -> DialoguePortrait:
	var portrait := DialoguePortrait.new(director.panel)
	director.panel.get_parent().add_child(portrait)
	director.line_presented.connect(portrait.present)
	return portrait


func _init(panel: DialoguePanel) -> void:
	_panel = panel
	name = "Portrait"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_rect)
	visible = false


## Montre le portrait de la réplique [param step] ; le cache sans portrait peint.
func present(step: Dictionary) -> void:
	var who := CharacterAge.figure_of(str(step.get("dit", "")))
	var path := PortraitData2D.file_of(who)
	_has_art = not path.is_empty() and ResourceLoader.exists(path)
	if not _has_art:
		visible = false
		return
	var settings := PortraitData2D.data()
	var sheet := load(path) as Texture2D
	var columns := int(settings.get("colonnes", 3))
	var rows := ceili(float((settings.get("expressions", []) as Array).size()) / columns)
	var cell := PortraitData2D.cell_of(PortraitData2D.expression_of(DialogueCut.mood_of(step)))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	var w := sheet.get_width() / columns
	var h := sheet.get_height() / rows
	atlas.region = Rect2(w * (cell % columns), h * (cell / columns), w, h)
	_rect.texture = atlas
	var side := get_viewport_rect().size.y * float(settings.get("hauteur_ecran", 0.25))
	var aspect := float(w) / float(h)
	_rect.size = Vector2(side * aspect, side)
	var box := _panel.box
	var x := box.position.x if PortraitData2D.is_left(who) else box.position.x + box.size.x - _rect.size.x
	_rect.position = Vector2(x, box.position.y - _rect.size.y)
	visible = true


func _process(_delta: float) -> void:
	visible = _has_art and _panel.visible
