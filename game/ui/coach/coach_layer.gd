class_name CoachLayer
extends CanvasLayer
## Les premières minutes dans un lieu : regarde ce que fait le joueur (marche, course, caméra,
## bouton d'action, menu, cachette), donne l'état du moment au [TutorialCoach] et montre son aide
## ([CoachHint]) posée sur la commande. Porte aussi le sceau de sauvegarde ([SaveSeal]).
## Sous le menu du royaume (couche 9) ; figé avec le monde quand le menu s'ouvre.
## Le lieu n'est lu que par les méthodes « du lieu » en bas : le jeu 2D les redéfinit ([CoachLayer2D]).

const MENU_GROUP: String = "menu_du_royaume"
## Secondes pendant lesquelles une sauvegarde compte comme « toute fraîche » [D].
const SAVE_WINDOW: float = 3.0

var place: Place
var coach: TutorialCoach
var view: CoachHint
var seal: SaveSeal
var _menu: MenuLayer
var _save_left: float = 0.0
var _camera_seen: float = 0.0
var _offered_before: Dictionary = {}


static func attach(target: Place) -> CoachLayer:
	var layer := CoachLayer.new()
	layer.name = "PremieresMinutes"
	layer.layer = 9
	layer.place = target
	target.add_child(layer)
	return layer


func _ready() -> void:
	coach = TutorialCoach.load_default(game_flags())
	view = CoachHint.new()
	view.name = "Aide"
	add_child(view)
	seal = SaveSeal.new()
	seal.name = "SceauSauvegarde"
	add_child(seal)
	Saves.saved.connect(_on_saved)
	story().button.pressed.connect(func() -> void: coach.observe("action", 1.0, offered()))
	_find_menu()
	watch_place()
	if stick() != null:
		_camera_seen = stick().camera_turned


## Le menu du royaume peut être posé après le lieu (premier lieu de la partie en 2D).
func _find_menu() -> void:
	_menu = get_tree().get_first_node_in_group(MENU_GROUP) as MenuLayer
	if _menu != null:
		_menu.opened.connect(_on_menu_opened)
		_menu.entry_opened.connect(_on_entry_opened)


func _exit_tree() -> void:
	if Saves.saved.is_connected(_on_saved):
		Saves.saved.disconnect(_on_saved)


func _on_saved(status: Error) -> void:
	if status == OK:
		seal.pulse()
		_save_left = SAVE_WINDOW


func _on_menu_opened() -> void:
	coach.observe("menu")
	# Le menu fige le monde : l'aide du menu s'acquiert tout de suite, les autres s'effacent.
	_apply(coach.step(0.0, {"occupe": true}))


## Un écran du menu s'ouvre : les Serments apprennent l'Allégeance, la Carte, le Bestiaire, les
## Chroniques et la Photo leur propre aide.
func _on_entry_opened(id: String) -> void:
	if TutorialCoach.SCREENS.has(id):
		coach.observe(id)


func _process(delta: float) -> void:
	coach.enabled = Settings.values.switch("aides")
	view.reduced_motion = Settings.values.switch("mouvements_reduits")
	_save_left = maxf(0.0, _save_left - delta)
	if not is_instance_valid(_menu):
		_find_menu()
	_watch(delta)
	view.avoid(_banner_rects())
	_apply(coach.step(delta, context()))
	seal.held = str(coach.shown().get("ancre", "")) == "sceau"
	if view.is_showing():
		view.move_anchor(anchor_rect(str(coach.shown().get("ancre", view.hint.get("ancre", "")))))


## Inclure aussi une bannière en train de sortir, encore visible pendant son fondu.
func _banner_rects() -> Array[Rect2]:
	var rectangles: Array[Rect2] = []
	for child: Node in story().banner.get_children():
		if child is PanelContainer and child.is_visible_in_tree():
			rectangles.append(child.get_global_rect())
	return rectangles


## Ce que le joueur vient de faire, donné au coach.
func _watch(delta: float) -> void:
	if not busy():
		coach.observe("marche", walk_speed() * delta)
		if is_running():
			coach.observe("course", delta)
	if stick() != null:
		coach.observe("camera", stick().camera_turned - _camera_seen)
		_camera_seen = stick().camera_turned
	# Bouton offert à l'image d'avant, scène lancée maintenant : il a agi (toucher, clavier, bot).
	if not str(_offered_before.get("offert", "")).is_empty() and story().is_playing():
		coach.observe("action", 1.0, _offered_before)
	_offered_before = offered()
	if is_hidden():
		coach.observe("cache")


## Ce que le bouton d'action offre : son verbe et l'id du déclencheur ("" sans bouton).
func offered() -> Dictionary:
	var on := story().button.is_offered()
	return {"verbe": story().button.verb if on else "", "offert": story().offered_id()}


## État du moment pour le coach.
func context() -> Dictionary:
	var moment := {
		"occupe": busy(),
		"bouton": story().button.is_offered(),
		"discretion": is_sneaking(),
		"sauvegarde": _save_left > 0.0,
	}
	moment.merge(offered())
	return moment


## Vrai quand le joueur ne commande pas Kamé : scène, plan de voyage, combat, foyer ou forge,
## voile du chargement, fondu d'un voyage.
func busy() -> bool:
	if story().is_playing() or stick() == null or not stick().is_visible_in_tree() or place_busy():
		return true
	var field := get_parent().get_node_or_null("Rencontres")
	if field != null and field.get("busy") == true:
		return true
	var boot := get_parent().get_parent()
	return boot != null and (boot.get("traveling") == true or boot.get("warmup") != null)


## Rectangle de la commande [param anchor] à l'écran.
func anchor_rect(anchor: String) -> Rect2:
	match anchor:
		"joystick":
			var r := stick().radius
			return Rect2(stick().rest_center() - Vector2(r, r), Vector2(r, r) * 2.0)
		"camera":
			var screen := view.size
			var side := CoachHint.SWIPE * 2.0
			return Rect2(Vector2(screen.x * 0.75, screen.y * 0.55) - Vector2(side, side) / 2.0,
				Vector2(side, side))
		"menu":
			if _menu != null and _menu.button != null:
				return _menu.button.get_global_rect()
			var b := UiTokens.size("menu_bouton")
			return Rect2(Vector2(view.size.x - b - 32.0, 32.0), Vector2(b, b))
		"sceau":
			return seal.get_global_rect()
	return story().button.get_global_rect()


func _apply(change: Dictionary) -> void:
	if change.has("montre"):
		var shown := coach.hint(str(change.montre))
		view.stick_center = stick().rest_center() if stick() != null else Vector2.ZERO
		view.stick_radius = stick().radius if stick() != null else 130.0
		view.present(shown, anchor_rect(str(shown.get("ancre", ""))))
	elif change.has("acquis"):
		# Une aide simplement lue (la sauvegarde) s'efface sans coche ni son.
		if str(coach.hint(str(change.acquis)).get("acquis", "")) == "vu":
			view.dismiss()
			return
		view.learned()
		Audio.play_sound("ui_valider")
	elif change.has("cache"):
		view.dismiss()


# --- Ce que le coach lit du lieu (redéfini par [CoachLayer2D]) ---


func game_flags() -> Dictionary:
	return place.state.flags


func story() -> StoryDirector:
	return place.story


func stick() -> TouchStick:
	return place.stick


## Vitesse au sol de Kamé (m/s).
func walk_speed() -> float:
	return place.player.ground_speed() if place.player != null else 0.0


func is_running() -> bool:
	return place.player != null and place.player.running


func is_sneaking() -> bool:
	var field := StealthField.of(place)
	return field != null and field.is_active()


func is_hidden() -> bool:
	var field := StealthField.of(place)
	return field != null and field.stealth != null and field.stealth.is_hidden()


## Occupé par ce que seul ce lieu connaît : plan de voyage, foyer, forge.
func place_busy() -> bool:
	return (place.shots != null and place.shots.playing) or (place.camp != null and place.camp.is_open())


## Branchements propres au lieu : la récolte apprend son bouton.
func watch_place() -> void:
	if place.camp != null and place.camp.harvest != null:
		place.camp.harvest.taken.connect(func(point: Dictionary) -> void: coach.observe("action", 1.0,
			{"verbe": HarvestSpots.VERB, "offert": HarvestSpots.ACTION_PREFIX + str(point.get("id", ""))}))
