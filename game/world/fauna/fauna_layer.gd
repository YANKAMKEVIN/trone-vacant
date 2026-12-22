class_name FaunaLayer
extends Node3D
## Faune ambiante d'un lieu en plein air (lot F1, `data/monde/faune.json`) : bêtes du bestiaire
## qui pâturent et fuient, oiseaux qui planent, petits vols qui s'envolent, insectes et poissons.
## Choisie par région, milieu, moment et météo ([FaunaCatalog]), posée sans hasard
## ([FaunaSpots]) ; aucune collision, aucun effet sur le jeu ; la sauvegarde note seulement au bestiaire
## les bêtes et oiseaux aperçus de près ([constant SIGHT]).

## Bande des bêtes au sol : distance au bord du chemin (hors du chemin, bien visibles) [D].
const BEAST_BAND: Vector2 = Vector2(2.0, 9.0)
## Bande des petits vols posés : sur le chemin et ses bords, là où Kamé passe [D].
const FLOCK_BAND: Vector2 = Vector2(-4.0, 3.0)
## Endroits où un petit vol peut se poser, et écart entre eux [D].
const FLOCK_SPOTS: int = 3
const FLOCK_GAP: float = 10.0
## Bancs de poissons par lieu au plus (avec le plafond du niveau) [D].
const FISH_SCHOOLS: int = 3
## Bestiaire : une bête ou un oiseau à moins de cette distance de Kamé est « aperçu » [D].
const SIGHT: float = 25.0
## Intervalle entre deux regards (secondes) [D].
const SIGHT_EVERY: float = 0.5

var place: Place
var catalog: FaunaCatalog
var groups: Array[Dictionary] = []
## Corps posés (FaunaBeast, FaunaFlier, BirdFlock, InsectSwarm, FishSchool).
var members: Array[Node3D] = []
## Corps qui ont une fiche au bestiaire (bêtes et oiseaux) → espèce, tant qu'ils n'y sont pas notés.
var unseen: Dictionary = {}
## Espèce et genre de chaque corps posé (pour leurs voix).
var species_of: Dictionary = {}
var kind_of: Dictionary = {}
## Voix de la faune ([FaunaVoices], lot F3) ; null si aucune bête du lieu n'a de voix.
var voices: FaunaVoices
var _sight_clock: float = 0.0


## Ajoute la faune à [param target] (lieu en plein air seulement ; `"faune": false` l'en prive).
static func attach(target: Place) -> FaunaLayer:
	if target.sky == null or target.climate.is_empty() \
			or not bool(target.layout.data.get("faune", true)):
		return null
	var layer := FaunaLayer.new()
	layer.name = "Faune"
	layer.place = target
	layer.catalog = FaunaCatalog.shared()
	target.add_child(layer)
	return layer


## Modèles déjà montrés en ennemis dans le lieu (groupes postés) : jamais repris en faune.
static func enemy_models(target: Node) -> Array[String]:
	var out: Array[String] = []
	var field := target.get_node_or_null("Rencontres")
	if field == null:
		return out
	for model: CharacterModel in field.find_children("*", "CharacterModel", true, false):
		if not model.id in out:
			out.append(model.id)
	return out


func _ready() -> void:
	var c := place.climate
	var tier := Graphics.tier if not Graphics.tier.is_empty() else "moyen"
	groups = catalog.plan(String(c.get("region", "")), place.layout.id, String(c.get("lieu", "")),
		String(c.get("moment", "")), c.get("meteo", []), tier, enemy_models(place))
	var seed := FaunaCatalog.seed_of(place.layout.id)
	var waters := FaunaSpots.waters(place.layout, catalog.water_surfaces)
	var shadows := catalog.shadows(tier)
	for i in groups.size():
		_build(groups[i], seed + i * 7919, waters, shadows, tier)
	voices = FaunaVoices.create(members, species_of, kind_of, seed)
	if voices != null:
		add_child(voices)
		if place.ambience != null:
			place.ambience.carried = voices.carried_files(species_of.values())


func _process(delta: float) -> void:
	var player := place.player.global_position if place.player != null else Vector3(INF, 0, INF)
	for m in members:
		if m is FaunaFlier:
			(m as FaunaFlier).advance(delta)
		else:
			m.call("advance", delta, player)
	if voices != null:
		voices.listen(delta, player)
	_sight_clock += delta
	if _sight_clock >= SIGHT_EVERY and not unseen.is_empty() and place.state != null:
		_sight_clock = 0.0
		for species in sighted(unseen, player, SIGHT):
			place.state.bestiary.note_fauna(species)
		for m: Node3D in unseen.keys():
			if place.state.bestiary.fauna.has(unseen[m]):
				unseen.erase(m)


## Espèces des corps [param bodies] (nœud → espèce) à moins de [param reach] m de [param at],
## à plat (un oiseau qui plane au-dessus compte).
static func sighted(bodies: Dictionary, at: Vector3, reach: float) -> Array[String]:
	var out: Array[String] = []
	for m: Node3D in bodies:
		var p := m.global_position
		if Vector2(p.x - at.x, p.z - at.z).length() <= reach and not out.has(bodies[m]):
			out.append(String(bodies[m]))
	return out


## Bêtes d'un enclos (`parc` de la règle : `centre`, `rayon`) : réparties dedans, elles n'en sortent pas.
static func penned(layout: RoomLayout, pen: Dictionary, count: int, seed: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var centre := Vector2(float(pen.centre[0]), float(pen.centre[1]))
	for k in count:
		var at := centre + Vector2.from_angle(TAU * k / count + float(seed % 7)) * float(pen.rayon) * 0.5
		out.append(Vector3(at.x, FaunaSpots.visible_ground(layout, at), at.y))
	return out


func _build(group: Dictionary, seed: int, waters: Array[Dictionary], shadows: bool,
		tier: String) -> void:
	var def: Dictionary = group.def
	var count := int(group.nombre)
	var layout := place.layout
	match String(group.genre):
		"bete":
			var aquatic := String(def.get("milieu", "sol")) == "eau"
			var gap := float(def.get("ecart", 2.0))
			var spots := FaunaSpots.water(layout, waters, count, float(def.get("profondeur", 0.6)),
				gap, seed) if aquatic else _herd(def, count, waters, seed)
			if group.has("parc"):
				spots = penned(layout, group.parc, count, seed)
			for k in spots.size():
				var beast := FaunaBeast.create(def, spots[k], seed + k, layout, shadows)
				# Bête d'enclos : masquée si le niveau passe à « bas » une fois le lieu bâti.
				if beast != null and group.has("parc"):
					beast.body.add_to_group(TrailDressing.DENSE_GROUP)
				_add(beast, group, true)
		"vol":
			for k in count:
				_add(FaunaFlier.create(def, FaunaSpots.sky_centre(layout, seed + k), seed + k),
					group, true)
		"volee":
			var spots := FaunaSpots.ground(layout, waters, FLOCK_SPOTS, FLOCK_BAND, FLOCK_GAP, seed)
			if not spots.is_empty():
				var flock := BirdFlock.create(def, spots, count, seed)
				flock.ground = func(at: Vector2) -> float: return FaunaSpots.visible_ground(layout, at)
				_add(flock, group)
		"nuee":
			var homes := FaunaSpots.swarm_homes(layout, waters, int(def.get("foyers", 2)),
				bool(def.get("pres_de_l_eau", false)), seed)
			if not homes.is_empty():
				_add(InsectSwarm.create(def, homes, count, seed), group)
		"poissons":
			var caps: Dictionary = catalog.tiers.get(tier, {})
			var schools := mini(FISH_SCHOOLS, int(caps.get("poissons", 1)))
			var spots := FaunaSpots.water(layout, waters, schools, 0.3, 8.0, seed)
			if not spots.is_empty():
				_add(FishSchool.create(def, spots, count, seed), group)


## Endroits d'un troupeau : un premier endroit hors du chemin, puis les autres autour de lui.
func _herd(def: Dictionary, count: int, waters: Array[Dictionary], seed: int) -> Array[Vector3]:
	var first := FaunaSpots.ground(place.layout, waters, 1, BEAST_BAND, 0.0, seed)
	if first.is_empty():
		return first
	var out: Array[Vector3] = [first[0]]
	var gap := float(def.get("ecart", 2.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for k in range(1, count):
		var a := rng.randf() * TAU
		var at := Vector2(first[0].x, first[0].z) + Vector2.from_angle(a) * gap * rng.randf_range(0.7, 1.2)
		out.append(Vector3(at.x, FaunaSpots.visible_ground(place.layout, at), at.y))
	return out


## Pose [param member] du groupe [param group] ; [param noted] : il a une fiche au bestiaire.
func _add(member: Node3D, group: Dictionary, noted: bool = false) -> void:
	if member == null:
		return
	add_child(member)
	members.append(member)
	species_of[member] = String(group.espece)
	kind_of[member] = String(group.genre)
	if noted:
		unseen[member] = String(group.espece)
