class_name KitWind
extends RefCounted
## Pièces de la science du vent (Hautes Savanes), modelées dans Blender (`tools/blender/savanes.py`,
## exportées par `jeu_savanes.py`) et posées avec les autres `batisses` ([KitBuildings]).
##
## - `case_fleur` : case de terre dont le toit s'ouvre autour d'un cristal ;
## - `grenier_vent` : grenier porté par le vent au-dessus de son socle ;
## - `tour_voiles` : tour à trois étages de voiles, repère visible de loin ;
## - `lampe_vent` : lampe de chemin au cristal suspendu ;
## - `porte_vent`, `enceinte_vent` (un quart de cercle), `etal_grains`, `etal_tissus`, `puits_vent` ;
## - `pont_vent` : pont de 23 m, le dessus du tablier à la hauteur donnée (champ `absolu`) ;
## - `grand_grenier` : citadelle de 42 × 38 m et son enceinte ;
## - hors des murs (`tools/blender/brousse.py`) : `acacia` (trois formes), `baobab`, `bouche_caves`, `tour_guet`, `tente`, `pierre_rois`,
##   `four_vent`, `chaos_roche`.
##
## `taille` = [largeur, profondeur, hauteur] : seule la largeur compte, la pièce garde ses
## proportions. Les nœuds mobiles vivent par [WindMotion].

const TYPES: PackedStringArray = ["case_fleur", "grenier_vent", "tour_voiles", "lampe_vent", "porte_vent",
	"enceinte_vent", "etal_grains", "etal_tissus", "puits_vent", "pont_vent", "grand_grenier",
	"acacia", "acacia_b", "acacia_c", "baobab", "tour_guet", "tente", "pierre_rois", "four_vent", "chaos_roche",
	"bouche_caves", "case_jumelle", "maison_terrasse", "longue_maison", "atelier_vent", "sechoir", "charrette",
	"jarres", "banc_conseil", "arbre_palabre", "toit_vent"]
## Maisons : une porte éclairée le soir ([VillageGlow]).
const HOUSES: PackedStringArray = ["case_fleur", "case_jumelle", "maison_terrasse", "longue_maison"]
## Objets sans ombre de contact ni cailloux au pied ([FootingDetail]).
const LIGHT: PackedStringArray = ["lampe_vent", "porte_vent", "enceinte_vent", "pont_vent", "grand_grenier",
	"acacia", "acacia_b", "acacia_c", "baobab", "bouche_caves", "sechoir", "charrette", "banc_conseil", "arbre_palabre", "toit_vent"]
## Trop minces pour une ombre utile : celle peinte dans le sol suffit.
const NO_SHADOW: PackedStringArray = ["lampe_vent", "jarres", "banc_conseil"]
## Repères : leurs parties mobiles se voient et bougent de loin (m) [D].
const LANDMARKS := {"tour_voiles": 60.0, "grand_grenier": 160.0}
const DIR: String = "res://assets/decor/savanes/%s.glb"
const SHADER: Shader = preload("res://game/world/wind_kit.gdshader")
const GRAIN: String = "res://assets/decor/chapitre1/textures/monts_terre.jpg"
## Largeur au sol de chaque pièce telle que modelée (m) et sa collision : un cylindre (rayon, hauteur), des
## boîtes [x, y du bas, z, largeur, hauteur, profondeur], ou les deux ; rien si le lieu s'en charge.
## `ramure` [rayon, bas, hauteur] : branches basses que la caméra contourne ([CameraCanopy]).
const SHAPES := {
	"case_fleur": {"largeur": 5.5, "rayon": 2.75, "hauteur": 2.8},
	"grenier_vent": {"largeur": 3.0, "rayon": 1.5, "hauteur": 2.4},
	"tour_voiles": {"largeur": 3.0, "rayon": 1.4, "hauteur": 6.0},
	"lampe_vent": {"largeur": 0.3, "rayon": 0.14, "hauteur": 1.5},
	"porte_vent": {"largeur": 10.0, "boites": [[-3.75, 0, 0, 2.3, 5, 2.1], [3.75, 0, 0, 2.3, 5, 2.1]]},
	"enceinte_vent": {"largeur": 83.0},
	"etal_grains": {"largeur": 3.9, "boites": [[0, 0, 0.35, 3.7, 1.1, 1.6]]},
	"etal_tissus": {"largeur": 3.9, "boites": [[0, 0, 0.35, 3.7, 1.1, 1.6]]},
	"puits_vent": {"largeur": 2.6, "rayon": 1.5, "hauteur": 1.4},
	"pont_vent": {"largeur": 23.0, "boites": [[0, -0.4, 0, 23, 0.4, 3.6],
		[0, 0, 1.85, 19.4, 1.0, 0.15], [0, 0, -1.85, 19.4, 1.0, 0.15], [-11.2, -1, 2.25, 1.2, 2, 1.0],
		[-11.2, -1, -2.25, 1.2, 2, 1.0], [11.2, -1, 2.25, 1.2, 2, 1.0], [11.2, -1, -2.25, 1.2, 2, 1.0]]},
	"acacia": {"largeur": 7.0, "rayon": 0.45, "hauteur": 3.0, "ramure": [1.3, 2.6, 2.2]},
	"acacia_b": {"largeur": 7.0, "rayon": 0.5, "hauteur": 3.0, "ramure": [2.5, 1.4, 3.0, 1.0, 0.9, 0.5]},
	"acacia_c": {"largeur": 7.0, "rayon": 0.4, "hauteur": 3.0},
	"baobab": {"largeur": 4.2, "rayon": 2.0, "hauteur": 6.0},
	"bouche_caves": {"largeur": 5.0, "boites": [[-1.75, 0, 0, 1.4, 3, 2.4], [1.75, 0, 0, 1.4, 3, 2.4],
		[0, 0, -0.6, 2.4, 3, 0.4]]},
	"case_jumelle": {"largeur": 6.8, "cylindres": [[-1.15, 0, 2.1, 2.8], [2.15, 0.55, 1.55, 2.4]], "boites": [[0.75, 0, -0.35, 1.5, 1.8, 1.24]]},
	"maison_terrasse": {"largeur": 5.0, "boites": [[0, 0, 0, 4.9, 4.7, 4.3], [2.75, 0, 0.3, 0.8, 2.6, 3.3]]},
	"longue_maison": {"largeur": 7.2, "boites": [[0, 0, 0, 5.4, 2.6, 3.4], [0, 0, 0, 6.9, 2.6, 2.0], [0, 0, 2.1, 5.6, 0.5, 0.5]]},
	"atelier_vent": {"largeur": 4.4, "boites": [[0, 0, 0.1, 1.8, 1.6, 1.6]]},
	"sechoir": {"largeur": 4.2, "boites": [[0, 0, 0, 3.9, 2.0, 0.5]]},
	"charrette": {"largeur": 1.7, "boites": [[0, 0, 0.1, 1.7, 1.4, 2.0]]},
	"jarres": {"largeur": 2.6, "boites": [[-0.1, 0, 0, 2.4, 0.9, 1.0]]},
	"banc_conseil": {"largeur": 8.1, "boites": [[0, 0, 3.6, 4.4, 0.5, 0.8], [0, 0, -3.6, 4.4, 0.5, 0.8], [-2.8, 0, 2.3, 1.2, 0.5, 1.6],
		[2.8, 0, 2.3, 1.2, 0.5, 1.6], [-2.8, 0, -2.3, 1.2, 0.5, 1.6], [2.8, 0, -2.3, 1.2, 0.5, 1.6]]},
	"arbre_palabre": {"largeur": 12.0, "rayon": 1.7, "hauteur": 6.0},
	"toit_vent": {"largeur": 24.0, "boites": [[0, 0, -11.6, 22, 1.2, 0.5], [-7.5, 0, 11.6, 8.6, 1.2, 0.5], [7.5, 0, 11.6, 8.6, 1.2, 0.5],
		[-11.6, 0, 0, 0.5, 1.2, 22], [11.6, 0, 0, 0.5, 1.2, 22], [0, 0, -8.6, 12.5, 3, 4.6]]},
	"tour_guet": {"largeur": 3.8, "rayon": 1.75, "hauteur": 9.0},
	"tente": {"largeur": 3.4, "boites": [[0, 0, 0, 2.6, 1.7, 3.6]]},
	"pierre_rois": {"largeur": 1.9, "rayon": 0.9, "hauteur": 4.0},
	"four_vent": {"largeur": 2.8, "rayon": 1.5, "hauteur": 2.0},
	"chaos_roche": {"largeur": 5.0, "rayon": 1.9, "hauteur": 2.2},
	"grand_grenier": {"largeur": 42.0, "boites": [[0, 0, -19, 42.5, 7, 1.9], [-20.5, 0, 0, 1.9, 7, 38],
		[20.5, 0, 0, 1.9, 7, 38], [-12.85, 0, 19, 15.3, 7, 1.9], [12.85, 0, 19, 15.3, 7, 1.9],
		[-5.2, 0, 19, 2.6, 7, 2.6], [5.2, 0, 19, 2.6, 7, 2.6]],
		"cylindres": [[0, -5, 7.4, 20], [-11.8, -9.5, 3.4, 12], [11.8, -9.5, 3.4, 13]]},
}

## Au-delà, les anneaux et les lampes ne font plus qu'un point à l'écran : on ne les dessine pas (m) [D].
const DETAIL_REACH: float = 75.0

## Distance où une pièce passe à sa version lointaine (m) [D].
const FAR_REACH := {"autres": 40.0, "lampe_vent": 16.0, "jarres": 28.0, "charrette": 28.0, "sechoir": 28.0, "grand_grenier": 95.0, "enceinte_vent": 60.0}
## Part de ces distances sous le niveau haut (S21 : ses modèles proches sont déjà simples) [D].
const FAR_SHARE_LIGHT: float = 0.65

static var _material: ShaderMaterial
## Énergie en cours (0 à 1) : elle règle aussi l'allure des anneaux ([WindMotion]).
static var energy: float = 1.0


static func build(body: StaticBody3D, kind: String, size: Vector3, m: Dictionary) -> void:
	var shape := shape_of(kind)
	var ratio := size.x / float(shape.largeur)
	var model := (load(model_path(kind)) as PackedScene).instantiate() as Node3D
	model.name = "Piece"
	model.scale = Vector3.ONE * ratio
	body.add_child(model)
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var straw := str(mesh.name).ends_with("paille")
		if str(mesh.get_parent().name).begins_with("tourne_"):
			mesh.add_to_group(TrailDressing.DENSE_GROUP)
			if not LANDMARKS.has(kind) and RegionKits.reach(kind, "LANDMARKS", 0.0) <= 0.0:
				mesh.visibility_range_end = DETAIL_REACH
		if kind.begins_with("lampe_"):
			mesh.visibility_range_end = DETAIL_REACH
		mesh.material_override = straw_material(m.chaume) if straw else material()
		if kind == "toit_vent":
			mesh.set_instance_shader_parameter("patine_sol", 0.55)
			mesh.set_instance_shader_parameter("reflet_local", 0.55)
			mesh.set_instance_shader_parameter("eclat_local", 0.65)
		if kind == "charrette":
			mesh.set_instance_shader_parameter("teinte_mate", Color("e4cda6"))
	var kit := RegionKits.of(kind)
	if kit == null or kit.MOVES:
		var motion := WindMotion.new()
		motion.name = "Vent"
		motion.reach = float(LANDMARKS.get(kind, RegionKits.reach(kind, "LANDMARKS", WindMotion.REACH)))
		motion.setup(model, hash(body.name))
		body.add_child(motion)
		if kind == "puits_vent":
			WellFlow.attach(model, motion)
	if kind.begins_with("lampe_"):
		body.add_to_group(TrailDressing.DENSE_GROUP)
	_colliders(body, shape, ratio)


static func _colliders(body: StaticBody3D, shape: Dictionary, ratio: float) -> void:
	var rounds: Array = shape.get("cylindres", [])
	if shape.has("rayon"):
		rounds = [[0, 0, shape.rayon, shape.hauteur]]
	for c: Array in rounds:
		var cylinder := CylinderShape3D.new()
		cylinder.radius = float(c[2]) * ratio
		cylinder.height = absf(float(c[3])) * ratio
		_solid(body, cylinder, Vector3(c[0], float(c[3]) / 2.0, c[1]) * ratio)
	for b: Array in shape.get("boites", []):
		var box := BoxShape3D.new()
		box.size = Vector3(b[3], b[4], b[5]) * ratio
		_solid(body, box, Vector3(b[0], float(b[1]) + float(b[4]) / 2.0, b[2]) * ratio)
	if shape.has("ramure"):
		CameraCanopy.attach(body, shape.ramure, ratio)


static func _solid(body: StaticBody3D, shape: Shape3D, at: Vector3) -> void:
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = at
	body.add_child(collider)


## (Un cylindre de hauteur négative descend sous l'origine : le dessous d'une terrasse.)
## Version détaillée au niveau haut, comme les personnages ([ModelVariants]).
static func model_path(kind: String) -> String:
	return ModelVariants.pick(file(kind), _model_detail())


## En cuisson, l’autoload Graphics reste une instance de remplacement sans méthodes actives.
static func _model_detail() -> String:
	return ModelVariants.LIGHT if Engine.is_editor_hint() else Graphics.model_detail()


## Fichier d'une pièce, dans le dossier de sa région ; [param suffix] : « _loin », « _haut ».
static func file(kind: String, suffix: String = "") -> String:
	var kit := RegionKits.of(kind)
	return (str(kit.DIR) if kit != null else DIR) % (kind + suffix)


## Vrai si [param kind] est une pièce modelée posée comme une bâtisse.
static func builds(kind: String) -> bool:
	return kind in TYPES or RegionKits.builds(kind)


static func shape_of(kind: String) -> Dictionary:
	return SHAPES[kind] if SHAPES.has(kind) else RegionKits.of(kind).SHAPES[kind]


static func is_light(kind: String) -> bool:
	return kind in LIGHT or RegionKits.listed(kind, "LIGHT")


## Matière partagée par toutes les pièces : un seul réglage d'énergie pour tout le lieu.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_material.set_shader_parameter("grain", load(GRAIN))
	return _material


## Chaume du lieu, vu des deux côtés (les pétales du toit n'ont pas d'épaisseur au niveau moyen) et
## projeté comme sur les autres toits.
static func straw_material(thatch: StandardMaterial3D) -> StandardMaterial3D:
	if thatch.has_meta("vent"):
		return thatch.get_meta("vent")
	var straw := thatch.duplicate() as StandardMaterial3D
	straw.cull_mode = BaseMaterial3D.CULL_DISABLED
	thatch.set_meta("vent", straw)
	return straw


## Dans une région, remplace chaque pièce par sa version `_loin` (un seul maillage, immobile) au-delà de
## [constant FAR_REACH] : le détail reste entier de près et ne coûte rien à 200 m.
static func add_far(houses: Node3D) -> void:
	var share := 1.0 if _model_detail() == ModelVariants.HIGH else FAR_SHARE_LIGHT
	for body in houses.get_children():
		var kind := str(body.get_meta("kind", ""))
		if not builds(kind):
			continue
		var reach := float(FAR_REACH.get(kind, RegionKits.reach(kind, "FAR_REACH", FAR_REACH.autres))) * share
		for node in body.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			if mesh.visibility_range_end <= 0.0 or mesh.visibility_range_end > reach:
				mesh.visibility_range_end = reach
		thrifty_shadows(body, 0 if kind in NO_SHADOW or RegionKits.listed(kind, "NO_SHADOW") else 2)
		var model := (load(file(kind, "_loin")) as PackedScene).instantiate() as Node3D
		model.name = "Loin"
		model.scale = (body.get_node("Piece") as Node3D).scale
		body.add_child(model)
		for node in model.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			mesh.material_override = material()
			mesh.visibility_range_begin = reach
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Seules les [param keep] plus grandes parties de [param piece] portent une ombre : un anneau ou un cristal
## coûte sinon un dessin de plus pour une ombre qu'on ne voit pas.
static func thrifty_shadows(piece: Node, keep: int) -> void:
	var parts: Array[MeshInstance3D] = []
	for node in piece.find_children("*", "MeshInstance3D", true, false):
		if (node as MeshInstance3D).mesh != null:
			parts.append(node as MeshInstance3D)
	parts.sort_custom(func(a: MeshInstance3D, b: MeshInstance3D) -> bool:
		return a.get_aabb().size.length_squared() > b.get_aabb().size.length_squared())
	for part in parts.slice(keep):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Accorde les reflets du laiton au ciel du moment ([SkyProfile]).
static func set_sky(profile: Dictionary) -> void:
	var m := material()
	m.set_shader_parameter("ciel_haut", profile.ciel_haut)
	m.set_shader_parameter("horizon", profile.ciel_bas)
	m.set_shader_parameter("sol", (profile.sol as Color).lerp(Color("4a2a1c"), 0.5))
	m.set_shader_parameter("astre", SkyPaint.star_direction(profile.soleil_rotation))
	m.set_shader_parameter("astre_couleur", profile.soleil_couleur)
	m.set_shader_parameter("reflet", 0.18 if profile.moment == "nuit" else 0.55)


## Énergie de la province : 1 = vivante, 0 = éteinte.
static func set_energy(value: float) -> void:
	energy = clampf(value, 0.0, 1.0)
	material().set_shader_parameter("energie", energy)


## Vrai : les feux et les lampes ne dépendent pas de l'énergie de la province, seule la sève (forêt).
static func set_free_flames(on: bool) -> void:
	material().set_shader_parameter("feux_libres", 1.0 if on else 0.0)


## Hors de la vague de réveil, les machines gardent [param value].
static func set_rest(value: float) -> void:
	material().set_shader_parameter("energie_repos", clampf(value, 0.0, 1.0))


## Vague de lumière : au-delà de [param radius] mètres de [param centre], l'énergie reste au repos.
static func set_wave(centre: Vector3, radius: float) -> void:
	material().set_shader_parameter("vague_centre", centre)
	material().set_shader_parameter("vague_rayon", radius)


## Tout est allumé, sans vague (à l'entrée et à la sortie d'un lieu : la matière est partagée).
static func reset_energy() -> void:
	set_free_flames(false)
	set_energy(1.0)
	set_wave(Vector3.ZERO, 100000.0)
