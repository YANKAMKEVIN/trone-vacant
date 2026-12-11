class_name BakedLight
extends RefCounted
## Lumière indirecte précalculée d'un lieu (LightmapGI) : la lumière des torches qui rebondit
## sur le sol et les murs, l'ombre douce des colonnes, les coins sombres. Elle est cuite une
## fois par tools/cuire_lumiere.sh (section `lumiere_cuite` du lieu) et lue ici comme une
## texture : presque rien à calculer en jeu. Les lumières restent vivantes (vacillement,
## ombres) ; seule leur part indirecte est cuite. Détail : docs/tech/lumiere.md.
##
## L'architecture construite par le code (sol, murs, marches, tapis) reçoit la carte de
## lumière. Les objets peints et les personnages gardent la lumière ambiante du lieu et les
## lumières vivantes, comme avant : les sondes de la cuisson les assombrissaient trop (essai du
## 11 décembre, colonne de l'entrée presque noire) [D].

## Nom du nœud LightmapGI, frère de la salle : les chemins cuits partent de lui.
const NODE_NAME: String = "LumiereCuite"


## Fichier de lumière cuite du lieu (section `lumiere_cuite.fichier`), "" sans cuisson.
static func file_of(layout: RoomLayout) -> String:
	return str(layout.data.get("lumiere_cuite", {}).get("fichier", ""))


## Lueur de fond que le lieu a en jeu, que le remplissage de la cuisson doit rendre : celle du
## climat quand le lieu prend son ciel du climat (salle couverte d'un climat de plein air), sinon
## l'ambiance du lieu. `remplissage.couleur` l'impose. Rend [couleur, énergie].
static func fill_light(layout: RoomLayout) -> Array:
	var fill: Dictionary = layout.data.get("lumiere_cuite", {}).get("remplissage", {})
	var ambient: Dictionary = layout.data.get("ambient", {})
	var color := Color(str(ambient.get("color", "33434d")))
	var energy := float(ambient.get("energy", 1.0))
	var conditions := PlaceClimate.conditions(ClimateCatalog.shared(), layout.data.get("climat", {}))
	if not conditions.is_empty() and not bool(conditions.interieur):
		color = SkyProfile.build(conditions, "haut").get("ambiance", color)
		energy = 1.0
	if fill.has("couleur"):
		color = Color(str(fill.couleur))
	return [color, energy * float(fill.get("force", 1.5))]


## Prépare la salle construite sous [param place] pour la lumière cuite : noms stables (les
## chemins cuits doivent retrouver chaque volume) et rôle de chaque maillage. Les volumes
## construits (PrimitiveMesh) reçoivent la carte (UV2) ; le reste ne prend rien de la cuisson.
## [param bake] : pendant la cuisson, les objets peints comptent aussi (ils font de l'ombre).
static func prepare(place: Node3D, bake: bool = false) -> void:
	for child in place.get_children():
		_stable_names(child)
	for node in place.find_children("*", "GeometryInstance3D", true, false):
		var geometry := node as GeometryInstance3D
		var mesh := geometry as MeshInstance3D
		if mesh != null and mesh.mesh is PrimitiveMesh and _in_room(place, mesh):
			(mesh.mesh as PrimitiveMesh).add_uv2 = true
			geometry.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		elif bake and mesh != null and mesh.mesh is ArrayMesh and _in_room(place, mesh):
			geometry.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		else:
			# Objets peints (en jeu), flammes, rayons de lune : lumière ambiante du lieu.
			geometry.gi_mode = GeometryInstance3D.GI_MODE_DISABLED


## Pose la lumière cuite du lieu sous [param place] (après la salle et ses lumières) ; rend
## le nœud, ou null si le lieu n'a pas de cuisson (ou si son fichier manque).
static func attach(layout: RoomLayout, place: Node3D) -> LightmapGI:
	var path := file_of(layout)
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var data := load(path) as LightmapGIData
	if data == null:
		return null
	prepare(place)
	var gi := LightmapGI.new()
	gi.name = NODE_NAME
	gi.light_data = data
	place.add_child(gi)
	return gi


## Un maillage de la salle (sous le nœud « Salle ») ; les lumières et effets n'en sont pas.
static func _in_room(place: Node3D, node: Node) -> bool:
	var room := place.get_node_or_null("Salle")
	return room != null and room.is_ancestor_of(node)


## Les nœuds sans nom donné reçoivent un nom tiré de leur rang : le même à la cuisson et en jeu.
static func _stable_names(node: Node) -> void:
	var index := 0
	for child in node.get_children():
		if str(child.name).begins_with("@"):
			child.name = "%s%d" % [child.get_class(), index]
		index += 1
		_stable_names(child)
