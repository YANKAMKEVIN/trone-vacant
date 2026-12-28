class_name BodyLighter
extends RefCounted
## Allège les corps au niveau bas (`modeles: bas`) sans fichier de plus : chaque maillage d'un personnage prend pour
## géométrie entière un des niveaux de détail que Godot a calculés à l'import. Sommets, UV, poids d'os, matières et noms
## restent ceux du modèle ; seule la liste des triangles raccourcit. Réglages : `data/graphics/allegement.json`.

const PATH: String = "res://data/graphics/allegement.json"
const BODY: String = "corps"

static var _data: Dictionary = {}
## Maillages déjà allégés, gardés seulement tant qu'un corps les porte : {maillage d'origine: WeakRef}.
static var _light: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Allège les maillages sous [param model] (fichier [param path]) si le niveau en cours le demande.
static func apply(model: Node3D, path: String) -> void:
	if not wanted() or path in data().get("intouchables", []):
		return
	for node: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if node.mesh is ArrayMesh:
			node.mesh = lighten(node.mesh, rule(str(node.name)))


## Vrai au niveau de graphismes qui charge les versions les plus légères.
static func wanted() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var graphics: Node = tree.root.get_node_or_null("Graphics") if tree != null else null
	return graphics != null and str(graphics.call("model_detail")) == ModelVariants.LOW


## Tolérance d'un maillage d'après son nom (« Visage », « Coiffure », « Coiffure2 »… ; sinon le corps).
static func rule(mesh_name: String) -> Dictionary:
	var rules: Dictionary = data().get("corps", {})
	for key: String in rules:
		if mesh_name.to_lower().begins_with(key.to_lower()):
			return rules[key]
	return rules.get(BODY, {})


## Copie de [param source] avec moins de triangles, ou [param source] lui-même si aucun niveau de détail ne convient.
static func lighten(source: ArrayMesh, limits: Dictionary) -> ArrayMesh:
	var key := "%d/%s" % [source.get_instance_id(), limits]
	var known: WeakRef = _light.get(key)
	if known != null and known.get_ref() != null:
		return known.get_ref()
	var surfaces: Array = source.get("_surfaces")
	var changed := false
	for surface: Dictionary in surfaces:
		changed = _shorten(surface, limits) or changed
	if not changed:
		return source
	var out := ArrayMesh.new()
	out.resource_name = source.resource_name
	out.set("_surfaces", surfaces)
	out.custom_aabb = source.custom_aabb
	# L'identifiant d'un maillage libéré peut resservir : l'origine vit aussi longtemps que sa copie.
	out.set_meta("origine", source)
	_light[key] = weakref(out)
	return out


## Rang du niveau de détail à garder dans [param lods] ([écart, indices, …] du plus fin au plus grossier) : le plus léger
## qui respecte l'écart et le plancher de triangles ; -1 : aucun.
static func choose(lods: Array, bytes_per_index: int, limits: Dictionary) -> int:
	var best := -1
	for i in lods.size() / 2:
		var triangles := (lods[2 * i + 1] as PackedByteArray).size() / bytes_per_index / 3
		if float(lods[2 * i]) <= float(limits.get("ecart_m", 0.0)) and triangles >= int(limits.get("plancher", 0)):
			best = i
	return best


static func _shorten(surface: Dictionary, limits: Dictionary) -> bool:
	var lods: Array = surface.get("lods", [])
	var width := 2 if int(surface.vertex_count) <= 65536 else 4
	var rank := choose(lods, width, limits)
	if rank < 0:
		return false
	var indices: PackedByteArray = lods[2 * rank + 1]
	surface.index_data = indices
	surface.index_count = indices.size() / width
	surface.lods = lods.slice(2 * rank + 2)
	return true
