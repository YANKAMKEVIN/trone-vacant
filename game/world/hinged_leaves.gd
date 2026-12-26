class_name HingedLeaves
extends Node3D
## Battants d'une porte peinte d'un seul bloc, ouverts par le récit : l'objet (section `props` d'un
## lieu) porte `"battants": {"si": "<condition>", "duree": <secondes>, "ouverture": <0 à 1>}` et sa
## découpe est dans `data/decor/battants.json`. Les triangles des deux battants passent du modèle à
## deux maillages montés sur gonds, avec la même matière : fermée, la porte ne change pas.
##
## Elle s'ouvre quand `si` tient sur les drapeaux ([method StoryScene.holds]) et se referme sinon ;
## derrière, la lueur de la pièce monte avec l'ouverture. Sans `battants`, rien n'est découpé.

const SPECS := "res://data/decor/battants.json"
const POLL: float = 0.1
## Durée d'une ouverture complète [D].
const DURATION: float = 1.8

## Débord toléré d'un battant au-delà de l'axe de la porte, en mètres [D].
const SEAM: float = 0.05

## Ouverture : 0 fermée, 1 grande ouverte.
var opening: float = 0.0:
	set(value):
		opening = clampf(value, 0.0, 1.0)
		_pose()

var _state: GameState
var _entry: Dictionary = {}
var _angle: float = 0.0
var _energy: float = 0.0
var _light: OmniLight3D
var _leaves: Array[Node3D] = []
var _clock: float = 0.0
var _goal: float = 0.0
var _tween: Tween


## Monte les battants des portes de [param place] qui en demandent.
static func attach(place: Place) -> void:
	for prop: Dictionary in place.layout.data.get("props", []):
		if prop.has("battants"):
			var body := place.get_node_or_null("Salle/Objets/" + str(prop.get("id", ""))) as Node3D
			if body != null:
				mount(body, prop, place.state)


## Découpe la porte posée en [param body] ; null si son modèle n'a pas de découpe.
static func mount(body: Node3D, prop: Dictionary, state: GameState) -> HingedLeaves:
	var spec: Dictionary = DataFile.load_dict(SPECS).get(str(prop.get("model", "")), {})
	if spec.is_empty():
		push_error("Porte sans découpe dans %s : %s" % [SPECS, prop.get("id", "?")])
		return null
	var door := HingedLeaves.new()
	door.name = "Battants"
	door._state = state
	door._entry = prop.battants
	door._build(body, spec)
	body.add_child(door)
	door._goal = door._wanted()
	door.opening = door._goal
	return door


func _process(delta: float) -> void:
	_clock += delta
	if _clock < POLL:
		return
	_clock = 0.0
	var wanted := _wanted()
	if not is_equal_approx(wanted, _goal):
		_goal = wanted
		if _tween != null:
			_tween.kill()
		_tween = create_tween()
		_tween.tween_property(self, "opening", wanted,
			maxf(float(_entry.get("duree", DURATION)), 0.05) * absf(wanted - opening)) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Ouverture voulue par les drapeaux.
func _wanted() -> float:
	var condition := str(_entry.get("si", ""))
	if condition.is_empty() or not StoryScene.holds(condition, _state.flags):
		return 0.0
	return clampf(float(_entry.get("ouverture", 1.0)), 0.0, 1.0)


func _build(body: Node3D, spec: Dictionary) -> void:
	var size: Vector3 = body.get_meta("size")
	scale = Vector3.ONE * (size.y / float(spec.hauteur))
	_angle = deg_to_rad(float(spec.angle_deg))
	var b: Array = spec.boite
	var zone := AABB(Vector3(b[0], b[1], b[2]), Vector3(b[3] - b[0], b[4] - b[1], b[5] - b[2]))
	for side: float in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.name = "Gond%s" % ("Gauche" if side < 0.0 else "Droit")
		hinge.position = Vector3(side * float(spec.gonds[0]), 0.0, float(spec.gonds[1]))
		add_child(hinge)
		_leaves.append(hinge)
	for source: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		_cut(body, source, zone)
	var glow: Dictionary = spec.get("lueur", {})
	if not glow.is_empty():
		_energy = float(glow.energie)
		_light = OmniLight3D.new()
		_light.name = "Lueur"
		_light.position = Vector3(glow.position[0], glow.position[1], glow.position[2])
		_light.light_color = Color(str(glow.couleur))
		_light.omni_range = float(glow.portee)
		_light.set_meta("casts_shadow", false)
		add_child(_light)


## Sépare [param source] : le bâti garde son nœud, chaque battant va sous son gond.
func _cut(body: Node3D, source: MeshInstance3D, zone: AABB) -> void:
	var to_door := transform.affine_inverse() * PropPlacer._transform_to(body, source)
	var frame := ArrayMesh.new()
	var parts: Array[ArrayMesh] = [ArrayMesh.new(), ArrayMesh.new()]
	for surface in source.mesh.get_surface_count():
		var arrays := source.mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var lots: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
		for i in range(0, indices.size(), 3):
			var lot := 2
			var inside := true
			var most := -INF  # abscisses extrêmes du triangle : un battant ne passe pas l'axe
			var least := INF
			var middle := 0.0
			for k in 3:
				var p := to_door * points[indices[i + k]]
				most = maxf(most, p.x)
				least = minf(least, p.x)
				middle += p.x
				inside = inside and zone.has_point(p)
			if inside and middle < 0.0 and most <= SEAM:
				lot = 0
			elif inside and middle >= 0.0 and least >= -SEAM:
				lot = 1
			lots[lot].append_array(indices.slice(i, i + 3))
		for lot in 3:
			if lots[lot].is_empty():
				continue
			var target := frame if lot == 2 else parts[lot]
			target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _only(arrays, lots[lot]))
			target.surface_set_material(target.get_surface_count() - 1, source.get_active_material(surface))
	source.mesh = frame
	for side in 2:
		if parts[side].get_surface_count() == 0:
			continue
		var leaf := MeshInstance3D.new()
		leaf.name = "Battant"
		leaf.mesh = parts[side]
		leaf.cast_shadow = source.cast_shadow
		leaf.gi_mode = source.gi_mode
		leaf.transform = _leaves[side].transform.affine_inverse() * to_door
		_leaves[side].add_child(leaf)


## Les seuls sommets que désigne [param indices] : la boîte d'un battant est celle du battant.
static func _only(arrays: Array, indices: PackedInt32Array) -> Array:
	var rank := {}
	var kept := PackedInt32Array()
	var renamed := PackedInt32Array()
	for index in indices:
		if not rank.has(index):
			rank[index] = kept.size()
			kept.append(index)
		renamed.append(rank[index])
	var count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for channel in Mesh.ARRAY_MAX:
		if arrays[channel] == null or channel == Mesh.ARRAY_INDEX:
			continue
		var values: Variant = arrays[channel].duplicate()
		@warning_ignore("integer_division")
		var width: int = values.size() / count
		for i in kept.size():
			for k in width:
				values[i * width + k] = arrays[channel][kept[i] * width + k]
		values.resize(kept.size() * width)
		out[channel] = values
	out[Mesh.ARRAY_INDEX] = renamed
	return out


func _pose() -> void:
	if _leaves.size() < 2:
		return
	_leaves[0].rotation.y = _angle * opening
	_leaves[1].rotation.y = -_angle * opening
	if _light != null:
		_light.light_energy = _energy * opening
		_light.visible = opening > 0.0
