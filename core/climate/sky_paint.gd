class_name SkyPaint
extends RefCounted
## Le ciel peint d'un lieu en plein air : quelle peinture (région et moment), ses couleurs
## mesurées, le ciel du moment vers lequel elle s'accorde ([SkyProfile]), l'astre (soleil ou
## lune) et la dérive des nuages, pour un niveau de graphismes. Logique pure : [ClimateSky] ne
## fait que recopier ces valeurs dans le shader `painted_sky.gdshader`.
##
## Règles [D] : la peinture garde 40 % de ses couleurs et prend 60 % de celles du moment
## (`accord`), pour rester accordée à la lumière cuite et au soleil ; le niveau bas garde la
## peinture mais pas la seconde couche de nuages ; sans peinture, le dégradé du moment.

const DATA_PATH: String = "res://data/climat/ciel.json"

static var _data: Dictionary = {}


## Données du ciel du jeu, lues une fois.
static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return _data


## Peinture de [param region] au [param moment] : {image, haut, bas} ; à défaut, celle de la
## région qu'elle emprunte (`emprunts`, suivis deux fois au plus) ; vide s'il n'y en a pas.
static func painting(region: String, moment: String, sky: Dictionary = {}) -> Dictionary:
	if sky.is_empty():
		sky = data()
	var paintings: Dictionary = sky.get("peintures", {})
	var loans: Dictionary = sky.get("emprunts", {})
	var id := region
	for i in 3:
		var by_region: Dictionary = paintings.get(id, {})
		if by_region.has(moment):
			return by_region[moment]
		id = String(loans.get(id, ""))
		if id.is_empty():
			break
	return {}


## Réglages du shader pour les [param conditions] d'un lieu, sous le [param profile] du moment,
## au niveau [param tier], avec les données [param sky] (celles du jeu si vide).
static func build(conditions: Dictionary, profile: Dictionary, tier: String,
		sky: Dictionary = {}) -> Dictionary:
	if sky.is_empty():
		sky = data()
	var settings: Dictionary = sky.get("reglages", {})
	var levels: Dictionary = sky.get("niveaux", {})
	var level: Dictionary = levels.get(tier, levels.get("moyen", {}))
	var moment := String(profile.get("moment", conditions.get("moment", "jour")))
	var paint := painting(String(conditions.get("region", "")), moment, sky)
	var night := moment == "nuit"
	var star: Dictionary = settings.get("lune" if night else "soleil", {})
	return {
		"image": String(paint.get("image", "")),
		"peint_haut": Color(String(paint.get("haut", "#ffffff"))),
		"peint_bas": Color(String(paint.get("bas", "#ffffff"))),
		"haut": profile.get("ciel_haut", Color(0.37, 0.56, 0.82)),
		"horizon": profile.get("ciel_bas", Color(0.85, 0.89, 0.93)),
		"sol": profile.get("sol", Color(0.34, 0.36, 0.37)),
		"accord": float(settings.get("accord", 0.6)),
		"tours": float(settings.get("tours", 2.0)),
		"bande": float(settings.get("bande", 0.62)),
		"derive": float(settings.get("derive", 0.0004)),
		"derive_proche": float(settings.get("derive_proche", 0.0012)),
		"proche": float(settings.get("proche", 0.55)) * float(level.get("proche", 1.0)),
		"energie": float(settings.get("energie", 1.0)) * float(profile.get("ciel_energie", 1.0)),
		"nuit": night,
		"astre_couleur": profile.get("soleil_couleur", Color.WHITE),
		"halo": float(star.get("halo", 0.35)),
		"lune": String(settings.get("lune_image", "")) if night else "",
		"lune_rayon": float(star.get("rayon", 0.045)),
	}


## Direction vers l'astre d'une lumière directionnelle tournée de [param rotation_deg] (la
## lumière éclaire le long de son -Z : l'astre est du côté de son +Z).
static func star_direction(rotation_deg: Vector3) -> Vector3:
	var basis := Basis.from_euler(Vector3(deg_to_rad(rotation_deg.x), deg_to_rad(rotation_deg.y),
		deg_to_rad(rotation_deg.z)))
	return basis.z.normalized()
