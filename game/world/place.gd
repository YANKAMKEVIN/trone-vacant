class_name Place
extends Node3D
## Un lieu jouable : la salle construite depuis ses données, le joueur posé à la position de
## la partie, la caméra qui le suit, les commandes tactiles et les zones d'interaction.

signal flag_set(flag: String)
## Une scène de récit envoie Kamé ailleurs (étape « lieu ») : le démarrage change de lieu.
signal travel_requested(step: Dictionary)

## Drapeau qui garde l'éclairage du lieu en cours (fête, nuit, aube) : un état d'histoire, donc
## sauvegardé sans changer le format.
const LIGHTING_FLAG: String = "eclairage"

var layout: RoomLayout
var state: GameState
var player: Player
var camera_rig: FollowCamera
var stick: TouchStick
## Récit du lieu : dialogues, choix, cinématiques, bouton contextuel ([StoryDirector]).
var story: StoryDirector


## Construit le lieu de [param game_state] ; rend null si ses données sont absentes.
static func create(game_state: GameState) -> Place:
	var room := RoomLayout.load_place(game_state.place, str(game_state.flags.get(LIGHTING_FLAG, "")))
	if room.id.is_empty():
		push_error("Lieu inconnu : %s" % game_state.place)
		return null
	var place := Place.new()
	place.name = "Lieu"
	place.layout = room
	place.state = game_state
	return place


func _ready() -> void:
	RoomBuilder.build(layout, self)
	RoomLighting.build(layout, self)
	player = Player.new()
	player.name = "Joueur"
	var start := state.position if state.position != Vector3.ZERO else layout.spawn
	player.position = start
	player.set_facing(state.yaw if state.position != Vector3.ZERO else layout.spawn_yaw)
	add_child(player)
	camera_rig = FollowCamera.new()
	camera_rig.name = "CameraSuiveuse"
	camera_rig.target = player
	add_child(camera_rig)
	camera_rig.snap()
	var layer := CanvasLayer.new()
	layer.name = "Commandes"
	add_child(layer)
	stick = TouchStick.new()
	stick.camera = camera_rig
	layer.add_child(stick)
	player.stick = stick
	story = StoryDirector.new()
	story.name = "Recit"
	story.setup(self)
	add_child(story)
	if StealthField.has_data(layout.id):
		var field := StealthField.new()
		field.name = "Discretion"
		field.setup(self)
		add_child(field)
	_build_interactions()


func _physics_process(delta: float) -> void:
	player.camera_yaw = camera_rig.yaw
	state.play_time += delta


## Recopie le monde dans [param target] (appelé par `Saves` avant d'écrire).
func capture(target: GameState) -> void:
	target.place = layout.id
	target.position = player.global_position
	target.yaw = player.facing


func _build_interactions() -> void:
	for zone: Dictionary in layout.data.get("interactions", []):
		var area := Area3D.new()
		area.name = "Interaction_" + str(zone.get("id", "?"))
		var at: Array = zone.position
		area.position = Vector3(at[0], 1.0, at[1])
		var shape := CylinderShape3D.new()
		shape.radius = zone.get("radius", 1.0)
		shape.height = 2.0
		var collider := CollisionShape3D.new()
		collider.shape = shape
		area.add_child(collider)
		var flag: String = zone.get("flag", "")
		area.body_entered.connect(_on_zone_entered.bind(flag))
		add_child(area)


func _on_zone_entered(body: Node3D, flag: String) -> void:
	if body != player or flag.is_empty() or state.flags.get(flag, false):
		return
	state.flags[flag] = true
	flag_set.emit(flag)
