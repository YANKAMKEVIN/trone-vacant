class_name ChapterCards
extends RefCounted
## Cartons de chapitre (`data/cinematiques/cartons.json`, docs/tech/cinematiques.md) : quand un
## chapitre commence, une courte cinématique en motion design l'ouvre. Si le héros change de
## région, la **carte du voyage** d'abord (le trajet se trace de la région quittée à la nouvelle),
## puis le **tableau** de la région avec « Chapitre N » et le titre du chapitre gravés au centre.
## Sans tableau, le titre se pose sur la carte. Logique pure : [method due] dit s'il faut en jouer
## un, [method reel] le construit pour [MotionPlayer].

const PATH: String = "res://data/cinematiques/cartons.json"
## Drapeau de la partie : le dernier chapitre dont le carton a été montré.
const FLAG: String = "cinematique.carton"
## Repère de la carte (data/monde/carte.json), nord en haut.
const MAP_SIZE: Vector2 = Vector2(1000.0, 680.0)
## Courbure des trajets : écart du point de contrôle, en part de la longueur d'un tronçon [D].
const BEND: float = 0.12
const CURVE_STEPS: int = 16

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Réglages d'un chapitre ({} s'il n'a pas de carton : le prologue s'ouvre sur l'intro).
static func entry(chapter_id: String) -> Dictionary:
	var all: Dictionary = data().get("chapitres", {})
	return all.get(chapter_id, {}) if all.get(chapter_id, {}) is Dictionary else {}


## Le chapitre dont le carton reste à montrer pour ces drapeaux ("" si aucun).
static func due(flags: Dictionary) -> String:
	var chapter := Chapters.current(flags)
	var id := str(chapter.get("id", ""))
	if id.is_empty() or entry(id).is_empty() or str(flags.get(FLAG, "")) == id:
		return ""
	return id


## Marque le carton du chapitre en cours comme vu (départs directs, partie neuve).
static func mark_seen(flags: Dictionary) -> void:
	flags[FLAG] = str(Chapters.current(flags).get("id", ""))


static func chapter(chapter_id: String) -> Dictionary:
	for c in Chapters.all():
		if str(c.get("id", "")) == chapter_id:
			return c
	return {}


## La cinématique du carton de [param chapter_id].
static func reel(chapter_id: String) -> MotionReel:
	return MotionReel.from_dict(reel_data(chapter_id))


static func reel_data(chapter_id: String) -> Dictionary:
	var spec := entry(chapter_id)
	var info := chapter(chapter_id)
	var timing: Dictionary = data().get("durees", {})
	var card := {"sur": str(info.get("nom", "")), "titre": str(info.get("titre", ""))}
	var plans: Array = []
	var image := str(spec.get("image", ""))
	var journeys: Array = spec.get("voyage", [])
	if not journeys.is_empty() or image.is_empty():
		var length := float(timing.get("carte" if not image.is_empty() else "carte_seule", 6.0))
		var map_shot := map_shot(journeys, length, float(timing.get("trace_fin", 4.4)), str(spec.get("lieu", "")))
		if image.is_empty():
			var start := float(timing.get("carton_sur_carte", 4.6))
			map_shot["cartons"] = [card.merged({"debut": start, "fin": length - 0.9})]
		plans.append(map_shot)
	if not image.is_empty():
		var length := float(timing.get("tableau", 6.8))
		plans.append({"id": "tableau", "image": image, "duree": length,
			"camera": spec.get("camera", {"de": [1.06, 0.0, 0.0], "a": [1.16, 0.0, -0.02]}),
			"cartons": [card.merged({"debut": float(timing.get("carton_debut", 0.6)), "fin": length - 0.9})]})
	return {"id": "carton_" + chapter_id, "musique": str(data().get("musique", "")),
		"fondu": float(data().get("fondu", 1.0)), "plans": plans}


## Le tableau de la carte : image peinte (ou parchemin dessiné par le moteur), trajets, noms des
## régions de départ et d'arrivée, caméra qui glisse vers le milieu du voyage.
static func map_shot(journeys: Array, length: float, trace_end: float, place: String = "") -> Dictionary:
	var routes: Array = []
	var names: Array = []
	var box := Rect2()
	var has_box := false
	for j: Variant in journeys:
		if not j is Dictionary:
			continue
		var stops: Array[Vector2] = [spot(str(j.get("de", "")))]
		for via: Variant in j.get("par", []):
			stops.append(spot(str(via)))
		stops.append(spot(str(j.get("a", ""))))
		var points := curve(stops)
		var flat: Array = []
		for p in points:
			flat.append([p.x, p.y])
			box = box.expand(p) if has_box else Rect2(p, Vector2.ZERO)
			has_box = true
		routes.append({"points": flat, "heros": str(j.get("heros", ""))})
		names.append({"texte": Journey.region_name(str(j.get("de", ""))), "position": [stops[0].x, stops[0].y], "a": 0.0})
		names.append({"texte": Journey.region_name(str(j.get("a", ""))), "position": [stops[-1].x, stops[-1].y], "a": 0.9})
	var focus := box.get_center() if not routes.is_empty() else MAP_SIZE * 0.5
	if routes.is_empty() and not place.is_empty():
		focus = spot(place)
		names.append({"texte": Journey.region_name(place), "position": [focus.x, focus.y], "a": 0.0})
	return {"id": "carte", "image": str((data().get("carte", {}) as Dictionary).get("image", "")),
		"duree": length, "camera": {"de": [1.04, 0.0, 0.0], "a": camera_toward(focus, 1.16)},
		"carte": {"debut": 0.6, "fin": minf(trace_end, length - 1.6), "routes": routes, "noms": names}}


## Place d'une région ou d'un repère sur la carte.
static func spot(id: String) -> Vector2:
	var map := Journey.map_data()
	var found: Dictionary = (map.get("regions", {}) as Dictionary).get(id, {})
	if found.is_empty():
		found = (map.get("reperes", {}) as Dictionary).get(id, {})
	var at: Array = found.get("position", [MAP_SIZE.x * 0.5, MAP_SIZE.y * 0.5])
	return Vector2(float(at[0]), float(at[1]))


## Un trajet doux par les arrêts : chaque tronçon est une courbe de Bézier dont le point de
## contrôle s'écarte sur le côté (en alternant), comme les routes des cartes anciennes.
static func curve(stops: Array[Vector2]) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in stops.size() - 1:
		var a := stops[i]
		var b := stops[i + 1]
		var side := 1.0 if i % 2 == 0 else -1.0
		var normal := (b - a).orthogonal().normalized() * (b - a).length() * BEND * side
		var control := (a + b) * 0.5 + normal
		for s in CURVE_STEPS + 1:
			if i > 0 and s == 0:
				continue
			var t := float(s) / CURVE_STEPS
			out.append(a.lerp(control, t).lerp(control.lerp(b, t), t))
	return out


## Cadrage [zoom, x, y] qui amène [param focus] (repère de la carte) vers le centre de l'écran,
## sans jamais montrer le bord du tableau.
static func camera_toward(focus: Vector2, zoom: float) -> Array:
	var frame := frame_rect()
	var u := frame.position.x + frame.size.x * focus.x / MAP_SIZE.x
	var v := frame.position.y + frame.size.y * focus.y / MAP_SIZE.y
	var room := (zoom - 1.0) * 0.5
	return [zoom, clampf(zoom * (0.5 - u), -room, room), clampf(zoom * (0.5 - v), -room, room)]


## Place du repère 1000 × 680 dans le tableau de la carte, en fractions de l'image (16:9).
static func frame_rect() -> Rect2:
	var raw: Array = (data().get("carte", {}) as Dictionary).get("cadre", [0.1166, 0.04, 0.8834, 0.96])
	return Rect2(float(raw[0]), float(raw[1]), float(raw[2]) - float(raw[0]), float(raw[3]) - float(raw[1]))


## Problèmes des données (vide = bon) : chaque chapitre du fichier existe, ses régions aussi,
## et son carton respecte les règles des cinématiques.
static func problems() -> PackedStringArray:
	var out := PackedStringArray()
	var map := Journey.map_data()
	for id: String in (data().get("chapitres", {}) as Dictionary):
		if chapter(id).is_empty():
			out.append("carton d'un chapitre inconnu : %s" % id)
			continue
		var places: Array[String] = []
		for j: Variant in entry(id).get("voyage", []):
			places.append(str((j as Dictionary).get("de", "")))
			places.append(str((j as Dictionary).get("a", "")))
		if entry(id).has("lieu"):
			places.append(str(entry(id).lieu))
		for place in places:
			if not (map.get("regions", {}) as Dictionary).has(place) and not (map.get("reperes", {}) as Dictionary).has(place):
				out.append("%s : région inconnue « %s »" % [id, place])
		var image := str(entry(id).get("image", ""))
		if not image.is_empty() and not ResourceLoader.exists(image):
			out.append("%s : tableau absent %s" % [id, image])
		out.append_array(reel(id).problems())
	return out
