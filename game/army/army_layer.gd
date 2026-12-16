class_name ArmyLayer
extends CanvasLayer
## Les écrans du siège (chapitre 14) : `{"evenement": "conseil"}` ouvre le conseil de guerre
## ([WarCouncilScreen]) ; `{"evenement": "bataille", "jusqu_a": <s>}` ouvre la bataille de la
## plaine ([SiegeBattleScreen]) jusqu'à ce moment, puis la scène reprend. La bataille reste
## la même d'un écran à l'autre dans le lieu ; à sa fin, `ch14.couloir_perdu` (nombre de
## couloirs perdus) et `ch14.trahison` (« frappe ») sont posés.

const EVENTS: Array[String] = ["conseil", "bataille"]

## Le lieu (3D [Place] ou 2D [Place2D]) offre `state` et `story`, gardés ici.
var game_state: GameState
var story: StoryDirector
var screen: Control
var battle: SiegeBattle


static func attach(target: Node) -> ArmyLayer:
	var layer := ArmyLayer.new()
	layer.name = "Armee"
	layer.layer = 6
	layer.game_state = target.get("state")
	layer.story = target.get("story")
	target.add_child(layer)
	layer.story.story_event.connect(layer._on_event)
	return layer


func is_open() -> bool:
	return screen != null


func _on_event(event: String, step: Dictionary) -> void:
	if not event in EVENTS or screen != null:
		return
	if event == "conseil":
		var council := WarCouncilScreen.create(game_state.flags)
		council.closed.connect(_close, CONNECT_ONE_SHOT)
		screen = council
	else:
		if battle == null:
			battle = SiegeBattle.from_flags(game_state.flags)
			battle.betrayed.connect(func(_l: String) -> void: game_state.flags["ch14.trahison"] = "frappe")
		var fight := SiegeBattleScreen.create(battle, float(step.get("jusqu_a", battle.duration())))
		fight.paused.connect(_close, CONNECT_ONE_SHOT)
		screen = fight
	story.layer.visible = false  # le titre du lieu et les bandeaux ne se mêlent plus au cadre (QA 2D du 16/12)
	add_child(screen)
	Audio.play_sound("ui_menu_ouvrir")


## Le bot : place une unité (« unité:place ») ou donne un ordre (« couloir:ordre »).
func drive(command: String) -> bool:
	var parts := command.split(":")
	if parts.size() != 2:
		return false
	if screen is WarCouncilScreen:
		var changes := WarCouncil.move(game_state.flags, parts[0], parts[1])
		game_state.flags.merge(changes, true)
		return not changes.is_empty()
	if screen is SiegeBattleScreen:
		return (screen as SiegeBattleScreen).give(parts[0], parts[1])
	return false


## Le bot ferme le conseil (À L'AUBE) ; la bataille se ferme seule.
func confirm() -> void:
	if screen is WarCouncilScreen:
		(screen as WarCouncilScreen).close()


func _close() -> void:
	if screen == null:
		return
	if battle != null and battle.finished():
		game_state.flags["ch14.couloir_perdu"] = battle.lost_lanes().size()
	screen.queue_free()
	screen = null
	story.layer.visible = true
	Audio.play_sound("ui_menu_fermer")
	story.resume()
