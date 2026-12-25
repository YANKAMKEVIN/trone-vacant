class_name SoundCaptionBar
extends CanvasLayer
## Sous-titres des sons importants ([SoundCaptions], `data/audio/legendes.json`) : une courte mention
## en haut au centre (panneau NUIT, filet LAITON, texte IVOIRE_DOUX de la légende, jetons de la bible
## UI/UX), sans arrêter le joueur, à l'opposé des répliques en marchant (en bas). Fondu de 0,2 s,
## « mouvements réduits » : apparition sans fondu. Au plus `max` mentions à la fois : la plus
## ancienne s'efface quand une nouvelle arrive. Ne reçoit jamais le toucher.

## Au-dessus du jeu et du récit (couche 5), sous le voile des voyages (20) [D].
const LAYER_INDEX: int = 10
## Hauteur de la pile : part de l'écran depuis le haut [D].
const TOP_SHARE: float = 0.07

var root: Control
var stack: VBoxContainer


static func attach(target: Node) -> SoundCaptionBar:
	var bar := SoundCaptionBar.new()
	bar.name = "SousTitresSons"
	target.add_child(bar)
	return bar


func _ready() -> void:
	layer = LAYER_INDEX
	root = Control.new()
	root.name = "Racine"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	stack = VBoxContainer.new()
	stack.name = "Pile"
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.alignment = BoxContainer.ALIGNMENT_BEGIN
	stack.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	root.add_child(stack)
	root.resized.connect(_layout)
	_layout()
	SoundCaptions.sink = show_caption


func _exit_tree() -> void:
	if SoundCaptions.sink == Callable(self, "show_caption"):
		SoundCaptions.sink = Callable()


func _layout() -> void:
	stack.size = Vector2(root.size.x, 0)
	stack.position = Vector2(0, root.size.y * TOP_SHARE)


## Montre [param text] pendant [param seconds] ; rend le panneau posé.
func show_caption(text: String, seconds: float) -> PanelContainer:
	for existing in stack.get_children():
		if existing.is_queued_for_deletion() or existing.get_meta("caption_text", "") != text: continue
		var panel := existing.get_child(0) as PanelContainer
		_hold(existing, panel, seconds, false)
		return panel
	var limit := maxi(1, int(SoundCaptions.data().get("max", 2)))
	while stack.get_child_count() >= limit:
		var oldest := stack.get_child(0)
		stack.remove_child(oldest)
		oldest.queue_free()
	var row := CenterContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.name = "Mention"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UiStyle.flat_panel("NUIT", "LAITON"))
	var label := UiStyle.label("(%s)" % text, "legende")
	label.name = "Texte"
	label.add_theme_font_size_override("font_size", UiTokens.reading_size("legende"))
	label.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	row.add_child(panel)
	stack.add_child(row)
	row.set_meta("caption_text", text)
	_hold(row, panel, seconds, true)
	return panel


func _hold(row: Node, panel: PanelContainer, seconds: float, enter: bool) -> void:
	var previous: Tween = row.get_meta("caption_tween") if row.has_meta("caption_tween") else null
	if previous != null: previous.kill()
	panel.modulate.a = 1.0
	var calm := Settings.values.switch("mouvements_reduits")
	var fade := float(SoundCaptions.data().get("fondu_s", 0.2))
	if enter and not calm:
		panel.modulate.a = 0.0
	var tween := row.create_tween()
	row.set_meta("caption_tween", tween)
	if enter and not calm:
		tween.tween_property(panel, "modulate:a", 1.0, fade)
	tween.tween_interval(seconds)
	if not calm:
		tween.tween_property(panel, "modulate:a", 0.0, fade)
	tween.tween_callback(row.queue_free)
