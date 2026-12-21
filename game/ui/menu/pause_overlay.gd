class_name PauseOverlay
extends CanvasLayer
## Menu de pause d'un lieu occupé (combat, dialogue, cinématique), ouvert par [MenuLayer] quand
## le joueur presse Start, Échap ou le retour du téléphone. Fige l'arbre ; REPRENDRE le relance.
## Trois cibles de 128 px au moins : REPRENDRE (turquoise), RÉGLAGES (le même écran que le menu du
## royaume), ÉCRAN TITRE (la partie est sauvegardée d'abord). Textes : `data/ui/pause.json`.

signal resumed
signal title_requested

var resume_button: Button
var settings_button: Button
var title_button: Button
var settings: SettingsScreen
var _panel: Control
var _back: RoundButton


static func create() -> PauseOverlay:
	var p := PauseOverlay.new()
	p.name = "Pause"
	p.layer = 20
	return p


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Audio.set_world_paused(true)
	var root := Control.new()
	root.name = "Fond"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	PadNavigator.screen_root(root)
	add_child(root)
	var veil := ColorRect.new()
	veil.color = UiTokens.color("VOILE_MENU")
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(veil)
	var box := PanelContainer.new()
	box.name = "Boite"
	box.add_theme_stylebox_override("panel", UiStyle.panel("NUIT_FORTE"))
	root.add_child(box)
	_panel = box
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	box.add_child(column)
	var title := UiStyle.label(I18n.t(PauseRules.text("titre")).to_upper(), "titre", "titre_ecran")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var width := UiTokens.size("titre_bouton_largeur")
	var tall := Vector2(width, UiTokens.size("cible_min"))
	resume_button = UiStyle.button(I18n.t(PauseRules.text("reprendre")), tall)
	resume_button.name = "Reprendre"
	resume_button.add_theme_stylebox_override("normal", UiStyle.selected())
	resume_button.pressed.connect(resume)
	column.add_child(resume_button)
	settings_button = UiStyle.button(I18n.t(PauseRules.text("reglages")), tall)
	settings_button.name = "Reglages"
	settings_button.pressed.connect(_open_settings)
	column.add_child(settings_button)
	title_button = UiStyle.button(I18n.t(PauseRules.text("ecran_titre")), tall)
	title_button.name = "EcranTitre"
	title_button.pressed.connect(_to_title)
	column.add_child(title_button)
	var help := UiStyle.label(I18n.t(PauseRules.text("ecran_titre_aide")), "texte", "legende")
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(help)
	for b: Button in [resume_button, settings_button, title_button]:
		PadNavigator.target(b)
	_fit()
	get_viewport().size_changed.connect(_fit)


func _exit_tree() -> void:
	Audio.set_world_paused(false)


func _fit() -> void:
	var view := get_viewport().get_visible_rect().size
	_panel.reset_size()
	_panel.position = (view - _panel.size) / 2.0
	if _back != null:
		_back.position = Vector2.ONE * UiTokens.size("marge_ecran")


func resume() -> void:
	Settings.vibrate("toucher")
	resumed.emit()


func _open_settings() -> void:
	if settings != null:
		return
	settings = SettingsScreen.create(true)
	settings.title_requested.connect(_to_title)
	_panel.get_parent().add_child(settings)
	_panel.visible = false
	_back = RoundButton.create("retour")
	_back.name = "Retour"
	_back.pressed.connect(close_settings)
	_panel.get_parent().add_child(_back)
	_fit()


func close_settings() -> void:
	if settings == null:
		return
	settings.queue_free()
	settings = null
	_back.queue_free()
	_back = null
	_panel.visible = true


func _to_title() -> void:
	Settings.vibrate("toucher")
	Saves.save_now()
	title_requested.emit()


## Retour (B, Échap, geste du téléphone) : referme les réglages, sinon reprend.
func go_back() -> void:
	if settings != null:
		close_settings()
	else:
		resume()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		go_back()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()
