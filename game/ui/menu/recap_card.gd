class_name RecapCard
extends Control
## Carte « Où en êtes-vous ? » à la reprise d'une partie ([ResumeRecap]) : en haut à gauche, sur
## un panneau NUIT, le chapitre, le lieu, l'objectif et le temps de jeu. Elle ne bloque rien (le
## toucher passe au travers), apparaît en fondu, reste `recap_reprise` secondes puis s'efface.

signal finished

const FADE: float = 0.4
const WIDTH: float = 760.0

var recap: ResumeRecap
var rows: VBoxContainer
var _tween: Tween


static func create(model: ResumeRecap) -> RecapCard:
	var c := RecapCard.new()
	c.name = "Recapitulatif"
	c.recap = model
	return c


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UiStyle.panel("NUIT_FORTE"))
	panel.position = Vector2.ONE * UiTokens.size("marge_ecran")
	panel.custom_minimum_size.x = WIDTH
	add_child(panel)
	rows = VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.5))
	panel.add_child(rows)
	rows.add_child(UiStyle.label(I18n.shown(recap.title).to_upper(), "titre", "locuteur"))
	for line: Dictionary in recap.lines:
		var caption := UiStyle.label(str(line.cle).to_upper(), "texte", "legende")
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var value := UiStyle.label(str(line.valeur), "texte")
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.custom_minimum_size.x = WIDTH - UiTokens.size("marge_interne") * 3.0
		value.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rows.add_child(caption)
		rows.add_child(value)
	modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE)
	_tween.tween_interval(UiTokens.duration("recap_reprise"))
	_tween.tween_property(self, "modulate:a", 0.0, FADE)
	_tween.finished.connect(dismiss)


## Retire la carte tout de suite (un menu s'ouvre, une scène commence).
func dismiss() -> void:
	if _tween != null:
		_tween.kill()
	finished.emit()
	queue_free()
