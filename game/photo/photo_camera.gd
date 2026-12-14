class_name PhotoCamera
extends Camera3D
## Caméra du mode photo : elle tourne pendant que le monde est figé (PROCESS_MODE_ALWAYS) et
## suit [PhotoRules] chaque image. Ni le point visé ni l'œil ne traversent un mur : deux rayons
## (des épaules de Kamé vers le point visé, puis du point visé vers l'œil) les ramènent devant
## l'obstacle. Flou de profondeur au niveau haut, mise au point sur Kamé.

## Hauteur d'où part le rayon vers le point visé (épaules de Kamé), en mètres.
const CHEST: float = 1.1

var rules: PhotoRules
## Kamé (ses pieds donnent l'ancre) et les corps à ignorer par les rayons.
var hero: Node3D
var tier: String = ""
var _attrs: CameraAttributesPractical
var _excluded: Array[RID] = []


static func create(photo_rules: PhotoRules, hero_body: Node3D, graphics_tier: String) -> PhotoCamera:
	var c := PhotoCamera.new()
	c.name = "CameraPhoto"
	c.rules = photo_rules
	c.hero = hero_body
	c.tier = graphics_tier
	return c


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	near = 0.05
	if hero is CollisionObject3D:
		_excluded.append((hero as CollisionObject3D).get_rid())
	_attrs = CameraAttributesPractical.new()
	attributes = _attrs
	update_now()


## Exclut aussi [param body] des rayons (un compagnon, un objet qu'on peut traverser).
func exclude(body: CollisionObject3D) -> void:
	_excluded.append(body.get_rid())


func _process(_delta: float) -> void:
	update_now()


## Place la caméra selon les réglages en cours (appelé chaque image et après chaque geste).
func update_now() -> void:
	if rules == null or hero == null or not is_inside_tree():
		return
	var anchor := hero.global_position
	var chest := anchor + Vector3.UP * minf(CHEST, rules.offset.y)
	var aim := rules.pulled(chest, rules.target(anchor), _hit(chest, rules.target(anchor)))
	var wanted := aim + rules.back() * float(rules.settings.get("distance", 3.2))
	var eye := rules.pulled(aim, wanted, _hit(aim, wanted), rules.min_distance())
	global_transform = rules.camera_transform(eye, aim)
	fov = rules.fov
	_set_focus(eye.distance_to(anchor + Vector3.UP * rules.offset.y))


## Point du premier obstacle entre [param from] et [param to], ou null.
func _hit(from: Vector3, to: Vector3) -> Variant:
	var space := get_world_3d().direct_space_state if get_world_3d() != null else null
	if space == null:
		return null
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = _excluded
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)
	return hit.get("position") if not hit.is_empty() else null


func _set_focus(focus: float) -> void:
	var amount := rules.blur_amount(tier)
	_attrs.dof_blur_far_enabled = amount > 0.0
	if amount <= 0.0:
		return
	var data: Dictionary = rules.settings.get("flou", {})
	_attrs.dof_blur_far_distance = focus + float(data.get("derriere", 1.2))
	_attrs.dof_blur_far_transition = float(data.get("fondu", 4.0))
	_attrs.dof_blur_amount = amount
