class_name PineGrove
extends RefCounted
## Pins au-delà des limites d'un lieu (`dehors.pins`, [PlaceOutside]) : décor seul, sans collision ni
## ombre, un appel de dessin par ligne et par quartier.
##
## Une ligne : {id, modele (description d'un pin), forme, variante, leger (version simple), teinte, dense (masqué au niveau bas)} et soit
## `points` [[x, y, z, tour (°), hauteur], …], soit `couronne` : {ecart [min, max] au-delà du bord du
## lieu, nombre, hauteur [min, max], graine, pente [[écart, y], …] (le terrain qui plonge),
## vides [[cap (°), demi-angle], …] : percées laissées ouvertes sur le lointain}, soit `semis` (lieu tracé) :
## {ecart [min, max] au-delà du bord praticable, pas, hauteur [min, max], graine} : posés sur le terrain, jamais
## sur une voie ni une clairière.
## `voile` (0 à 1) : au loin, à la place du brouillard du moteur qui en ferait des aplats, cette part de la brume
## du moment ([method tune]).

static var _clear: Shader


static func build(specs: Array, layout: RoomLayout, root: Node3D) -> void:
	for spec: Dictionary in specs:
		var model: Dictionary = DataFile.load_dict(str(spec.modele))
		var form := ModeledProp.form_of(model, spec)
		var light := bool(spec.get("leger", false))
		var mesh := ModeledProp.mesh(str(spec.modele), model, form, int(spec.get("variante", 0)), light)
		var paint := ModeledProp.material(str(spec.modele), model, Color(str(spec.get("teinte", "ffffff"))))
		if spec.has("voile"):
			paint = veiled(paint, float(spec.voile))
		var quarters := {}
		var trees := spots(spec, Vector2(layout.size.x, layout.size.z) / 2.0)
		if spec.has("semis") and layout.trail != null:
			trees.append_array(sown(spec.semis, layout))
		for tree in trees:
			var key := posmod(roundi(atan2(tree.x, -tree.z) / (PI / 2.0)), 4)
			if not quarters.has(key):
				quarters[key] = []
			(quarters[key] as Array).append(tree)
		for key: int in quarters:
			var batch := _batch("%s_%d" % [spec.id, key], mesh, paint, quarters[key], float(model.hauteur),
				int(spec.get("graine", 3)))
			if bool(spec.get("dense", false)):
				batch.add_to_group(TrailDressing.DENSE_GROUP)
			root.add_child(batch)


## Copie de [param paint] hors du brouillard du moteur, voilée de la part [param share] de la brume.
static func veiled(paint: ShaderMaterial, share: float) -> ShaderMaterial:
	if _clear == null:
		_clear = Shader.new()
		_clear.code = PineMesh.SHADER.code.replace("render_mode cull_disabled,", "render_mode cull_disabled, fog_disabled,") \
			.replace("void vertex() {", "uniform vec3 brume : source_color = vec3(0.0);\nuniform float part = 0.0;\n\nvoid vertex() {") \
			.replace("\tALPHA = cut;", "\tALBEDO *= 1.0 - part;\n\tEMISSION = brume * part;\n\tALPHA = cut;")
	var own := paint.duplicate() as ShaderMaterial
	own.shader = _clear
	own.set_shader_parameter("part", share)
	return own


## Donne la brume du moment ([param haze]) aux lignes voilées bâties sous [param place] ;
## `sobre` (0 à 1) en retire le bleu, qui virait au cobalt de nuit.
static func tune(specs: Array, place: Node, haze: Color) -> void:
	for spec: Dictionary in specs:
		for key in 4 if spec.has("voile") else 0:
			var batch := place.get_node_or_null("Salle/Dehors/%s_%d" % [spec.id, key]) as MultiMeshInstance3D
			if batch != null:
				(batch.material_override as ShaderMaterial).set_shader_parameter("brume",
					sober(haze, float(spec.get("sobre", 0.0))))


## [param haze] ramenée de la part [param share] vers le gris de même clarté.
static func sober(haze: Color, share: float) -> Color:
	var gray := haze.get_luminance()
	return haze.lerp(Color(gray, gray, gray), share)


## Pieds (x, y, z) et hauteur (w) des arbres d'une ligne, sans le moteur : les mêmes à chaque visite.
static func spots(spec: Dictionary, half: Vector2) -> Array[Vector4]:
	var out: Array[Vector4] = []
	for p: Array in spec.get("points", []):
		out.append(Vector4(p[0], p[1], p[2], p[4]))
	if not spec.has("couronne"):
		return out
	var crown: Dictionary = spec.couronne
	var rng := RandomNumberGenerator.new()
	rng.seed = int(crown.graine)
	var count := int(crown.nombre)
	for i in count:
		var heading := TAU * (i + rng.randf_range(-0.4, 0.4)) / count
		var away := rng.randf_range(crown.ecart[0], crown.ecart[1])
		var tall := rng.randf_range(crown.hauteur[0], crown.hauteur[1])
		if _open(rad_to_deg(heading), crown.get("vides", [])):
			continue
		var out_dir := Vector2(sin(heading), -cos(heading))
		# Bord du rectangle dans cette direction, puis `away` mètres plus loin.
		var edge := minf(half.x / maxf(absf(out_dir.x), 0.001), half.y / maxf(absf(out_dir.y), 0.001))
		var at := out_dir * (edge + away)
		out.append(Vector4(at.x, slope(crown.pente, away), at.y, tall))
	return out


## Pins semés sur le terrain d'un lieu tracé, hors du praticable.
static func sown(spec: Dictionary, layout: RoomLayout) -> Array[Vector4]:
	var out: Array[Vector4] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.graine) + 1
	var field := layout.field()
	for spot in field.scatter(Vector2(spec.ecart[0], spec.ecart[1]), float(spec.pas), int(spec.graine)):
		var at := Vector2(spot.x, spot.z)
		out.append(Vector4(at.x, field.sample(field.ground, at) - 0.1, at.y, rng.randf_range(spec.hauteur[0], spec.hauteur[1])))
	return out


## Hauteur du terrain à [param away] mètres du bord, d'après les paliers [param steps].
static func slope(steps: Array, away: float) -> float:
	for i in range(1, steps.size()):
		if away <= float(steps[i][0]):
			return lerpf(float(steps[i - 1][1]), float(steps[i][1]),
				inverse_lerp(float(steps[i - 1][0]), float(steps[i][0]), away))
	return float(steps[-1][1])


static func _open(heading: float, gaps: Array) -> bool:
	return gaps.any(func(gap: Array) -> bool:
		return absf(wrapf(heading - float(gap[0]), -180.0, 180.0)) < float(gap[1]))


static func _batch(title: String, mesh: Mesh, paint: Material, trees: Array, tall: float,
		seed_value: int) -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + hash(title)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = trees.size()
	for i in trees.size():
		var tree: Vector4 = trees[i]
		var ratio := tree.w / tall
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(rng.randf_range(0.9, 1.12), 1, 1) * ratio)
		multi.set_instance_transform(i, Transform3D(basis, Vector3(tree.x, tree.y, tree.z)))
	var node := MultiMeshInstance3D.new()
	node.name = title
	node.multimesh = multi
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
