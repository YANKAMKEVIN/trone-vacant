class_name HarvestSpots
extends Node3D
## Points de récolte d'un lieu ([Harvest]) : un scintillement léger au sol là où l'on peut
## PRENDRE (couleur de la matière), le bouton contextuel qui l'offre, l'objet ajouté au sac avec
## une bannière, puis la sauvegarde. Un point pris s'éteint jusqu'au prochain repos au foyer.

## Couleur du scintillement de chaque matière [D] ; blanc doré sinon.
const GLINTS: Dictionary = {
	"herbes_altitude": Color("c9e6a0"),
	"resine_pin": Color("f0a540"),
	"minerai_fer": Color("e8794a"),
}
const DEFAULT_GLINT: Color = Color("f1dca0")
## Portée du bouton PRENDRE autour d'un point (m) [D].
const RADIUS: float = 0.9
const ACTION_PREFIX: String = "recolte."
## Verbe du bouton contextuel (bible UI/UX : « prendre »).
const VERB: String = "PRENDRE"

## Un point vient d'être pris (premières minutes : l'aide de la récolte est acquise).
signal taken(point: Dictionary)

var place: Place
## Scintillement de chaque point (id → nœud).
var glints: Dictionary = {}


static func create(target: Place) -> HarvestSpots:
	var spots := HarvestSpots.new()
	spots.name = "Recolte"
	spots.place = target
	for point in Harvest.points(target.layout.data):
		spots._add(point)
	return spots


func _add(point: Dictionary) -> void:
	var id := str(point.id)
	var at: Array = point.position
	var glint := _glint(GLINTS.get(str(point.objet), DEFAULT_GLINT))
	glint.name = "Point_" + id
	glint.position = Vector3(float(at[0]), 0.35 + place.layout.ground_y(float(at[0]), float(at[1])), float(at[1]))
	glint.visible = Harvest.available(place.state, place.layout.id, point)
	add_child(glint)
	glints[id] = glint
	place.story.add_action(ACTION_PREFIX + id, Vector2(float(at[0]), float(at[1])), RADIUS,
		VERB, take.bind(point),
		func() -> bool: return Harvest.available(place.state, place.layout.id, point))


## PRENDRE : l'objet va au sac (bannière), le point s'éteint, la partie est gardée.
func take(point: Dictionary) -> Dictionary:
	var result := Harvest.take(place.state, place.layout.id, point)
	var catalog := CraftCatalog.shared()
	var item_name := str(BagModel.item(str(point.objet)).nom)
	if not bool(result.ok):
		place.story.banner.notify(catalog.text("plein", {"nom": item_name}), "info")
		Audio.play_sound("ui_erreur")
		return result
	(glints[str(point.id)] as Node3D).visible = false
	place.story.banner.notify(catalog.text("pris", {"n": int(result.ajoute), "nom": item_name}), "progres")
	Settings.vibrate("toucher")
	Audio.play_sound("ui_valider")
	taken.emit(point)
	Saves.save_now()
	return result


## Scintillement : quelques grains qui montent doucement, sans lumière (aucun coût d'ombre).
static func _glint(color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 7
	p.lifetime = 1.8
	p.preprocess = 1.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.22
	p.direction = Vector3.UP
	p.spread = 20.0
	p.gravity = Vector3(0, 0.15, 0)
	p.initial_velocity_min = 0.08
	p.initial_velocity_max = 0.22
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	var fade := Gradient.new()
	fade.set_color(0, Color(color, 0.0))
	fade.set_color(1, Color(color, 0.0))
	fade.add_point(0.25, Color(color, 1.0))
	fade.add_point(0.7, Color(color, 0.6))
	p.color_ramp = fade
	var quad := QuadMesh.new()
	quad.size = Vector2(0.07, 0.07)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	p.mesh = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
