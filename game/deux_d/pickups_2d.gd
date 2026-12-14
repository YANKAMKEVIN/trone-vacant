class_name Pickups2D
extends Node2D
## Récolte ([Harvest]) et trouvailles ([Finds]) d'un lieu peint : un scintillement au sol, couleur de
## la matière ou or, et le bouton PRENDRE. Mêmes objets, mêmes drapeaux et même sac qu'en 3D.

## Grains d'un scintillement, sa largeur (px) et sa hauteur de vol [D].
const GRAINS: int = 9
const SPREAD: Vector2 = Vector2(22.0, 10.0)
const GOLD: Color = Color("e8c25a")

## Un point de récolte vient d'être pris (premières minutes).
signal harvested(point: Dictionary)

var place: Place2D
## Scintillement de chaque prise encore là : id du déclencheur → nœud.
var glints: Dictionary = {}


static func attach(target: Place2D) -> Pickups2D:
	var node := Pickups2D.new()
	node.name = "Ramassages"
	node.place = target
	target.add_child(node)
	return node


func _ready() -> void:
	for point in Harvest.points({"recolte": place.layout.place_pickups("recolte")}):
		_add(HarvestSpots.ACTION_PREFIX + str(point.id), point, HarvestSpots.RADIUS, HarvestSpots.VERB,
			HarvestSpots.GLINTS.get(str(point.objet), HarvestSpots.DEFAULT_GLINT), _harvest,
			func() -> bool: return Harvest.available(place.state, place.layout.id, point))
	for find in place.layout.place_pickups("trouvailles"):
		_add("trouvaille_" + str(find.id), find, float(find.get("rayon", 1.0)), str(find.get("verbe", Finds.DEFAULT_VERB)),
			GOLD, _find,
			func() -> bool: return Finds.available(place.layout.id, {"trouvailles": [find]}, place.state.flags).size() == 1)


func _add(id: String, entry: Dictionary, radius: float, verb: String, color: Color, take: Callable, open: Callable) -> void:
	var at := Vector2(float(entry.position[0]), float(entry.position[1]))
	var act := func() -> void:
		if open.call():
			take.call(id, entry)
	place.story.add_action(id, at, radius, verb, act, open)
	if open.call():
		var glint := _glint(color)
		glint.name = "Lueur_" + str(entry.id)
		glint.position = place.layout.to_px(at)
		add_child(glint)
		glints[id] = glint


func _harvest(id: String, point: Dictionary) -> void:
	var result := Harvest.take(place.state, place.layout.id, point)
	var item := str(BagModel.item(str(point.objet)).nom)
	if not bool(result.ok):
		_tell(CraftCatalog.shared().text("plein", {"nom": item}), false)
		return
	_tell(CraftCatalog.shared().text("pris", {"n": int(result.ajoute), "nom": item}), true)
	_put_out(id)
	harvested.emit(point)
	Saves.save_now()


func _find(id: String, find: Dictionary) -> void:
	var message := Finds.take(place.layout.id, find, place.state)
	var flag := Finds.flag(place.layout.id, str(find.id))
	var done := bool(place.state.flags.get(flag, false))
	_tell(message, done)
	if done:
		_put_out(id)
		place.flag_set.emit(flag)


func _tell(message: String, done: bool) -> void:
	place.story.banner.notify(message, "progres" if done else "info")
	Audio.play_sound("ui_valider" if done else "ui_erreur")
	if done:
		Settings.vibrate("toucher")


func _put_out(id: String) -> void:
	if glints.has(id):
		(glints[id] as Node).queue_free()
		glints.erase(id)


## Lueur douce au sol et grains qui montent, lisibles de jour comme de nuit (sans la teinte du lieu).
static func _glint(color: Color) -> Node2D:
	var node := Node2D.new()
	node.z_index = -1
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var halo := Sprite2D.new()
	halo.texture = Ambience2D.glow_texture()
	halo.scale = Vector2(0.62, 0.3)
	halo.modulate = Color(color, 0.55)
	halo.material = add
	node.add_child(halo)
	var p := CPUParticles2D.new()
	p.amount = GRAINS
	p.lifetime = 1.8
	p.preprocess = 1.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = SPREAD
	p.direction = Vector2.UP
	p.spread = 20.0
	p.gravity = Vector2(0, -10)
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 22.0
	p.texture = Ambience2D.glow_texture()
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.11
	var fade := Gradient.new()
	fade.set_color(0, Color(color, 0.0))
	fade.set_color(1, Color(color, 0.0))
	fade.add_point(0.25, Color(color.lightened(0.4), 1.0))
	fade.add_point(0.7, Color(color, 0.7))
	p.color_ramp = fade
	p.material = add
	node.add_child(p)
	return node
