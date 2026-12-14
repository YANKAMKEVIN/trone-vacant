class_name BestiaryTurntable
extends Control
## Le corps 3D d'une entrée du Bestiaire, qui tourne lentement sur lui-même dans sa propre petite
## scène (SubViewport, monde à part, fond transparent) : modèle du combat ([CharacterModel]) au
## repos, cadré sur sa boîte englobante, lumière de face chaude et contre-jour turquoise. Le doigt
## le fait tourner ; lâché, il reprend sa rotation. Au niveau bas, l'écran garde le portrait peint
## ([method allowed]). Le menu met l'arbre en pause : tout ici tourne en PROCESS_MODE_ALWAYS.

## Tour complet en secondes [D].
const TURN_SECONDS: float = 24.0
## Champ de la caméra et marge autour du corps [D].
const FOV: float = 30.0
const MARGIN: float = 1.06
## Vue de trois quarts, de face, au départ [D].
const START_YAW: float = PI - 0.6

var figure: String = ""
var portrait: String = ""
var viewport: SubViewport
var pivot: Node3D
var body: CharacterModel
var camera: Camera3D
var _dragging: bool = false


## Faux au niveau graphique bas (le portrait suffit) ; vrai sinon, et hors jeu (tests, captures).
static func allowed() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var graphics: Node = tree.root.get_node_or_null("Graphics") if tree != null else null
	return graphics == null or String(graphics.get("tier")) != "bas"


static func create(figure_id: String, portrait_path: String = "") -> BestiaryTurntable:
	var t := BestiaryTurntable.new()
	t.name = "Modele3D"
	t.figure = figure_id
	t.portrait = portrait_path
	t.mouse_filter = Control.MOUSE_FILTER_STOP
	return t


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var container := SubViewportContainer.new()
	container.stretch = true
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.5, 0.48)
	env.environment.ambient_light_energy = 0.6
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	viewport.add_child(env)
	var key := DirectionalLight3D.new()
	key.light_color = Color(1.0, 0.9, 0.78)
	key.light_energy = 1.4
	key.rotation = Vector3(deg_to_rad(-30), deg_to_rad(-35), 0)
	viewport.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.light_color = UiTokens.color("TURQUOISE")
	rim.light_energy = 0.9
	rim.rotation = Vector3(deg_to_rad(-15), deg_to_rad(160), 0)
	viewport.add_child(rim)
	pivot = Node3D.new()
	pivot.name = "Pivot"
	pivot.rotation.y = START_YAW
	viewport.add_child(pivot)
	camera = Camera3D.new()
	camera.fov = FOV
	viewport.add_child(camera)
	body = CharacterModel.create(figure, {})
	if body != null:
		pivot.add_child(body)
		body.play("idle")
	_frame()


## Recule la caméra pour que tout le corps tienne dans la vue, centré.
func _frame() -> void:
	var box := bounds()
	if box.size == Vector3.ZERO:
		box = AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1.6, 1))
	var center := box.get_center()
	# Le corps tourne autour de son propre centre, pas de l'origine de son modèle.
	if body != null:
		body.position = Vector3(-center.x, 0.0, -center.z)
	var aspect := maxf(0.2, custom_minimum_size.x / maxf(1.0, custom_minimum_size.y))
	var half_v := tan(deg_to_rad(FOV) / 2.0)
	var radius := maxf(box.size.y / 2.0, maxf(box.size.x, box.size.z) / 2.0 / aspect) * MARGIN
	# Un peu au-dessus, regard légèrement plongeant [D].
	var distance := radius / half_v + minf(box.size.x, box.size.z) * 0.5
	camera.position = Vector3(0.0, center.y + distance * 0.18, distance)
	camera.look_at(Vector3(0.0, center.y, 0.0))


## Boîte englobante du corps posé (repère du pivot), ou vide sans corps.
func bounds() -> AABB:
	if body == null:
		return AABB()
	var out := AABB()
	var first := true
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		var local := _relative(mesh) * mesh.get_aabb()
		out = local if first else out.merge(local)
		first = false
	return out


func _relative(node: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != pivot:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func _process(delta: float) -> void:
	if pivot != null and not _dragging:
		pivot.rotation.y = wrapf(pivot.rotation.y + TAU * delta / TURN_SECONDS, -PI, PI)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		_dragging = event.is_pressed()
	elif _dragging and (event is InputEventScreenDrag or event is InputEventMouseMotion):
		pivot.rotation.y += (event.relative.x as float) * 0.012
		accept_event()
