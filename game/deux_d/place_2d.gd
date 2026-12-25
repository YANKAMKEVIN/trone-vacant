class_name Place2D
extends Node2D
## Un lieu jouable du Trône vacant 2D : décor peint en couches ([MapLayout2D]), murs, héros
## peint qui marche librement, personnages des scènes, caméra qui suit, joystick, et le même
## récit que le jeu 3D ([StoryDirector] branché par [Place2DStoryHost]).
## La partie garde la position en mètres du récit (format de sauvegarde inchangé).

signal flag_set(flag: String)
signal travel_requested(step: Dictionary)

## Couche des murs et meubles ; le héros est sur la couche 2 (CLAUDE.md, couches physiques).
const WALL_LAYER: int = 1
## Vitesse de suivi de la caméra (par seconde) [D].
const CAMERA_FOLLOW: float = 6.0

var layout: MapLayout2D
var state: GameState
var hero: Hero2D
var camera: Camera2D
## Cadrage des scènes et de l'arrivée.
var scenes: SceneCamera2D
var stick: TouchStick
## Décalage de vue donné par le pouce droit, en px de la peinture (regarder plus loin en marchant).
var peek: Vector2 = Vector2.ZERO
const PEEK_GAIN: float = 1.6 # [D]
const PEEK_EASE: float = 7.0 # [D]
var story: StoryDirector
var host: Place2DStoryHost
## Monde trié en profondeur (héros et personnages).
var world: Node2D
## Personnages posés : {"si": condition, "figure": Figure2D, "id": identifiant}.
var cast: Array[Dictionary] = []
## Passage discret du lieu (null s'il n'y en a pas).
var stealth: StealthField2D
## Aides des premières minutes et sceau de sauvegarde.
var coach: CoachLayer2D
## Foyer et forge ; récolte et trouvailles.
var camp: CampLayer2D
## Conseil de guerre et bataille de la plaine (chapitre 14) : les écrans de la 3D.
var army: ArmyLayer
## Table de la carte du camp de l'Aube (chapitre 12).
var journey: JourneyLayer2D
var pickups: Pickups2D


static func create(game_state: GameState) -> Place2D:
	var map := MapLayout2D.load_place(game_state.place)
	if map.id.is_empty():
		push_error("Carte 2D inconnue : %s" % game_state.place)
		return null
	var place := Place2D.new()
	place.name = "Lieu2D"
	place.layout = map
	place.state = game_state
	return place


func _ready() -> void:
	for problem in layout.problems:
		push_warning("Carte %s : %s" % [layout.id, problem])
	# Autour d'une pièce peinte : le noir (diorama).
	RenderingServer.set_default_clear_color(Color.BLACK)
	_build_layers()
	Ambience2D.attach(self, layout)
	_build_walls()
	PlaceLight2D.apply(self)
	world = Node2D.new()
	world.name = "Monde"
	world.y_sort_enabled = true
	var lit := get_node_or_null("Eclairage") as CanvasModulate
	if lit != null:
		world.modulate = PlaceLight2D.body_balance(lit.color)
	Exposure2D.apply(self, scene_mean())
	add_child(world)
	HeroSwitch.sync(state)
	hero = Hero2D.new()
	hero.name = "Heros"
	hero.layout = layout
	var start := layout.spawn
	if state.position != Vector3.ZERO:
		start = layout.to_px(Vector2(state.position.x, state.position.z))
	# Une position du récit qui tombe dans un mur de la peinture : départ de la carte.
	if layout.blocked(start):
		start = layout.spawn
	hero.position = start
	hero.figure = Figure2D.create(hero_figure(), layout.scale.x, layout.figure_size)
	hero.add_child(hero.figure)
	world.add_child(hero)
	hero.set_facing(state.yaw if state.position != Vector3.ZERO else layout.spawn_yaw)
	camera = Camera2D.new()
	camera.name = "Camera"
	_fit_zoom()
	get_viewport().size_changed.connect(_fit_zoom)
	add_child(camera)
	camera.position = camera_target()
	camera.reset_smoothing()
	var controls := CanvasLayer.new()
	controls.name = "Commandes"
	add_child(controls)
	stick = TouchStick.new()
	controls.add_child(stick)
	hero.stick = stick
	host = Place2DStoryHost.new(self)
	story = StoryDirector.new()
	story.name = "Recit"
	story.setup_host(host, layout.place_triggers(StoryCatalog.triggers(layout.id)))
	add_child(story)
	DialoguePortrait.attach(story)
	story.banner.covers_body = body_under
	_build_cast()
	if not EncounterField.files(layout.id).is_empty():
		EncounterField2D.attach(self)
	if StealthField2D.has_data(layout.id):
		stealth = StealthField2D.create(self)
		add_child(stealth)
	camp = CampLayer2D.attach_2d(self)
	army = ArmyLayer.attach(self)
	journey = JourneyLayer2D.attach_2d(self)
	pickups = Pickups2D.attach(self)
	PlaceSound2D.attach(self)
	TensionLayer2D.attach(self)
	Reactions2D.attach(self)
	PartyFollowers2D.attach(self)
	Fauna2D.attach(self)
	Weather2D.attach(self)
	coach = CoachLayer2D.attach_2d(self)
	story.scene_finished.connect(func(_id: String) -> void: refresh_cast())
	story.scene_started.connect(func(_id: String) -> void: refresh_cast())
	story.line_presented.connect(func(_step: Dictionary) -> void: refresh_cast())
	scenes = SceneCamera2D.attach(self)


## Planche du héros : celle de l'équipe, ou celle que le lieu impose (Alma aux portes, prologue).
func hero_figure() -> String:
	var forced: Variant = layout.data.get("figure_heros")
	if forced is Dictionary and StoryScene.holds(str(forced.get("si", "")), state.flags) \
			and Figure2D.has_art(str(forced.get("figure", ""))):
		return str(forced.figure)
	return CharacterAge.figure_of(state.party.chief, state.flags)


func _physics_process(delta: float) -> void:
	state.play_time += delta


func _process(delta: float) -> void:
	scenes.step(delta)
	var want := stick.look_offset * PEEK_GAIN / camera.zoom.x if stick != null and scenes.shot == "marche" else Vector2.ZERO
	peek = peek.lerp(want, minf(1.0, PEEK_EASE * delta))
	var follow := CAMERA_FOLLOW if scenes.shot == "marche" else SceneCamera2D.EASE
	camera.position = camera.position.lerp(camera_target(), minf(1.0, follow * delta))
	camera.position = _inside(camera.position)
	camera.position.y = minf(camera.position.y, scenes.lowest())


## Ramène [param at] dans la peinture : quand le cadre recule plus vite que la caméra ne glisse, un
## liseré noir se voyait au bord (forêt du fleuve, 14/12). Le bas est réglé par l'ombre des scènes.
func _inside(at: Vector2) -> Vector2:
	var half := get_viewport_rect().size / camera.zoom.x / 2.0
	var frame := layout.frame
	if frame.size.x > half.x * 2.0:
		at.x = clampf(at.x, frame.position.x + half.x, frame.end.x - half.x)
	if frame.size.y > half.y * 2.0:
		at.y = maxf(at.y, frame.position.y + half.y)
	return at


## Zoom de la caméra : celui de la carte, agrandi si la peinture ne remplit pas la vue.
func _fit_zoom() -> void:
	var z := layout.cover_zoom(get_viewport_rect().size)
	camera.zoom = Vector2(z, z)
	if scenes != null:
		scenes.base_zoom = z


## Où regarde la caméra : le héros, sans montrer au-delà de la carte ; une carte plus petite que
## l'écran reste centrée (une pièce posée dans le noir, comme un diorama).
func camera_target() -> Vector2:
	var view := get_viewport_rect().size / camera.zoom.x
	var out := Vector2.ZERO
	var frame := layout.frame
	var center := (scenes.center(view) if scenes != null else hero.position) + peek
	for axis in 2:
		if frame.size[axis] <= view[axis]:
			out[axis] = frame.position[axis] + frame.size[axis] / 2.0
		else:
			out[axis] = clampf(center[axis], frame.position[axis] + view[axis] / 2.0,
				frame.end[axis] - view[axis] / 2.0 + (scenes.under(view.y) if axis == 1 and scenes != null else 0.0))
	return out


## Recopie le monde dans [param target] (appelé par `Saves` avant d'écrire) : mètres du récit.
func capture(target: GameState) -> void:
	target.place = layout.id
	var at := hero.meters()
	target.position = Vector3(at.x, 0.0, at.y)
	target.yaw = hero.facing


func _build_layers() -> void:
	for layer in layout.layers:
		var path := str(layer.image)
		if not ResourceLoader.exists(path):
			push_warning("Couche absente : %s" % path)
			continue
		var sprite := Sprite2D.new()
		sprite.name = "Couche_%s" % path.get_file().get_basename()
		sprite.texture = load(path) as Texture2D
		sprite.centered = false
		sprite.position = layer.position
		sprite.z_index = int(layer.z)
		var tex_size := sprite.texture.get_size()
		# La peinture couvre toute la carte, quelle que soit sa résolution.
		if layer.position == Vector2.ZERO and tex_size.x > 0.0:
			sprite.scale = layout.size / tex_size
		add_child(sprite)


func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.name = "Murs"
	body.collision_layer = WALL_LAYER
	body.collision_mask = 0
	add_child(body)
	for wall in layout.walls:
		var polygon := CollisionPolygon2D.new()
		polygon.polygon = wall
		body.add_child(polygon)
	# Bords de la carte.
	var edges := [Rect2(-64, -64, layout.size.x + 128, 64), Rect2(-64, layout.size.y, layout.size.x + 128, 64),
		Rect2(-64, 0, 64, layout.size.y), Rect2(layout.size.x, 0, 64, layout.size.y)]
	for edge: Rect2 in edges:
		var shape := RectangleShape2D.new()
		shape.size = edge.size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.position = edge.get_center()
		body.add_child(collider)


func _build_cast() -> void:
	for actor in layout.place_actors(StoryCatalog.actors(layout.id)):
		_add_member(str(actor.get("id", "")), str(actor.get("personnage", "")), actor)
	for trigger in story.triggers:
		var npc: Variant = trigger.get("pnj", false)
		if npc is String or npc == true:
			_add_member(str(trigger.get("id", "")), str(npc) if npc is String else str(trigger.get("id", "")), trigger)
	refresh_cast()


func _add_member(id: String, who: String, data: Dictionary) -> void:
	var at: Array = data.get("position", [0, 0])
	var figure := Figure2D.create(CharacterAge.figure_of(who, state.flags), layout.scale.x, layout.figure_size)
	figure.name = "Pnj_" + id
	figure.position = layout.to_px(Vector2(float(at[0]), float(at[1])))
	figure.facing = Figure2D.yaw_name(deg_to_rad(float(data.get("orientation_deg", 0.0))))
	world.add_child(figure)
	cast.append({"si": str(data.get("si", "")), "pendant": str(data.get("pendant", "")),
		"figure": figure, "id": id, "suit": bool(data.get("suit", false))})


## Montre les personnages dont la condition tient.
func refresh_cast() -> void:
	var scene_id := story.runner.scene.id if story.runner != null else ""
	for member in cast:
		var during := str(member.get("pendant", ""))
		(member.figure as Figure2D).visible = StoryScene.holds(str(member.si), state.flags) \
			and (during.is_empty() or during == scene_id)


## Vrai si un personnage montré se tient sous [param on_screen] (rectangle de l'écran).
func body_under(on_screen: Rect2) -> bool:
	for body: Figure2D in get_tree().get_nodes_in_group(Figure2D.GROUP):
		if not body.is_visible_in_tree() or not is_ancestor_of(body):
			continue
		var at := body.get_global_transform_with_canvas()
		var tall := body.height_px * at.get_scale().y
		if on_screen.intersects(Rect2(at.origin - Vector2(tall * 0.22, tall), Vector2(tall * 0.44, tall))):
			return true
	return false


## Personnage posé sous [param id] (null s'il n'y en a pas).
func member(id: String) -> Figure2D:
	for m in cast:
		if str(m.id) == id:
			return m.figure
	return null


## Luminosité moyenne attendue du lieu à l'écran (peinture × lumière du moment), -1 sans mesure.
func scene_mean() -> float:
	var mean := Exposure2D.painted_mean(layout.id)
	var lit := get_node_or_null("Eclairage") as CanvasModulate
	return mean * Exposure2D.tint_gain(lit.color) if mean > 0.0 and lit != null else mean
