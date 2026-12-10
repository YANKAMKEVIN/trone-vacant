class_name FindSpots
extends Node3D
## Trouvailles d'un lieu ([Finds]) posées au sol : leur modèle (jarre, coffre), une lueur d'or qui
## flotte au-dessus tant qu'il y a quelque chose à prendre, et le bouton PRENDRE / OUVRIR. Prendre
## pose le drapeau (sauvegarde aussitôt), annonce la trouvaille et éteint la lueur.

## Lueur : rayon, hauteur au-dessus de l'objet et couleur (or de la bible) [D].
const GLINT_RADIUS: float = 0.07
const GLINT_LIFT: float = 0.35
const GLINT_COLOR: String = "e8c25a"

var place: Place
## Lueur de chaque trouvaille encore là, par identifiant.
var glints: Dictionary = {}


static func attach(target: Place) -> FindSpots:
	if (target.layout.data.get("trouvailles", []) as Array).is_empty():
		return null
	var spots := FindSpots.new()
	spots.name = "Trouvailles"
	spots.place = target
	target.add_child(spots)
	return spots


func _ready() -> void:
	var id := place.layout.id
	for find: Dictionary in place.layout.data.get("trouvailles", []):
		var at: Array = find.position
		var floor_y := place.layout.ground_y(float(at[0]), float(at[1]))
		var top := floor_y
		if find.has("modele"):
			var body := PropPlacer.place({"id": "Trouvaille_" + str(find.id), "model": str(find.modele),
				"position": [at[0], floor_y, at[1]], "yaw_deg": float(find.get("yaw_deg", 0.0)),
				"height": float(find.get("hauteur", 0.6)), "collider": "box", "collider_scale": 0.8})
			if body != null:
				add_child(body)
				top += float(find.get("hauteur", 0.6))
		var taken := bool(place.state.flags.get(Finds.flag(id, str(find.id)), false))
		if not taken:
			var glint := _glint()
			glint.position = Vector3(float(at[0]), top + GLINT_LIFT, float(at[1]))
			add_child(glint)
			glints[str(find.id)] = glint
		place.story.add_action("trouvaille_" + str(find.id), Vector2(float(at[0]), float(at[1])),
			float(find.get("rayon", 1.0)), str(find.get("verbe", Finds.DEFAULT_VERB)),
			take.bind(find))
		var last := place.story.triggers.back() as Dictionary
		last["si_action"] = func() -> bool: return _open(find)


func _open(find: Dictionary) -> bool:
	return Finds.available(place.layout.id, {"trouvailles": [find]}, place.state.flags).size() == 1


## Kamé prend [param find] (bouton contextuel, ou le bot).
func take(find: Dictionary) -> void:
	if not _open(find):
		return
	var message := Finds.take(place.layout.id, find, place.state)
	var flag := Finds.flag(place.layout.id, str(find.id))
	var done := bool(place.state.flags.get(flag, false))
	place.story.banner.notify(message, "progres" if done else "info")
	if done:
		UiStyle.vibrate("toucher")
		if glints.has(str(find.id)):
			(glints[str(find.id)] as Node3D).queue_free()
			glints.erase(str(find.id))
		place.flag_set.emit(flag)


func _glint() -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = GLINT_RADIUS
	sphere.height = GLINT_RADIUS * 2.0
	sphere.radial_segments = 8
	sphere.rings = 4
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(GLINT_COLOR)
	material.emission_enabled = true
	material.emission = Color(GLINT_COLOR)
	material.emission_energy_multiplier = 2.5
	var mesh := MeshInstance3D.new()
	mesh.name = "Lueur"
	mesh.mesh = sphere
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh


func _process(delta: float) -> void:
	for glint: Node3D in glints.values():
		glint.position.y += sin(Time.get_ticks_msec() / 400.0) * 0.12 * delta
