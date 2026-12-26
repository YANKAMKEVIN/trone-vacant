class_name ModeledProp
extends RefCounted
## Objets d'un lieu modelés dans le moteur au lieu d'un fichier .glb : une ligne de `props` dont
## `model` est une description `data/decor/<objet>.json` (champ `genre` : `pin`, `mannequin`, `stele`).
## Même pose que les autres ([PropPlacer] : position, tour, `height`, collision) ; `forme` choisit
## une forme de la description, sinon la première ; la silhouette est tirée du nom de l'objet.
## Les maillages sont gardés : dix pins de la même silhouette partagent le même.

const KINDS: PackedStringArray = ["pin", "mannequin", "stele"]

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}


## Vrai si [param model] désigne une description et non un fichier de modèle.
static func describes(model: String) -> bool:
	return model.ends_with(".json")


## L'objet de la ligne [param prop], à sa taille de description, pied à l'origine ; null si inconnu.
static func create(prop: Dictionary) -> Node3D:
	var path := str(prop.model)
	var spec := DataFile.load_dict(path)
	if not str(spec.get("genre", "")) in KINDS:
		push_error("Objet modelé inconnu : %s" % path)
		return null
	var root := Node3D.new()
	var instance := MeshInstance3D.new()
	instance.name = str(spec.genre).capitalize()
	instance.mesh = mesh(path, spec, form_of(spec, prop), variant_of(spec, str(prop.get("id", ""))))
	instance.material_override = material(path, spec, Color(str(prop.get("tint", "ffffff"))))
	root.add_child(instance)
	return root


static func form_of(spec: Dictionary, prop: Dictionary) -> String:
	var forms: Dictionary = spec.get("formes", {"": {}})
	return str(prop.get("forme", forms.keys()[0]))


static func variant_of(spec: Dictionary, id: String) -> int:
	return absi(hash(id)) % maxi(1, int(spec.get("variantes", 1)))


static func mesh(path: String, spec: Dictionary, form: String, variant: int, light: bool = false) -> Mesh:
	var key := "%s|%s|%d|%s" % [path, form, variant, light]
	if not _meshes.has(key):
		match str(spec.genre):
			"pin":
				_meshes[key] = PineMesh.build(spec, form, variant, light)
			"stele":
				_meshes[key] = RuneStele.build(spec)
			_:
				_meshes[key] = RopeDummyMesh.build(spec, variant)
	return _meshes[key]


## Matière unique de l'objet ; null quand son maillage porte déjà les siennes (stèle).
static func material(path: String, spec: Dictionary, tint: Color = Color.WHITE) -> Material:
	if str(spec.genre) == "stele":
		return null
	# Le réglage « mouvements réduits » entre dans la clé : il se change en cours de partie.
	var key := "%s|%s|%s" % [path, tint.to_html(), Settings.values.switch("mouvements_reduits")]
	if not _materials.has(key):
		_materials[key] = PineMesh.material(spec, tint) if str(spec.genre) == "pin" \
			else RopeDummyMesh.material(spec, tint)
	return _materials[key]
