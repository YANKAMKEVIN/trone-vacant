class_name MenuLayer
extends CanvasLayer
## Bouton du menu du royaume en exploration (haut droite, rond de 128 px, 60 % d'opacité au
## repos, plein au toucher) et le menu qu'il ouvre. Ouvrir fige le monde (pause de l'arbre) ;
## fermer le relance. Le bouton se cache quand le lieu est occupé : scène du récit en cours,
## ou combat (un nœud « Rencontres » du lieu qui répond `busy`). Sert aussi au Trône vacant 2D :
## le lieu est un [Place] ou un [Place2D] (mêmes membres `stick`, `story`, `layout`).

signal title_requested
## Le menu vient de s'ouvrir (premières minutes : l'aide du menu est acquise).
signal opened
## Un écran du menu s'ouvre (id de l'entrée : serments, sac…).
signal entry_opened(id: String)
## Le mode photo s'ouvre (le menu s'est fermé dessus, le monde reste figé).
signal photo_opened

const REST_OPACITY: float = 0.6

## Lieu en cours : [Place] (3D) ou [Place2D].
var place: Node
var button: RoundButton
var menu: KingdomMenu
## Mode photo ouvert depuis le menu (lieux 3D seulement), ou null.
var photo: PhotoMode
var _photo_wanted: bool = false
## Carte « Où en êtes-vous ? » de la reprise, ou null.
var recap: RecapCard
## Pause d'un lieu occupé (combat, dialogue, cinématique), ou null.
var pause: PauseOverlay


static func create(target: Node) -> MenuLayer:
	var layer := MenuLayer.new()
	layer.name = "MenuDuRoyaume"
	layer.layer = 10
	layer.place = target
	return layer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(CoachLayer.MENU_GROUP)
	button = RoundButton.create("menu", REST_OPACITY)
	button.name = "BoutonMenu"
	button.pressed.connect(toggle)
	add_child(button)
	set_place(place)
	get_viewport().size_changed.connect(_layout)
	_layout()


## Lieu en cours (il change à chaque voyage) : son joystick ignore le bouton du menu.
func set_place(target: Node) -> void:
	place = target
	var stick := _stick()
	if stick != null and button != null and not stick.blockers.has(button):
		stick.blockers.append(button)


func _stick() -> TouchStick:
	return place.get("stick") as TouchStick if place != null else null


func _layout() -> void:
	var view := button.get_viewport_rect().size
	var margin := UiTokens.size("marge_ecran") * 0.5
	button.position = Vector2(view.x - margin - button.size.x, margin)


func _process(_delta: float) -> void:
	button.visible = menu == null and photo == null and not place_busy()


## Vrai pendant un combat, un dialogue ou une cinématique (la bible cache alors le bouton).
func place_busy() -> bool:
	if place == null:
		return false
	var story := place.get("story") as StoryDirector
	if story != null and story.is_playing():
		return true
	var field := place.get_node_or_null("Rencontres")
	return field != null and bool(field.get("busy"))


func toggle() -> void:
	if menu != null:
		menu.close()
	else:
		open()


func open() -> void:
	if menu != null or photo != null or place_busy():
		return
	var model := KingdomMenuModel.build(Saves.state, place_name(), save_info(), {},
		[] if photo_available() else ["photo"])
	if recap != null:
		recap.dismiss()
	menu = KingdomMenu.create(model)
	menu.closed.connect(_on_closed)
	menu.photo_requested.connect(func() -> void: _photo_wanted = true)
	menu.entry_opened.connect(func(id: String) -> void: entry_opened.emit(id))
	menu.title_requested.connect(func() -> void: title_requested.emit())
	add_child(menu)
	Audio.play_sound("ui_menu_ouvrir")
	_show_stick(false)
	get_tree().paused = true
	opened.emit()


func place_name() -> String:
	var layout: Variant = place.get("layout") if place != null else null
	if layout == null:
		return ""
	# Lieu 2D : le nom vient du lieu du récit (« foret_brumes » s'affichait, contrôle du 12/12).
	var source: Dictionary = layout.place_data() if layout.has_method("place_data") else layout.data
	var name_ := str(source.get("nom", ""))
	return name_ if not name_.is_empty() else str(layout.id)


static func save_info() -> Dictionary:
	return {
		"last_saved_unix": Saves.last_saved_unix,
		"now_unix": int(Time.get_unix_time_from_system()),
		"write_status": Saves.last_write_status,
		"can_write": Saves.can_write(),
	}


func _on_closed() -> void:
	menu = null
	if _photo_wanted:
		_photo_wanted = false
		open_photo()
		return
	Audio.play_sound("ui_menu_fermer")
	_show_stick(true)
	get_tree().paused = false


## Le mode photo n'existe que dans un lieu 3D ([Place]), hors combat et hors scène.
func photo_available() -> bool:
	return PhotoRules.can_open(place is Place, place_busy())


## Ouvre le mode photo par-dessus le monde figé (le menu est déjà fermé).
func open_photo() -> void:
	if photo != null or not photo_available():
		_show_stick(true)
		get_tree().paused = false
		return
	get_tree().paused = true
	_show_stick(false)
	photo = PhotoMode.create(place as Place)
	photo.closed.connect(_on_photo_closed)
	get_parent().add_child(photo)
	photo_opened.emit()


func _on_photo_closed() -> void:
	photo = null
	Audio.play_sound("ui_menu_fermer")
	_show_stick(true)
	get_tree().paused = false


## Le joystick au repos disparaît sous le menu (rien du monde ne reste à toucher).
func _show_stick(on: bool) -> void:
	var stick := _stick()
	if stick != null:
		stick.visible = on


func _unhandled_input(event: InputEvent) -> void:
	if menu == null and photo == null and event.is_action_pressed("menu") and button.visible:
		get_viewport().set_input_as_handled()
		open()
	elif pause == null and event.is_action_pressed("menu") and not event.is_echo() and place_busy():
		get_viewport().set_input_as_handled()
		open_pause()


## Reprise d'une partie (bouton Continuer) : rappelle chapitre, lieu, objectif et temps de jeu.
## Rien avant une minute de jeu ([ResumeRecap.worth_showing]) ; un menu ouvert la retire.
func show_recap() -> void:
	if recap != null or not ResumeRecap.worth_showing(Saves.state):
		return
	recap = RecapCard.create(ResumeRecap.build(Saves.state, place_name()))
	recap.finished.connect(func() -> void: recap = null)
	add_child(recap)


## Retour du téléphone : la pause, quand le lieu est occupé et qu'aucun menu n'est ouvert.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and pause == null and place_busy():
		open_pause()


## Pause d'un lieu occupé ([PauseRules]) : fige le jeu, REPRENDRE le relance.
func open_pause() -> void:
	if not PauseRules.can_open(place_busy(), PauseRules.any_window_open(get_tree()),
			menu != null or photo != null or pause != null):
		return
	pause = PauseOverlay.create()
	pause.resumed.connect(close_pause)
	pause.title_requested.connect(func() -> void:
		close_pause()
		title_requested.emit())
	add_child(pause)
	Audio.play_sound("ui_menu_ouvrir")
	get_tree().paused = true


func close_pause() -> void:
	if pause == null:
		return
	pause.queue_free()
	pause = null
	Audio.play_sound("ui_menu_fermer")
	get_tree().paused = false


func _exit_tree() -> void:
	if photo != null:
		photo.queue_free()
	if menu != null or photo != null or pause != null:
		get_tree().paused = false
