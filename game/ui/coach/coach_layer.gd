class_name CoachLayer
extends CanvasLayer
## Les premières minutes dans un lieu : regarde ce que fait le joueur (marche, course, caméra,
## bouton d'action, menu, cachette), donne l'état du moment au [TutorialCoach] et montre son aide
## ([CoachHint]) posée sur la commande. Porte aussi le sceau de sauvegarde ([SaveSeal]).
## Sous le menu du royaume (couche 9) ; figé avec le monde quand le menu s'ouvre.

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
	coach = TutorialCoach.load_default(place.state.flags)
	view = CoachHint.new()
	view.name = "Aide"
	add_child(view)
	seal = SaveSeal.new()
	seal.name = "SceauSauvegarde"
	add_child(seal)
	Saves.saved.connect(_on_saved)
	place.story.button.pressed.connect(func() -> void: coach.observe("action", 1.0, offered()))
	_menu = get_tree().get_first_node_in_group(MENU_GROUP) as MenuLayer
	if _menu != null:
		_menu.opened.connect(_on_menu_opened)
		_menu.entry_opened.connect(_on_entry_opened)
	if place.camp != null and place.camp.harvest != null:
		place.camp.harvest.taken.connect(func(point: Dictionary) -> void: coach.observe("action", 1.0,
			{"verbe": HarvestSpots.VERB, "offert": HarvestSpots.ACTION_PREFIX + str(point.get("id", ""))}))
	if place.stick != null:
		_camera_seen = place.stick.camera_turned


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


## Un écran du menu s'ouvre : les Serments apprennent l'Allégeance.
func _on_entry_opened(id: String) -> void:
	if id == "serments":
		coach.observe("serments")


func _process(delta: float) -> void:
	coach.enabled = Settings.values.switch("aides")
	view.reduced_motion = Settings.values.switch("mouvements_reduits")
	_save_left = maxf(0.0, _save_left - delta)
	_watch(delta)
	_apply(coach.step(delta, context()))
	seal.held = str(coach.shown().get("ancre", "")) == "sceau"
	if view.is_showing():
		view.move_anchor(anchor_rect(str(coach.shown().get("ancre", view.hint.get("ancre", "")))))


## Ce que le joueur vient de faire, donné au coach.
func _watch(delta: float) -> void:
	var player := place.player
	if player != null and not busy():
		coach.observe("marche", player.ground_speed() * delta)
		if player.running:
			coach.observe("course", delta)
	if place.stick != null:
		coach.observe("camera", place.stick.camera_turned - _camera_seen)
		_camera_seen = place.stick.camera_turned
	# Bouton offert à l'image d'avant, scène lancée maintenant : il a agi (toucher, clavier, bot).
	if not str(_offered_before.get("offert", "")).is_empty() and place.story.is_playing():
		coach.observe("action", 1.0, _offered_before)
	_offered_before = offered()
	var field := stealth()
	if field != null and field.stealth != null and field.stealth.is_hidden():
		coach.observe("cache")


## Ce que le bouton d'action offre : son verbe et l'id du déclencheur ("" sans bouton).
func offered() -> Dictionary:
	var on := place.story.button.is_offered()
	return {"verbe": place.story.button.verb if on else "", "offert": place.story.offered_id()}


## État du moment pour le coach.
func context() -> Dictionary:
	var field := stealth()
	var moment := {
		"occupe": busy(),
		"bouton": place.story.button.is_offered(),
		"discretion": field != null and field.is_active(),
		"sauvegarde": _save_left > 0.0,
	}
	moment.merge(offered())
	return moment


## Vrai quand le joueur ne commande pas Kamé : scène, plan de voyage, combat, foyer ou forge,
## voile du chargement, fondu d'un voyage.
func busy() -> bool:
	if place.story.is_playing() or (place.shots != null and place.shots.playing):
		return true
	if place.stick == null or not place.stick.visible:
		return true
	if place.camp != null and place.camp.is_open():
		return true
	var field := place.get_node_or_null("Rencontres")
	if field != null and field.get("busy") == true:
		return true
	var boot := place.get_parent()
	return boot != null and (boot.get("traveling") == true or boot.get("warmup") != null)


func stealth() -> StealthField:
	return place.get_node_or_null("Discretion") as StealthField


## Rectangle de la commande [param anchor] à l'écran.
func anchor_rect(anchor: String) -> Rect2:
	match anchor:
		"joystick":
			var r := place.stick.radius
			return Rect2(place.stick.rest_center() - Vector2(r, r), Vector2(r, r) * 2.0)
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
	return place.story.button.get_global_rect()


func _apply(change: Dictionary) -> void:
	if change.has("montre"):
		var shown := coach.hint(str(change.montre))
		view.stick_center = place.stick.rest_center() if place.stick != null else Vector2.ZERO
		view.stick_radius = place.stick.radius if place.stick != null else 130.0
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
