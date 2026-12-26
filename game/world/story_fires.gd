class_name StoryFires
extends Node3D
## Feux d'histoire d'un lieu (section `feux_recit`) : un feu qui ne brûle que si une condition
## sur les drapeaux tient ([method StoryScene.holds]), et qui prend sous les yeux du joueur quand
## le récit pose le drapeau (la Forge du sommet, rallumée par Ngando au chapitre 2).
##
## Entrée : `{"id", "si", "position": [x, y, z]` (y au-dessus du sol du tracé), `"color"`,
## `"energy"`, `"range"`, `"etincelles"` (gerbe d'étincelles), `"fumee"` (colonne de fumée),
## `"support"` (brasero qui porte la flamme, [method _add_stand])`}`.
## La lumière monte en [constant RISE] secondes ; flammes, étincelles et fumée en particules CPU,
## réduites aux niveaux de graphismes bas ([method _amount]).

## Durée de la montée du feu quand il prend [D].
const RISE: float = 1.6
## Intervalle de lecture des drapeaux [D] : le récit les change rarement.
const POLL: float = 0.25

var _place: Place
var _entries: Array = []
var _lit: Dictionary = {}
var _clock: float = 0.0
var _looks: Dictionary = {}


## Ajoute les feux d'histoire de [param place] ; null s'il n'en a pas.
static func attach(place: Place) -> StoryFires:
	var entries: Array = place.layout.data.get("feux_recit", [])
	if entries.is_empty():
		return null
	var fires := StoryFires.new()
	fires.name = "FeuxRecit"
	fires._place = place
	fires._entries = entries
	place.add_child(fires)
	fires._refresh(true)
	return fires


## Feux allumés, par identifiant (pour les tests).
func lit_ids() -> Array:
	return _lit.keys()


func _process(delta: float) -> void:
	_clock += delta
	if _clock < POLL:
		return
	_clock = 0.0
	_refresh(false)


func _refresh(instant: bool) -> void:
	for entry: Dictionary in _entries:
		var id := str(entry.get("id", ""))
		var burning := StoryScene.holds(str(entry.get("si", "")), _place.state.flags)
		preload("res://game/world/story_hearth_look.gd").update(_place, entry, burning, instant, _looks)
		if burning and not _lit.has(id):
			_lit[id] = _build(entry, instant)
		elif not burning and _lit.has(id):
			(_lit[id] as Node).queue_free()
			_lit.erase(id)


func _build(entry: Dictionary, instant: bool) -> Node3D:
	var at: Array = entry.position
	var root := Node3D.new()
	root.name = "Feu_" + str(entry.get("id", "?"))
	root.position = Vector3(at[0], at[1] + _place.layout.ground_y(at[0], at[2]), at[2])
	add_child(root)
	var color := Color(str(entry.get("color", "ff8a3a")))
	var light := OmniLight3D.new()
	light.name = "Lumiere"
	light.light_color = color
	light.omni_range = float(entry.get("range", 9.0))
	light.omni_attenuation = 1.2
	light.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
	light.set_meta("casts_shadow", false)
	root.add_child(light)
	var energy := float(entry.get("energy", 3.0))
	if instant:
		light.light_energy = energy
	else:
		light.light_energy = 0.0
		create_tween().tween_property(light, "light_energy", energy, RISE) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	light.add_child(FireFlicker.new())
	_add_stand(root, entry, float(at[1]))
	var flame := RoomLighting._flame(Vector3(0, 0.3, 0), color)
	flame.amount = _amount(flame.amount)
	root.add_child(flame)
	if entry.get("etincelles", false):
		root.add_child(_sparks(color))
	if entry.get("fumee", false):
		var smoke := _smoke()
		var shift: Array = entry.get("fumee_decalage", [])
		if shift.size() == 3: smoke.position = Vector3(shift[0], shift[1], shift[2])
		root.add_child(smoke)
	return root


## Support du feu (`"support": {"model", "height"}`) : la flamme brûle dans un brasero au lieu de
## flotter dans l'herbe. Il n'existe que le temps du feu et ne se dessine pas de loin [D].
func _add_stand(root: Node3D, entry: Dictionary, lift: float) -> void:
	var stand: Dictionary = entry.get("support", {})
	if stand.is_empty():
		return
	var body := PropPlacer.place({"id": "Support", "model": stand.get("model", ""), "collider": "none",
		"height": float(stand.get("height", 1.2)), "position": [0.0, -lift, 0.0]})
	if body == null:
		return
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		mesh.visibility_range_end = 70.0
	root.add_child(body)


## Gerbe d'étincelles qui montent en tournoyant et s'éteignent haut au-dessus du feu.
func _sparks(color: Color) -> CPUParticles3D:
	var sparks := _particles("Etincelles", _amount(24), 1.6, 0.025)
	sparks.emission_sphere_radius = 0.3
	sparks.spread = 25.0
	sparks.gravity = Vector3(0, 0.6, 0)
	sparks.initial_velocity_min = 1.2
	sparks.initial_velocity_max = 2.6
	sparks.angular_velocity_min = -90.0
	sparks.angular_velocity_max = 90.0
	sparks.tangential_accel_min = -0.8
	sparks.tangential_accel_max = 0.8
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.92, 0.6, 1.0))
	ramp.set_color(1, Color(color.r, color.g * 0.35, 0.0, 0.0))
	sparks.color_ramp = ramp
	return sparks


## Fumée claire qui monte et s'élargit, poussée par le vent des Monts.
func _smoke() -> CPUParticles3D:
	var smoke := _particles("Fumee", _amount(14), 4.0, 0.9)
	smoke.position = Vector3(0, 1.2, 0)
	smoke.emission_sphere_radius = 0.25
	smoke.spread = 10.0
	smoke.gravity = Vector3(0.35, 0.5, 0)
	smoke.initial_velocity_min = 0.4
	smoke.initial_velocity_max = 0.7
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.4))
	grow.add_point(Vector2(1, 1.6))
	smoke.scale_amount_curve = grow
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.55, 0.52, 0.5, 0.35))
	ramp.set_color(1, Color(0.7, 0.7, 0.72, 0.0))
	smoke.color_ramp = ramp
	(smoke.mesh.material as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	return smoke


func _particles(node_name: String, amount: int, lifetime: float, size: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.name = node_name
	particles.amount = amount
	particles.lifetime = lifetime
	particles.local_coords = false
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.direction = Vector3.UP
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	particles.mesh = quad
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return particles


## Nombre de particules selon le niveau de graphismes (×1, ×0,6, ×0,3 comme le climat).
static func _amount(base: int) -> int:
	var factor := 1.0
	match Graphics.tier:
		"moyen":
			factor = 0.6
		"bas":
			factor = 0.3
	return maxi(4, int(round(base * factor)))
