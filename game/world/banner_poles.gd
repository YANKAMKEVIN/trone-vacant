class_name BannerPoles
extends Node3D
## Plante les bannières levées d'un lieu ([CampBanners], section « bannieres ») : un mât de bois
## et une toile peinte qui ondule au vent ([WallHangings]). Les bannières se lisent à l'arrivée
## dans le lieu : une bannière gagnée paraît au prochain passage au camp.

const POLE_HEIGHT: float = 3.0
const POLE_RADIUS: float = 0.06
const CLOTH_SIZE: Vector2 = Vector2(0.9, 1.6)
const POLE_COLOR: Color = Color("5a4630")

## Identifiants des bannières plantées, dans l'ordre (pour les tests).
var planted: Array[String] = []


## Ajoute les bannières du lieu [param place] (rien si le lieu n'en a pas) ; rend le nœud ou null.
static func attach(place: Place) -> BannerPoles:
	var all: Array = place.layout.data.get("bannieres", [])
	if all.is_empty():
		return null
	var node := BannerPoles.new()
	node.name = "Bannieres"
	var raised := CampBanners.raised(all, place.state.flags, CampBanners.members_of(place.state))
	for banner in raised:
		node._plant(banner, place.layout)
	place.add_child(node)
	return node


func _plant(banner: Dictionary, layout: RoomLayout) -> void:
	var at: Array = banner.get("position", [0.0, 0.0])
	var x := float(at[0])
	var z := float(at[1])
	var y := layout.ground_y(x, z) if layout.trail != null else 0.0
	var root := Node3D.new()
	root.name = str(banner.get("id", "banniere"))
	root.position = Vector3(x, y, z)
	root.rotation.y = deg_to_rad(float(banner.get("yaw_deg", 0.0)))
	add_child(root)
	var pole := MeshInstance3D.new()
	pole.name = "Mat"
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = POLE_RADIUS
	cylinder.bottom_radius = POLE_RADIUS * 1.3
	cylinder.height = POLE_HEIGHT
	cylinder.radial_segments = 8
	pole.mesh = cylinder
	var wood := StandardMaterial3D.new()
	wood.albedo_color = POLE_COLOR
	wood.roughness = 0.95
	pole.material_override = wood
	pole.position.y = POLE_HEIGHT * 0.5
	root.add_child(pole)
	var cloth := WallHangings.place({"id": "Toile", "texture": str(banner.get("texture", "")),
		"position": [CLOTH_SIZE.x * 0.5 + POLE_RADIUS, POLE_HEIGHT - CLOTH_SIZE.y * 0.5 - 0.15, 0.0],
		"size": [CLOTH_SIZE.x, CLOTH_SIZE.y], "sway": 0.06})
	if cloth != null:
		root.add_child(cloth)
	planted.append(root.name)
