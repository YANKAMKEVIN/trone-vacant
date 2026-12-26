class_name SkyProfile
extends RefCounted
## Ce que le ciel, le soleil, le brouillard et la météo d'un lieu en plein air doivent montrer,
## calculé depuis les conditions d'un lieu ([ClimateResolver]) et le rendu de chaque météo
## (`data/climat/rendu.json`), pour un niveau de graphismes. Logique pure : la scène
## ([ClimateSky]) ne fait que recopier ces nombres.
##
## Règles [D] : les assombrissements des météos se multiplient ; leurs brouillards s'ajoutent à
## celui du moment ; un niveau garde moins de particules et de nappes, jamais moins
## d'information (une météo « essentielle » garde son brouillard au niveau bas).

const RENDER_PATH: String = "res://data/climat/rendu.json"
## Familles faites de particules (leur quantité suit le niveau).
const PARTICLE_FAMILIES: Array[String] = ["pluie", "volutes", "grains", "lucioles"]

static var _render: Dictionary = {}


## Données de rendu du jeu, lues une fois.
static func render_data() -> Dictionary:
	if _render.is_empty():
		_render = DataFile.load_dict(RENDER_PATH)
	return _render


## Une lumière de moment peut aussi régler, pour coller aux images cibles [D] : `exposition`,
## `ciel_energie` (éclat de la peinture du ciel), `brume_basse` (densité du brouillard au ras du
## sol), `brume_altitude`, `contre_jour` (couleur et énergie d'un soleil opposé, sans ombre, qui modèle
## le côté sombre), `diffusion`, `astre`, `saturation`, `contraste` et `meteo_visuelle` (météo montrée sans effet sur le jeu).


## Profil de [param conditions] au niveau [param tier], avec les données [param render]
## (celles du jeu si vide).
static func build(conditions: Dictionary, tier: String, render: Dictionary = {}) -> Dictionary:
	if render.is_empty():
		render = render_data()
	var levels: Dictionary = render.get("niveaux", {})
	var level: Dictionary = levels.get(tier, levels.get("moyen", {}))
	var light: Dictionary = conditions.get("lumiere", {})
	var moment := String(conditions.get("moment", "jour"))
	var sun: Dictionary = render.get("soleil", {})
	var sky: Dictionary = render.get("ciel", {})
	var fog: Dictionary = light.get("brouillard", {})
	var darken := 1.0
	var fog_density := float(fog.get("densite", 0.0))
	var essential := false
	var height_fog := 0.0
	var effects: Array[Dictionary] = []
	var shown: Array = (conditions.get("meteo", []) as Array).duplicate()
	for id: String in light.get("meteo_visuelle", []):
		if not shown.has(id):
			shown.append(id)
	# `meteo_masquee` : elle garde ses effets de jeu, mais ne se voit pas à ce moment-là.
	for id: String in light.get("meteo_masquee", []):
		shown.erase(id)
	for id: String in shown:
		var spec: Dictionary = (render.get("meteo", {}) as Dictionary).get(id, {})
		if spec.is_empty():
			continue
		darken *= float(spec.get("assombrit", 1.0))
		# Étalonnage visuel local des nappes, sans changer les conditions de jeu.
		var mist := 1.0
		if String(spec.get("famille")) == "nappes":
			mist = clampf(float(light.get("brume_intensite", 1.0)), 0.0, 1.0)
		fog_density += float(spec.get("brouillard", 0.0)) * mist
		essential = essential or bool(spec.get("essentiel", false))
		var effect := _effect(id, spec, level)
		if String(spec.get("famille")) == "nappes":
			height_fog = maxf(height_fog, float(spec.get("hauteur", 0.0)))
			if not effect.is_empty():
				effect["opacite"] = float(effect.get("opacite", 0.35)) * mist
		if not effect.is_empty():
			effects.append(effect)
	var sun_energy := float(light.get("energie", 1.0)) * darken
	var top := Color(String(light.get("ciel_haut", "#6080a0")))
	var horizon := Color(String(light.get("ciel_bas", "#c0d0e0")))
	var ground_mult := float(sky.get("sol_mult", 0.4))
	return {
		"moment": moment,
		"soleil_couleur": Color(String(light.get("soleil", "#ffffff"))),
		"soleil_energie": sun_energy,
		"soleil_rotation": Vector3(-float(light.get("elevation", 45.0)),
			float(light.get("azimut", (sun.get("azimut", {}) as Dictionary).get(moment, 150.0))), 0.0),
		"soleil_ombre": bool(level.get("ombre_soleil", true))
			and sun_energy >= float(sun.get("ombre_energie_min", 0.2)),
		# Part de l'ombre portée (1 : pleine) : de nuit, un creux garde un peu de bleu.
		"ombre_opacite": float(light.get("ombre_opacite", 1.0)),
		"ambiance": readable(Color(String(light.get("ambiance", "#808080"))),
			float(sky.get("ambiance_lisible_min", 0.0))),
		"ciel_haut": top,
		"ciel_bas": horizon,
		"sol": Color(horizon.r * ground_mult, horizon.g * ground_mult, horizon.b * ground_mult),
		"exposition": float(light.get("exposition", sky.get("exposition", 1.0))),
		"ciel_energie": float(light.get("ciel_energie", 1.0)),
		"brume_basse": float(light.get("brume_basse", sky.get("brume_basse", 0.6))),
		"brouillard_couleur": Color(String(fog.get("couleur", light.get("ciel_bas", "#c0d0e0")))),
		"brouillard_densite": fog_density * float(sky.get("brouillard_mult", 1.0)),
		"brouillard_sur_ciel": float(sky.get("brouillard_sur_ciel", 0.5)),
		"brouillard_essentiel": essential,
		# `brume_altitude` : dans une région, la brume dort sous cette hauteur (le ravin), sans nappe.
		"brouillard_hauteur": height_fog if bool(level.get("brouillard_hauteur", false)) else 0.0,
		"brume_altitude": light.get("brume_altitude", null),
		"contre_jour": light.get("contre_jour", {}),
		"saturation": float(light.get("saturation", 1.0)),
		"contraste": float(light.get("contraste", 1.0)),
		# Part de la lumière du soleil ou de la lune diffusée par le brouillard (0 : brume de sa seule couleur).
		"diffusion": float(light.get("diffusion", 0.15)),
		# Lune du ciel peint posée pour l'œil : `deg` [hauteur, cap (0 au nord, positif à l'est)], `rayon`, `eclat`, `halo`.
		"astre": light.get("astre", {}),
		"nappes_distance_min": float(sky.get("nappes_distance_min", 8.0)),
		"effets": effects,
	}


## Effet d'une météo au niveau [param level] ; vide s'il ne reste rien à dessiner.
static func _effect(id: String, spec: Dictionary, level: Dictionary) -> Dictionary:
	var effect := spec.duplicate(true)
	effect["id"] = id
	var family := String(spec.get("famille", ""))
	if family in PARTICLE_FAMILIES:
		effect["quantite"] = roundi(float(spec.get("quantite", 0)) * float(level.get("particules", 1.0)))
		return effect if int(effect["quantite"]) > 0 else {}
	if family == "nappes":
		effect["nappes"] = roundi(float(spec.get("nappes", 0)) * float(level.get("nappes", 1.0)))
		return effect if int(effect["nappes"]) > 0 else {}
	return effect if family == "eclairs" else {}


## [param ambient] éclairci (même teinte) jusqu'à la luminance [param minimum] : la nuit la plus
## noire laisse toujours lire Kamé et ce qui l'entoure.
static func readable(ambient: Color, minimum: float) -> Color:
	var luminance := ambient.get_luminance()
	if luminance >= minimum or minimum <= 0.0:
		return ambient
	if luminance <= 0.001:
		return Color(minimum, minimum, minimum)
	var k := minimum / luminance
	return Color(minf(1.0, ambient.r * k), minf(1.0, ambient.g * k), minf(1.0, ambient.b * k))


## Intensité d'un éclair (0 à 1) au temps [param t] : une lueur au début de chaque période,
## qui monte vite et retombe ; même temps, même lueur (jamais au hasard).
static func flash(t: float, period: float, duration: float) -> float:
	if period <= 0.0 or duration <= 0.0:
		return 0.0
	var phase := fposmod(t, period)
	if phase >= duration:
		return 0.0
	return sin(phase / duration * PI)
