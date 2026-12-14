class_name FaunaCalls
extends RefCounted
## Quand la faune ambiante donne de la voix (lot F3, `data/monde/faune_voix.json`), sans écran :
## un cri de loin en loin pour chaque bête qui en a un, et un son à certains gestes (une bête
## qui détale, plonge ou remonte, un petit vol qui s'envole, un poisson qui retombe). Seulement à
## portée de Kamé, jamais plus de [member max_voices] voix à la fois, avec un silence entre deux.
## Sans hasard : la graine fixe chaque intervalle.

const PATH: String = "res://data/monde/faune_voix.json"

static var _data: Dictionary = {}

var source: Dictionary = {}
var max_voices: int = 2
var gap: float = 2.5
## Corps qui ont une voix : id → {espece, genre, cri (secondes avant le prochain cri, INF sans cri)}.
var bodies: Dictionary = {}
## Temps restant de chaque voix en cours.
var busy: Array[float] = []
## Silence restant avant la prochaine voix.
var quiet: float = 0.0
var _rng := RandomNumberGenerator.new()


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func create(seed: int, from: Dictionary = {}) -> FaunaCalls:
	var calls := FaunaCalls.new()
	calls.source = from if not from.is_empty() else data()
	calls.max_voices = int(calls.source.get("simultanees", 2))
	calls.gap = float(calls.source.get("ecart_s", 2.5))
	calls._rng.seed = seed
	return calls


## Voix de [param species] pour l'événement [param event] : {son, fichier, volume_db, hauteur,
## portee_m, duree_s, intervalle_s} ; vide si l'espèce reste muette à ce moment-là.
func voice(species: String, event: String) -> Dictionary:
	var spec: Dictionary = (source.get("especes", {}) as Dictionary).get(species, {})
	var entry: Dictionary = spec.get(event, {})
	var sound: Dictionary = (source.get("sons", {}) as Dictionary).get(String(entry.get("son", "")), {})
	if entry.is_empty() or sound.is_empty():
		return {}
	var pitch := float(entry.get("hauteur", 1.0))
	return {
		"son": String(entry.son),
		"fichier": String(sound.get("fichier", "")),
		"volume_db": float(entry.get("volume_db", sound.get("volume_db", -10.0))),
		"hauteur": pitch,
		"portee_m": float(entry.get("portee_m", source.get("portee_m", 40.0))),
		"duree_s": float(sound.get("duree_s", 1.0)) / maxf(pitch, 0.1),
		"intervalle_s": entry.get("intervalle_s", []),
	}


## Note le corps [param id] de l'espèce [param species] (genre [param kind]) s'il a une voix.
func add(id: int, species: String, kind: String) -> void:
	var events: Array = (source.get("evenements", {}) as Dictionary).get(kind, [])
	var any := false
	for event: String in events:
		if not voice(species, event).is_empty():
			any = true
	if not any:
		return
	var cry := voice(species, "cri") if "cri" in events else {}
	# Premier cri décalé : deux bêtes de la même espèce ne crient pas ensemble à l'arrivée.
	var first := INF if cry.is_empty() else _rng.randf_range(0.2, 1.0) * _interval(cry).y
	bodies[id] = {"espece": species, "genre": kind, "cri": first}


## Fichiers des voix des espèces [param species] (pour taire leur double dans l'ambiance).
func files(species: Array) -> Array[String]:
	var out: Array[String] = []
	var events: Dictionary = source.get("evenements", {})
	for sid: String in species:
		for kind: String in events:
			for event: String in events[kind]:
				var v := voice(sid, event)
				if not v.is_empty() and not String(v.fichier) in out:
					out.append(String(v.fichier))
	return out


## Événement d'un corps de genre [param kind] dont l'état passe de [param before] à
## [param after] : bête ([enum FaunaMind.State]), petit vol ([enum FlockMind.State]), poissons
## (nombre de sauts retombés). "" sans événement.
static func event_between(kind: String, before: int, after: int) -> String:
	if before == after:
		return ""
	match kind:
		"bete":
			if after == FaunaMind.State.FLEE:
				return "fuite"
			if after == FaunaMind.State.DIVE:
				return "plonge"
			if before == FaunaMind.State.DIVE:
				return "remonte"
		"volee":
			if before == FlockMind.State.PERCHED and after == FlockMind.State.FLYING:
				return "envol"
		"poissons":
			if after > before:
				return "saut"
	return ""


## Avance de [param delta] secondes. [param seen] : id → {distance (m), muet (ne peut pas crier :
## sous l'eau, en l'air), evenements: Array[String]}. Rend les voix à jouer :
## [{id, evenement, …voix}]. Un geste qui tombe pendant une autre voix se perd (jamais en retard) ;
## un cri retenu attend un peu et réessaie.
func step(delta: float, seen: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	quiet = maxf(0.0, quiet - delta)
	for i in range(busy.size() - 1, -1, -1):
		busy[i] -= delta
		if busy[i] <= 0.0:
			busy.remove_at(i)
	for id: int in seen:
		if not bodies.has(id):
			continue
		var info: Dictionary = seen[id]
		for event: String in info.get("evenements", []):
			var v := voice(String(bodies[id].espece), event)
			if not v.is_empty() and _reach(info, v) and _free():
				out.append(_emit(id, event, v))
	for id: int in bodies:
		var body: Dictionary = bodies[id]
		if is_inf(float(body.cri)):
			continue
		body.cri = float(body.cri) - delta
		if float(body.cri) > 0.0:
			continue
		var cry := voice(String(body.espece), "cri")
		var info: Dictionary = seen.get(id, {})
		if info.is_empty() or bool(info.get("muet", false)) or not _reach(info, cry) or not _free():
			var wait: Array = source.get("attente_s", [1.0, 3.0])
			body.cri = _rng.randf_range(float(wait[0]), float(wait[wait.size() - 1]))
			continue
		out.append(_emit(id, "cri", cry))
		var span := _interval(cry)
		body.cri = _rng.randf_range(span.x, span.y)
	return out


func _free() -> bool:
	return quiet <= 0.0 and busy.size() < max_voices


func _reach(info: Dictionary, v: Dictionary) -> bool:
	return float(info.get("distance", INF)) <= float(v.portee_m)


func _emit(id: int, event: String, v: Dictionary) -> Dictionary:
	busy.append(float(v.duree_s))
	quiet = gap
	var out := v.duplicate()
	out["id"] = id
	out["evenement"] = event
	return out


static func _interval(v: Dictionary) -> Vector2:
	var span: Array = v.get("intervalle_s", [])
	if span.is_empty():
		return Vector2(20.0, 30.0)
	return Vector2(float(span[0]), float(span[span.size() - 1]))
