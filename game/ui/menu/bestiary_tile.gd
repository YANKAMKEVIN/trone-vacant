class_name BestiaryTile
extends Control
## Une case de la grille du Bestiaire : le portrait peint dans un cadre de laiton, ou, tant que
## la bête n'a pas été vue, une case sombre marquée de l'empreinte gravée. Choisie : cadre
## turquoise qui luit. Un toucher émet [signal pressed] avec l'id de l'entrée.

signal pressed(id: String)

## Côté de la case : au moins la cible tactile de la bible (128 px).
const SIDE: float = 136.0

var id: String = ""
var tier: String = "inconnu"
var selected: bool = false
var picture: TextureRect


static func create(row: Dictionary) -> BestiaryTile:
	var t := BestiaryTile.new()
	t.id = str(row.get("id", ""))
	t.name = "Case_" + t.id
	PadNavigator.target(t, func() -> void: t.pressed.emit(t.id))
	t.tier = str(row.get("palier", "inconnu"))
	t.custom_minimum_size = Vector2(SIDE, SIDE)
	t.mouse_filter = Control.MOUSE_FILTER_STOP
	var path := str(row.get("portrait", ""))
	if t.tier != "inconnu" and ResourceLoader.exists(path):
		t.picture = TextureRect.new()
		t.picture.name = "Portrait"
		t.picture.texture = load(path)
		t.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.picture.position = Vector2(6, 6)
		t.picture.size = Vector2(SIDE - 12, SIDE - 12)
		t.add_child(t.picture)
	return t


func set_selected(on: bool) -> void:
	selected = on
	queue_redraw()


func _draw() -> void:
	var box := Rect2(Vector2.ZERO, size)
	if picture == null:
		draw_rect(box.grow(-3), UiTokens.color("NUIT_FORTE"))
		var c := size / 2.0
		EngravedIcon.draw(self, "bestiaire", c, size.x * 0.42, UiTokens.color("ETEINT"), 2.5)
	var border := UiTokens.color("TURQUOISE") if selected else UiTokens.color("LAITON")
	if selected:
		var glow := UiTokens.color("LUEUR")
		glow.a = 0.35
		draw_rect(box.grow(2), glow, false, 6.0)
	draw_rect(box.grow(-2), border, false, 3.0 if selected else 2.0)


func _gui_input(event: InputEvent) -> void:
	if UiStyle.is_tap(event):
		accept_event()
		pressed.emit(id)
