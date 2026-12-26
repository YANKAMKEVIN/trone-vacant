class_name ClimateSky
extends Node3D
## Ciel, soleil (ou lune), brouillard et météo d'un lieu en plein air, d'après ses conditions
## ([ClimateResolver]) et le niveau de graphismes ([SkyProfile]). Remplace l'ambiance d'une
## salle ([RoomLighting]) quand le lieu a un climat et n'est pas un intérieur.
##
## Rendu mobile : ciel peint par région et par moment ([SkyPaint], `painted_sky.gdshader`), dont
## les nuages dérivent (dégradé du moment s'il n'y a pas de peinture), brouillard de profondeur et de hauteur (le
## rendu mobile n'a pas de brouillard volumétrique), nappes et particules légères. Un changement
## de niveau (Réglages) refait la météo et l'ombre du soleil sans recharger le lieu.

## Part de la distance d'ombre donnée à la carte fine : 12 m, le héros et ce qui l'entoure. À 4 m
## (défaut), la caméra ne voyait que la carte large et les ombres rasantes sortaient en dents de scie [D].
const SHADOW_NEAR: float = 0.3
const SHADOW_BLUR: float = 1.8
## Lueur d'un éclair quand le joueur a choisi « mouvements réduits » [D].
const REDUCED_FLASH: float = 0.25
const PAINTED_SKY: Shader = preload("res://game/world/painted_sky.gdshader")
## Paramètre global du shader de ciel : le temps qui fait dériver les nuages.
const TIME_PARAM: StringName = &"ciel_temps"

var conditions: Dictionary = {}
var profile: Dictionary = {}
var tier: String = ""
## Ce que suit la météo (le joueur).
var target: Node3D
var sun: DirectionalLight3D
var world: WorldEnvironment
var weather: ClimateWeather
var _flash_light: DirectionalLight3D
var _flashes: Array[Dictionary] = []
var _time: float = 0.0
## Matériau du ciel peint ; null avec le dégradé seul.
var sky_material: ShaderMaterial


static func create(conditions_: Dictionary, tier_: String) -> ClimateSky:
	var sky := ClimateSky.new()
	sky.name = "Climat"
	sky.conditions = conditions_
	sky.tier = tier_
	sky.profile = SkyProfile.build(conditions_, tier_)
	sky._build()
	return sky


func _ready() -> void:
	if not Graphics.tier_changed.is_connected(set_tier):
		Graphics.tier_changed.connect(set_tier)


## Nouveau niveau de graphismes : météo et ombre refaites, ciel et lumière inchangés.
func set_tier(id: String) -> void:
	if id == tier or id.is_empty():
		return
	tier = id
	profile = SkyProfile.build(conditions, tier)
	sun.shadow_enabled = profile.soleil_ombre
	if sky_material != null:
		sky_material.set_shader_parameter("proche", SkyPaint.build(conditions, profile, tier).proche)
	_apply_fog(world.environment)
	if weather != null:
		remove_child(weather)
		weather.queue_free()
	_build_weather()


func _process(delta: float) -> void:
	_time += delta
	if sky_material != null:
		RenderingServer.global_shader_parameter_set(TIME_PARAM, _time)
	if _flashes.is_empty():
		return
	var strength := 0.0
	var color := Color.WHITE
	for flash in _flashes:
		var f := SkyProfile.flash(_time, float(flash.periode), float(flash.duree))
		if f * float(flash.energie) > strength:
			strength = f * float(flash.energie)
			color = Color(String(flash.couleur))
	if Settings.values.switch("mouvements_reduits"):
		strength *= REDUCED_FLASH
	_flash_light.light_energy = strength
	_flash_light.light_color = color
	_flash_light.visible = strength > 0.0


func _build() -> void:
	sun = DirectionalLight3D.new()
	sun.name = "Soleil" if profile.moment != "nuit" else "Lune"
	sun.light_color = profile.soleil_couleur
	sun.light_energy = profile.soleil_energie
	sun.rotation_degrees = profile.soleil_rotation
	sun.shadow_enabled = profile.soleil_ombre
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 40.0
	sun.directional_shadow_split_1 = SHADOW_NEAR
	sun.shadow_blur = SHADOW_BLUR
	sun.shadow_opacity = profile.ombre_opacite
	add_child(sun)
	if not (profile.contre_jour as Dictionary).is_empty():
		# Le ciel d'en face éclaire doucement l'ombre : sans lui, un volume à contre-jour est plat.
		var opposite := DirectionalLight3D.new()
		opposite.name = "ContreJour"
		opposite.light_color = Color(str(profile.contre_jour.couleur))
		opposite.light_energy = float(profile.contre_jour.energie)
		opposite.light_specular = 0.0
		opposite.shadow_enabled = false
		opposite.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		opposite.rotation_degrees = Vector3(-52.0, profile.soleil_rotation.y + 165.0, 0.0)
		add_child(opposite)
	world = WorldEnvironment.new()
	world.name = "Ambiance"
	world.environment = _environment()
	add_child(world)
	_build_weather()


func _build_weather() -> void:
	var effects: Array[Dictionary] = profile.effets
	weather = ClimateWeather.create(effects, profile.brouillard_couleur, profile.nappes_distance_min)
	weather.target = target
	add_child(weather)
	_flashes.clear()
	for effect in effects:
		if String(effect.get("famille")) == "eclairs":
			_flashes.append(effect)
	if _flash_light == null:
		# Lueur d'éclair : vient du ciel, sans ombre, éteinte entre deux éclairs.
		_flash_light = DirectionalLight3D.new()
		_flash_light.name = "Eclair"
		_flash_light.rotation_degrees = Vector3(-60, 30, 0)
		_flash_light.shadow_enabled = false
		_flash_light.visible = false
		add_child(_flash_light)


func follow(node: Node3D) -> void:
	target = node
	if weather != null:
		weather.target = node


func _environment() -> Environment:
	var sky := Sky.new()
	sky_material = painted_material()
	if sky_material != null:
		sky.sky_material = sky_material
	else:
		var material := ProceduralSkyMaterial.new()
		material.sky_top_color = profile.ciel_haut
		material.sky_horizon_color = profile.ciel_bas
		material.ground_horizon_color = profile.ciel_bas
		material.ground_bottom_color = profile.sol
		material.sun_angle_max = 20.0
		sky.sky_material = material
	# Les reflets du ciel ne servent pas (ambiance en couleur) : calculés une fois, jamais
	# refaits à chaque image même quand les nuages dérivent (temps global, voir le shader).
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = profile.ambiance
	environment.ambient_light_energy = 1.0
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure = profile.exposition
	environment.glow_enabled = true
	environment.glow_intensity = 0.4
	environment.glow_bloom = 0.05
	_apply_grading(environment)
	_apply_fog(environment)
	return environment


## Étalonnage de la région et du moment ([ColorGrading]) : saturation, contraste, luminosité.
func _apply_grading(environment: Environment) -> void:
	var grade := ColorGrading.for_place(String(conditions.get("region", "")),
		String(conditions.get("moment", "jour")))
	environment.adjustment_enabled = not ColorGrading.is_neutral(grade) \
		or profile.saturation != 1.0 or profile.contraste != 1.0
	environment.adjustment_saturation = grade.saturation * float(profile.saturation)
	environment.adjustment_contrast = grade.contraste * float(profile.contraste)
	environment.adjustment_brightness = grade.luminosite


## Ciel peint de la région au moment du lieu ; null sans peinture (le dégradé prend la place).
func painted_material() -> ShaderMaterial:
	var paint := SkyPaint.build(conditions, profile, tier)
	if paint.image.is_empty() or not ResourceLoader.exists(paint.image):
		return null
	var material := ShaderMaterial.new()
	material.shader = PAINTED_SKY
	material.set_shader_parameter("peinture", load(paint.image))
	material.set_shader_parameter("a_peinture", true)
	for key: String in ["peint_haut", "peint_bas", "haut", "horizon", "sol", "accord", "tours",
			"bande", "derive", "derive_proche", "proche", "energie", "nuit", "astre_couleur",
			"halo", "lune_rayon"]:
		material.set_shader_parameter(key, paint[key])
	material.set_shader_parameter("astre_direction", SkyPaint.star_direction(profile.soleil_rotation))
	var star: Dictionary = profile.astre
	if star.has("deg"):
		material.set_shader_parameter("astre_direction", PlaceSky.star(star.deg))
	for pair: Array in [["rayon", "lune_rayon"], ["eclat", "lune_eclat"], ["halo", "halo"]]:
		if star.has(pair[0]):
			material.set_shader_parameter(pair[1], float(star[pair[0]]))
	if not paint.lune.is_empty() and ResourceLoader.exists(paint.lune):
		material.set_shader_parameter("lune", load(paint.lune))
		material.set_shader_parameter("a_lune", true)
	return material


## Brouillard du profil ; « essentiel » le garde au niveau bas ([method Graphics.apply_to_scene]).
func _apply_fog(environment: Environment) -> void:
	environment.fog_enabled = float(profile.brouillard_densite) > 0.0
	environment.fog_light_color = profile.brouillard_couleur
	environment.fog_density = profile.brouillard_densite
	# La peinture a déjà sa brume d'horizon : le brouillard la voile moins que le dégradé.
	environment.fog_sky_affect = profile.brouillard_sur_ciel * (
		float(SkyPaint.data().get("reglages", {}).get("brouillard_sur_ciel", 0.3))
		if sky_material != null else 1.0)
	environment.fog_sun_scatter = profile.diffusion
	var height := float(profile.brouillard_hauteur)
	environment.fog_height = height
	environment.fog_height_density = float(profile.brume_basse) if height > 0.0 else 0.0
	if profile.brume_altitude != null:
		environment.fog_height = float(profile.brume_altitude)
		environment.fog_height_density = float(profile.brume_basse)
	environment.set_meta("brouillard_essentiel", profile.brouillard_essentiel)
