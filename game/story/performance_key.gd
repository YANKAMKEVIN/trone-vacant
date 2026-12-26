extends RefCounted
## Les deux moitiés de la clé de l'Aube se cherchent à fleur d'eau et s'emboîtent (chapitre 11, le gué).
## `{"type": "cle_aube", "temps": 0, "de_a": [x, h, z], "de_b": [x, h, z], "vers": [x, h, z],
##   "depart": 1.0, "jonction": 3.2, "blanc": 4.6, "echelle": 2.0}` : mêmes volumes que la relique portée
## ([LakeVisionKey]) ; la veine turquoise s'allume à la jonction, puis la clé réunie reste, blanche.
## Aucun éclair : une lueur courte, de faible portée. Passer la prise pose tout de suite la clé réunie.

const SPIN := 1.9


static func update(take: ScenePerformance, key: String, phases: Array, at: float) -> void:
	var spec: Dictionary = phases[0]
	var entry: Dictionary = take.objects.get(key, {})
	if not is_instance_valid(entry.get("node")):
		entry = _build(take, spec)
		take.objects[key] = entry
	var leave := float(spec.get("depart", 1.0))
	var join := float(spec.get("jonction", 3.2))
	var white := float(spec.get("blanc", join + 1.4))
	var k := smoothstep(leave, join, at) if take.playing else 1.0
	var joined := k >= 1.0
	var target := _point(take, spec.vers)
	var starts: Array[Vector3] = [_point(take, spec.de_a), _point(take, spec.de_b)]
	for i in 2:
		var half: Node3D = entry.halves[i]
		half.visible = not joined
		# Le courant les porte : une dérive qui se resserre, chacune tournant vers l'autre.
		var drift := Vector3(sin(at * 1.7 + i * 2.0), 0.0, cos(at * 1.3 + i)) * 0.03 * (1.0 - k)
		half.position = starts[i].lerp(target, k) + drift
		half.rotation = Vector3(-PI / 2.0, (1.0 - k) * SPIN * (1.0 if i == 0 else -1.0), 0.0)
	var whole: Node3D = entry.whole
	whole.visible = joined
	whole.position = target
	var glow: OmniLight3D = entry.light
	glow.position = target + Vector3.UP * 0.12
	if not take.playing:
		glow.light_energy = 0.0
		return
	# La veine s'allume à l'emboîtement, puis la lueur blanchit et retombe.
	var lit := smoothstep(join - 0.5, join + 0.25, at)
	var fade := smoothstep(join + 0.25, white, at)
	glow.light_color = Color("38e6dc").lerp(Color("f4f1e6"), fade)
	glow.light_energy = float(spec.get("energie", 1.5)) * lit * (1.0 - 0.6 * fade)


static func _build(take: ScenePerformance, spec: Dictionary) -> Dictionary:
	var root := Node3D.new()
	root.name = "CleAubeGue"
	take.add_child(root)
	var size := Vector3.ONE * float(spec.get("echelle", 2.0))
	var halves: Array[Node3D] = []
	for mirrored: bool in [false, true]:
		var half := LakeVisionKey.geometry(false, mirrored)
		half.scale = size
		root.add_child(half)
		halves.append(half)
	var whole := LakeVisionKey.united_geometry()
	whole.scale = size
	whole.rotation.x = -PI / 2.0
	whole.visible = false
	root.add_child(whole)
	var light := OmniLight3D.new()
	light.name = "Veine"
	light.omni_range = float(spec.get("portee", 1.6))
	light.light_energy = 0.0
	light.shadow_enabled = false
	root.add_child(light)
	return {"node": root, "halves": halves, "whole": whole, "light": light, "phase": 0}


static func _point(take: ScenePerformance, p: Array) -> Vector3:
	return Vector3(p[0], float(p[1]), p[2])
