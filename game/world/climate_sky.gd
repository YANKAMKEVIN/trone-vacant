class_name ClimateSky
extends Node3D
## Ciel, soleil (ou lune), brouillard et météo d'un lieu en plein air, d'après ses conditions
## ([ClimateResolver]) et le niveau de graphismes ([SkyProfile]). Remplace l'ambiance d'une
## salle ([RoomLighting]) quand le lieu a un climat et n'est pas un intérieur.
##
## Rendu mobile : ciel procédural (pas de texture), brouillard de profondeur et de hauteur (le
## rendu mobile n'a pas de brouillard volumétrique), nappes et particules légères. Un changement
## de niveau (Réglages) refait la météo et l'ombre du soleil sans recharger le lieu.

## Lueur d'un éclair quand le joueur a choisi « mouvements réduits » [D].
const REDUCED_FLASH: float = 0.25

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
	_apply_fog(world.environment)
	if weather != null:
		remove_child(weather)
		weather.queue_free()
	_build_weather()


func _process(delta: float) -> void:
	_time += delta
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
	add_child(sun)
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
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = profile.ciel_haut
	material.sky_horizon_color = profile.ciel_bas
	material.ground_horizon_color = profile.ciel_bas
	material.ground_bottom_color = profile.sol
	material.sun_angle_max = 20.0
	var sky := Sky.new()
	sky.sky_material = material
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
	_apply_fog(environment)
	return environment


## Brouillard du profil ; « essentiel » le garde au niveau bas ([method Graphics.apply_to_scene]).
func _apply_fog(environment: Environment) -> void:
	environment.fog_enabled = float(profile.brouillard_densite) > 0.0
	environment.fog_light_color = profile.brouillard_couleur
	environment.fog_density = profile.brouillard_densite
	environment.fog_sky_affect = profile.brouillard_sur_ciel
	environment.fog_sun_scatter = 0.15
	var height := float(profile.brouillard_hauteur)
	environment.fog_height = height
	environment.fog_height_density = 0.6 if height > 0.0 else 0.0
	environment.set_meta("brouillard_essentiel", profile.brouillard_essentiel)
