class_name PhotoRules
extends RefCounted
## Mode photo, logique pure (`data/ui/photo.json`) : où se tient la caméra libre autour de Kamé
## (point visé borné dans un rayon, recul raccourci par les murs), zoom, inclinaison, flou de
## profondeur selon le niveau graphique, filtres doux de la palette d'Ekondo, nom et dossier de
## l'image. Aucun nœud : [PhotoMode] lit ce qu'il faut montrer et appelle les gestes.

const PATH: String = "res://data/ui/photo.json"

var settings: Dictionary = {}
## Angle autour de Kamé (même convention que [FollowCamera] : 0 = caméra côté +z).
var yaw: float = 0.0
## Regard vers le bas (négatif) ou le haut, en radians.
var pitch: float = 0.0
## Bascule de l'horizon (inclinaison), en radians.
var roll: float = 0.0
## Champ de vision (zoom), en degrés.
var fov: float = 45.0
## Point visé, relatif aux pieds de Kamé (borné par [method clamp_offset]).
var offset: Vector3 = Vector3.ZERO
## Force du flou choisie, de 0 à 1 (rapportée à `flou.max`).
var blur: float = 0.0
var filter_id: String = "naturel"
var companions: bool = true


static func load_default() -> PhotoRules:
	return PhotoRules.from_dict(DataFile.load_dict(PATH))


static func from_dict(data: Dictionary) -> PhotoRules:
	var r := PhotoRules.new()
	r.settings = data
	r.reset(0.0)
	return r


## Réglages de départ, la caméra tournée comme celle de l'exploration ([param start_yaw]).
func reset(start_yaw: float) -> void:
	yaw = wrapf(start_yaw, -PI, PI)
	pitch = deg_to_rad(_range("inclinaison_deg").get("depart", -12.0))
	roll = 0.0
	fov = float(_range("champ_deg").get("depart", 45.0))
	offset = Vector3(0.0, float(settings.get("hauteur_depart", 1.1)), 0.0)
	blur = 0.0
	filter_id = "naturel"
	companions = true


## Vrai si le mode photo peut s'ouvrir : un lieu 3D, ni combat ni scène en cours.
static func can_open(three_d: bool, busy: bool) -> bool:
	return three_d and not busy


# --- Gestes ---------------------------------------------------------------------------------

## Un doigt qui glisse de [param drag] pixels : tourne autour du point visé.
func orbit(drag: Vector2) -> void:
	var k := float(settings.get("orbite", 0.006))
	yaw = wrapf(yaw - drag.x * k, -PI, PI)
	var limits := _range("inclinaison_deg")
	pitch = clampf(pitch - drag.y * k, deg_to_rad(limits.get("min", -70.0)),
		deg_to_rad(limits.get("max", 30.0)))


## Deux doigts qui glissent de [param drag] pixels : déplacent le point visé (côté et hauteur).
func move(drag: Vector2) -> void:
	var k := float(settings.get("deplacement", 0.006))
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	offset = clamp_offset(offset + right * drag.x * k + Vector3.UP * -drag.y * k)


## Pincement : [param spread] pixels d'écart gagnés (zoom avant) ou perdus.
func pinch(spread: float) -> void:
	set_zoom(zoom() + spread * float(settings.get("pincement", 0.0025)))


## Zoom de 0 (le plus large) à 1 (le plus serré).
func zoom() -> float:
	var r := _range("champ_deg")
	return inverse_lerp(float(r.get("max", 70.0)), float(r.get("min", 22.0)), fov)


func set_zoom(t: float) -> void:
	var r := _range("champ_deg")
	fov = lerpf(float(r.get("max", 70.0)), float(r.get("min", 22.0)), clampf(t, 0.0, 1.0))


## Inclinaison de l'horizon de -1 (à gauche) à 1 (à droite).
func tilt() -> float:
	return roll / deg_to_rad(maxf(0.01, float(_range("roulis_deg").get("max", 25.0))))


func set_tilt(t: float) -> void:
	var r := _range("roulis_deg")
	roll = clampf(t * deg_to_rad(float(r.get("max", 25.0))), deg_to_rad(float(r.get("min", -25.0))),
		deg_to_rad(float(r.get("max", 25.0))))


func set_blur(t: float) -> void:
	blur = clampf(t, 0.0, 1.0)


# --- Où se tient la caméra ------------------------------------------------------------------

## Le point visé reste dans le rayon autour de Kamé et entre les deux hauteurs.
func clamp_offset(o: Vector3) -> Vector3:
	var flat := Vector2(o.x, o.z)
	var radius := float(settings.get("rayon", 4.0))
	if flat.length() > radius:
		flat = flat.normalized() * radius
	var y := clampf(o.y, float(settings.get("hauteur_min", 0.25)), float(settings.get("hauteur_max", 2.6)))
	return Vector3(flat.x, y, flat.y)


## Point visé dans le monde, Kamé ayant les pieds en [param anchor].
func target(anchor: Vector3) -> Vector3:
	return anchor + offset


## Direction de la caméra depuis le point visé (unitaire).
func back() -> Vector3:
	return Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch))


## Œil voulu, sans mur : à `distance` derrière le point visé.
func wanted_eye(anchor: Vector3) -> Vector3:
	return target(anchor) + back() * float(settings.get("distance", 3.2))


## Ramène [param to] devant l'obstacle touché en [param hit] (null : rien sur le trajet depuis
## [param from]), en gardant `marge_mur` ; jamais plus près que [param keep] de [param from].
func pulled(from: Vector3, to: Vector3, hit: Variant, keep: float = 0.0) -> Vector3:
	if not hit is Vector3:
		return to
	var length := from.distance_to(to)
	if length < 0.0001:
		return to
	var reach := clampf(from.distance_to(hit) - float(settings.get("marge_mur", 0.25)), keep, length)
	return from + (to - from) / length * reach


## Recul le plus court admis (le mur ne colle jamais la caméra au visage).
func min_distance() -> float:
	return float(settings.get("distance_min", 0.6))


## Repère de la caméra placée en [param eye] et visant [param aim], roulis compris.
func camera_transform(eye: Vector3, aim: Vector3) -> Transform3D:
	var forward := aim - eye
	if forward.length() < 0.0001:
		forward = -back()
	var t := Transform3D(Basis.IDENTITY, eye).looking_at(eye + forward, Vector3.UP)
	t.basis = t.basis * Basis(Vector3(0, 0, 1), roll)
	return t


# --- Flou, filtres ------------------------------------------------------------------------

## Le flou de profondeur n'existe qu'aux niveaux listés (le haut : S24).
func blur_allowed(tier: String) -> bool:
	return tier in ((settings.get("flou", {}) as Dictionary).get("niveaux", []) as Array)


## Force du flou à donner à la caméra (0 si le niveau ne l'a pas).
func blur_amount(tier: String) -> float:
	if not blur_allowed(tier):
		return 0.0
	return blur * float((settings.get("flou", {}) as Dictionary).get("max", 0.16))


func filters() -> Array:
	return settings.get("filtres", [])


## Filtre [param id] (le premier si inconnu), avec sa teinte en [Color].
func filter(id: String = "") -> Dictionary:
	var wanted := filter_id if id.is_empty() else id
	var all := filters()
	if all.is_empty():
		return {"id": "naturel", "force": 0.0, "teinte": Color.WHITE, "saturation": 1.0,
			"contraste": 1.0, "vignette": 0.0}
	var found: Dictionary = all[0]
	for f: Dictionary in all:
		if f.get("id") == wanted:
			found = f
	var out := found.duplicate()
	out["teinte"] = Color(str(found.get("teinte", "#ffffff")))
	return out


func set_filter(id: String) -> void:
	for f: Dictionary in filters():
		if f.get("id") == id:
			filter_id = id


func text(key: String) -> String:
	return str((settings.get("textes", {}) as Dictionary).get(key, key))


# --- Image ----------------------------------------------------------------------------------

## Nom du fichier pris à [param when] (dictionnaire de [method Time.get_datetime_dict_from_system]) ;
## [param index] > 0 si une photo du même instant existe déjà.
static func file_name(when: Dictionary, index: int = 0) -> String:
	var stamp := "%04d%02d%02d_%02d%02d%02d" % [int(when.get("year", 0)), int(when.get("month", 0)),
		int(when.get("day", 0)), int(when.get("hour", 0)), int(when.get("minute", 0)), int(when.get("second", 0))]
	return "trone_vacant_%s%s.png" % [stamp, "" if index <= 0 else "_%d" % index]


## Dossiers essayés dans l'ordre : la galerie du téléphone (Android, iOS) puis le repli du jeu.
func folders(os_name: String, pictures_dir: String) -> Array[String]:
	var out: Array[String] = []
	if os_name in ["Android", "iOS"] and not pictures_dir.is_empty():
		out.append(pictures_dir.path_join(str(settings.get("album_id", "Le Trône vacant"))))
	out.append(str(settings.get("repli", "user://photos")))
	return out


## Vrai si [param folder] est la galerie (pas le repli du jeu).
func is_gallery(folder: String) -> bool:
	return folder != str(settings.get("repli", "user://photos"))


func _range(key: String) -> Dictionary:
	return settings.get(key, {})
