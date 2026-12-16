class_name TerrainMark2D
extends Node2D
## La marque visible de l'état de terrain d'un lieu peint (`data/deux_d/terrains.json`) : la
## Pénombre assombrit la forêt, la crue met de l'eau sur les passages bas et sur le sol du combat.
## Sans elle, le combat annonçait un état que rien ne montrait (QA 2D, chapitres 8 et 9).

const DATA: String = "res://data/deux_d/terrains.json"
const WATER: Shader = preload("res://game/deux_d/terrain_water_2d.gdshader")
const SHADE: Shader = preload("res://game/deux_d/terrain_shade_2d.gdshader")
## La nappe passe sur le décor, sous les corps ; la Pénombre sur les corps, sous la météo [D].
const WATER_Z: int = -5
const SHADE_Z: int = 55

static var _data: Dictionary = {}

var state_id: String = ""
var camera: Camera2D


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA)
	return _data


## État à montrer sur [param place_id] ("" : aucun).
static func state_of(place_id: String, state: GameState) -> String:
	var id := str(PlaceSound2D.conditions(place_id, state).get("etat", ""))
	return id if data().has(id) else ""


## Marque du lieu exploré, null sans état montré.
static func attach(place: Place2D) -> TerrainMark2D:
	var id := state_of(place.layout.id, place.state)
	if id.is_empty():
		return null
	var node := _create(id)
	var spec: Dictionary = data()[id]
	if id == "crue":
		var bands: Array = (spec.lieux as Dictionary).get(place.layout.id, [])
		for band: Array in bands:
			var sheet := _water(spec, Vector2(place.layout.size.x, float(band[1]) - float(band[0])), true)
			sheet.position = Vector2(0.0, float(band[0]))
			node.add_child(sheet)
		node.z_index = WATER_Z
	else:
		var view := place.get_viewport_rect().size / place.camera.zoom.x * 1.15
		var veil := _shade(spec, view, float(spec.voile), float(spec.opacite))
		veil.position = -view / 2.0
		node.add_child(veil)
		node.z_index = SHADE_Z
		node.camera = place.camera
		node.position = place.camera.position
	place.add_child(node)
	return node


## La même sur le fond de combat [param rect] : les combattants, devant, restent nets.
static func attach_backdrop(rect: Control, place_id: String, state: GameState) -> TerrainMark2D:
	var id := state_of(place_id, state)
	if id.is_empty():
		return null
	var node := _create(id)
	var spec: Dictionary = data()[id]
	if id == "crue":
		var from := rect.size.y * float(spec.combat)
		var sheet := _water(spec, Vector2(rect.size.x, rect.size.y - from), false)
		sheet.position = Vector2(0.0, from)
		node.add_child(sheet)
	else:
		node.add_child(_shade(spec, rect.size, float(spec.combat), float(spec.opacite)))
	rect.add_child(node)
	return node


func _process(_delta: float) -> void:
	if camera != null:
		position = camera.position


static func _create(id: String) -> TerrainMark2D:
	var node := TerrainMark2D.new()
	node.name = "Terrain"
	node.state_id = id
	return node


static func _water(spec: Dictionary, size: Vector2, both: bool) -> ColorRect:
	var mat := _material(WATER, size)
	var water := Color(str(spec.couleur))
	water.a = float(spec.opacite)
	mat.set_shader_parameter("water", water)
	mat.set_shader_parameter("foam", Color(str(spec.ecume)))
	mat.set_shader_parameter("both_edges", 1.0 if both else 0.0)
	return _sheet("Eau", size, mat)


static func _shade(spec: Dictionary, size: Vector2, veil: float, edge: float) -> ColorRect:
	var mat := _material(SHADE, size)
	var dark := Color(str(spec.couleur))
	dark.a = edge
	mat.set_shader_parameter("shade", dark)
	mat.set_shader_parameter("veil", veil)
	mat.set_shader_parameter("inner", float(spec.rayon))
	mat.set_shader_parameter("outer", float(spec.bord))
	return _sheet("Ombre", size, mat)


static func _material(shader: Shader, size: Vector2) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("size", size)
	mat.set_shader_parameter("drift", 0.0 if Settings.values.switch("mouvements_reduits") else 1.0)
	return mat


static func _sheet(node_name: String, size: Vector2, mat: ShaderMaterial) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.size = size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat
	return rect
