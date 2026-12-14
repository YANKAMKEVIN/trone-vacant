class_name FaunaVoices
extends Node3D
## Voix de la faune ambiante (lot F3) : joue en 3D, depuis la bête, les cris et les gestes que
## décide [FaunaCalls] (l'aigle qui crie en planant, les hippopotames qui grognent, les petits
## oiseaux qui s'envolent, un poisson qui retombe). Un petit lot de lecteurs réutilisés, un par
## voix simultanée ; seulement des sons déjà dans le jeu. Les ponctuels de l'ambiance que porte
## une bête visible se taisent ([member AmbiencePlayer.carried]).

## Taille d'unité des lecteurs 3D (le son garde sa force jusqu'à quelques mètres) [D].
const UNIT_SIZE: float = 6.0

var calls: FaunaCalls
## Corps du lieu, par id (index dans [member FaunaLayer.members]).
var bodies: Array[Node3D] = []
## Dernier état connu de chaque corps (pour les gestes).
var last: Dictionary = {}
var players: Array[AudioStreamPlayer3D] = []
## Corps suivi par chaque lecteur pendant qu'il joue (un oiseau qui passe emporte son cri).
var follow: Dictionary = {}
## Dernières voix jouées : [{id, evenement, son}] (pour les tests et le débogage).
var played: Array[Dictionary] = []
var _streams: Dictionary = {}


## Voix des corps [param members] (espèce de chaque corps dans [param species_of]) ; null si
## aucune n'a de voix.
static func create(members: Array[Node3D], species_of: Dictionary, kind_of: Dictionary,
		seed: int) -> FaunaVoices:
	var calls := FaunaCalls.create(seed)
	for i in members.size():
		calls.add(i, String(species_of.get(members[i], "")), String(kind_of.get(members[i], "")))
	if calls.bodies.is_empty():
		return null
	var voices := FaunaVoices.new()
	voices.name = "Voix"
	voices.calls = calls
	voices.bodies = members
	for id: int in calls.bodies:
		voices.last[id] = state_of(members[id])
	return voices


func _ready() -> void:
	var bus := String(calls.source.get("bus", "effets"))
	bus = Audio.catalog.bus(bus) if Audio != null else "Master"
	if AudioServer.get_bus_index(bus) < 0:
		bus = "Master"
	for i in calls.max_voices:
		var p := AudioStreamPlayer3D.new()
		p.name = "Voix_%d" % i
		p.bus = bus
		p.unit_size = UNIT_SIZE
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		players.append(p)


## Fichiers portés par les bêtes du lieu (à taire dans l'ambiance).
func carried_files(species: Array) -> Array[String]:
	return calls.files(species)


## Avance de [param delta] secondes, Kamé étant en [param player].
func listen(delta: float, player: Vector3) -> void:
	var seen := {}
	for id: int in calls.bodies:
		var body := bodies[id]
		if not is_instance_valid(body):
			continue
		var now := state_of(body)
		var event := FaunaCalls.event_between(String(calls.bodies[id].genre), int(last[id]), now)
		last[id] = now
		seen[id] = {"distance": voice_point(body).distance_to(player), "muet": silent(body),
			"evenements": [event] if not event.is_empty() else []}
	for v in calls.step(delta, seen):
		_play(v)
	for p: AudioStreamPlayer3D in follow.keys():
		var body: Node3D = follow[p]
		if not p.playing or not is_instance_valid(body):
			follow.erase(p)
		elif not body is FishSchool:
			p.global_position = voice_point(body)


## État d'un corps : celui de sa tête ([FaunaMind], [FlockMind]) ou ses sauts retombés.
static func state_of(body: Node3D) -> int:
	if body is FaunaBeast:
		return int((body as FaunaBeast).mind.state)
	if body is BirdFlock:
		return int((body as BirdFlock).mind.state)
	if body is FishSchool:
		return (body as FishSchool).landed()
	return 0


## Un corps qui ne peut pas crier : bête sous l'eau, petit vol en l'air.
static func silent(body: Node3D) -> bool:
	if body is FaunaBeast:
		return (body as FaunaBeast).mind.depth > 0.5
	if body is BirdFlock:
		return (body as BirdFlock).mind.state != FlockMind.State.PERCHED
	return false


## D'où part la voix d'un corps.
static func voice_point(body: Node3D) -> Vector3:
	if body is BirdFlock:
		return (body as BirdFlock).to_global((body as BirdFlock).mind.centre)
	if body is FishSchool:
		return (body as FishSchool).splash_point()
	return body.global_position


func _play(v: Dictionary) -> void:
	var stream := _stream(String(v.fichier))
	var p := _free_player()
	played.append({"id": int(v.id), "evenement": String(v.evenement), "son": String(v.son)})
	if played.size() > 16:
		played.pop_front()
	if stream == null or p == null:
		return
	var body := bodies[int(v.id)]
	p.stream = stream
	p.volume_db = float(v.volume_db)
	p.pitch_scale = float(v.hauteur)
	p.max_distance = float(v.portee_m)
	p.global_position = voice_point(body)
	p.play()
	follow[p] = body


func _free_player() -> AudioStreamPlayer3D:
	for p in players:
		if not p.playing:
			return p
	return null


func _stream(path: String) -> AudioStream:
	if _streams.has(path):
		return _streams[path]
	var stream: AudioStream = null
	if not path.is_empty() and ResourceLoader.exists(path):
		stream = load(path) as AudioStream
	_streams[path] = stream
	return stream
