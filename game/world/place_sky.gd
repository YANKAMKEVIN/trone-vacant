class_name PlaceSky
extends Node
## Ciel peint d'un lieu à ciel ouvert SANS climat (jardins, forêt du prologue) : la même peinture
## et le même shader que [ClimateSky], accordés aux couleurs `haut` et `horizon` du `ciel` du lieu.
##
## Section `ciel.peint` : {`region`, `moment`} choisissent la peinture ([SkyPaint]) ; `astre_deg`
## [hauteur, cap] place la lune (cap 0 : au nord, −z ; positif : vers l'est), à côté de la lumière
## `moon` du lieu, qui peut tomber de plus haut ; `astre_rayon` (radians), `astre_eclat` et `halo`
## remplacent la lune commune ; `etoiles` : de combien de pixels de la peinture chaque étoile maigrit ; `energie`, `brouillard` (part du brouillard sur le
## ciel). Sans cette section, le dégradé du lieu reste.

var _time: float = 0.0


## Remplace le dégradé de [param world] par la peinture du lieu ; faux s'il n'en a pas.
static func paint(world: WorldEnvironment, data: Dictionary) -> bool:
	var sky: Dictionary = data.get("ciel", {})
	var wanted: Dictionary = sky.get("peint", {})
	if wanted.is_empty():
		return false
	var look := SkyPaint.build(wanted, profile(data), Graphics.tier)
	if look.image.is_empty() or not ResourceLoader.exists(look.image):
		return false
	var material := ShaderMaterial.new()
	material.shader = ClimateSky.PAINTED_SKY
	material.set_shader_parameter("peinture", load(look.image))
	material.set_shader_parameter("a_peinture", true)
	for key: String in ["peint_haut", "peint_bas", "haut", "horizon", "sol", "accord", "tours",
			"bande", "derive", "derive_proche", "proche", "energie", "nuit", "astre_couleur",
			"halo", "lune_rayon"]:
		material.set_shader_parameter(key, look[key])
	for pair: Array in [["astre_rayon", "lune_rayon"], ["astre_eclat", "lune_eclat"], ["halo", "halo"], ["etoiles", "etoiles"]]:
		if wanted.has(pair[0]):
			material.set_shader_parameter(pair[1], float(wanted[pair[0]]))
	material.set_shader_parameter("astre_direction", star(wanted.get("astre_deg", [35.0, 0.0])))
	if not look.lune.is_empty() and ResourceLoader.exists(look.lune):
		material.set_shader_parameter("lune", load(look.lune))
		material.set_shader_parameter("a_lune", true)
	world.environment.sky.sky_material = material
	world.environment.fog_sky_affect = float(wanted.get("brouillard", 0.1))
	var clock := PlaceSky.new()
	clock.name = "DeriveDuCiel"
	world.add_child(clock)
	return true


## Direction vers l'astre à [param at] = [hauteur, cap] en degrés.
static func star(at: Array) -> Vector3:
	var up := deg_to_rad(float(at[0]))
	var heading := deg_to_rad(float(at[1]))
	return Vector3(sin(heading) * cos(up), sin(up), -cos(heading) * cos(up))


## Couleurs du lieu au format que lit [SkyPaint].
static func profile(data: Dictionary) -> Dictionary:
	var sky: Dictionary = data.get("ciel", {})
	var wanted: Dictionary = sky.get("peint", {})
	return {"moment": str(wanted.get("moment", "nuit")),
		"ciel_haut": Color(str(sky.get("haut", "0b1530"))),
		"ciel_bas": Color(str(sky.get("horizon", "2a3a5a"))),
		"sol": Color(str(sky.get("sol", "0a0d10"))),
		"ciel_energie": float(wanted.get("energie", 1.0)),
		"soleil_couleur": Color(str(data.get("moon", {}).get("color", "9db8ff")))}


## Les nuages dérivent, comme en plein air ([constant ClimateSky.TIME_PARAM]).
func _process(delta: float) -> void:
	_time += delta
	RenderingServer.global_shader_parameter_set(ClimateSky.TIME_PARAM, _time)
