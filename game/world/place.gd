class_name Place
extends Node3D
## Un lieu jouable : la salle construite depuis ses données, le joueur posé à la position de
## la partie, la caméra qui le suit, les commandes tactiles et les zones d'interaction.

signal flag_set(flag: String)
## Une scène de récit envoie Kamé ailleurs (étape « lieu ») : le démarrage change de lieu.
signal travel_requested(step: Dictionary)

## Drapeau qui garde l'éclairage du lieu en cours (fête, nuit, aube) : un état d'histoire, donc
## sauvegardé sans changer le format.
const LIGHTING_FLAG: String = "eclairage"

var layout: RoomLayout
var state: GameState
var player: Player
var camera_rig: FollowCamera
var stick: TouchStick
## Couche de tension du passage discret (null hors passage).
var tension: TensionLayer3D
var _steps_sound: String = ""
## Musique et foulées d'une région continue ; null ailleurs.
var score: RegionScore
var _step_phase: float = 0.0
## Récit du lieu : dialogues, choix, cinématiques, bouton contextuel ([StoryDirector]).
var story: StoryDirector
## Conditions du climat ([PlaceClimate]) ; vide pour un lieu sans climat.
var climate: Dictionary = {}
## Région et moment imposés au lancement (`--climat=`), vide sinon.
var climate_override: Dictionary = {}
## Ciel, soleil et météo d'un lieu en plein air ([ClimateSky]).
var sky: ClimateSky
## Le lointain : silhouettes, mer de nuages, repère, panorama ([FarScenery]) ; null sans lui.
var far: FarScenery
## Milieu sous les pieds : vitesse, course, guet ([ClimateGround]) ; null sans climat ni zone.
var ground: ClimateGround
## Ambiance sonore du climat ([AmbiencePlayer]) ; null sans climat ou en intérieur.
var ambience: AmbiencePlayer

## Feux des braseros (sons 3D) du lieu, éteints en fondu au départ ([method fade_out_sounds]).
var _fires: Array[AudioStreamPlayer3D] = []
## Foyer, forge et récolte du lieu ([CampLayer]).
var camp: CampLayer
## Table de la carte : voyage par destinations ([JourneyLayer], chapitre 12).
var journey: JourneyLayer
## Conseil de guerre et bataille de la plaine ([ArmyLayer], chapitre 14).
var army: ArmyLayer
## Plans de caméra du voyage : découverte à l'arrivée, regard vers le lieu suivant ([PlaceShots]).
var shots: PlaceShots
## Vrai quand une personne joue (pas le bot, ni un test, ni une capture) : les plans du voyage
## se jouent ([PlaceShots]).
var shots_enabled: bool = false
## Bannières levées du lieu ([BannerPoles]) ; null s'il n'en a pas.
var banners: BannerPoles
## Compagnons qui suivent le héros ([PartyFollowers]) ; null s'il est seul.
var followers: PartyFollowers
## Passages du lieu offerts au bouton d'action ([GestureLayer]) ; null sans passage.
var gestures: GestureLayer
## Aides des premières minutes et sceau de sauvegarde ([CoachLayer]).
var coach: CoachLayer
## Faune ambiante d'un lieu en plein air ([FaunaLayer]) ; null en intérieur.
var fauna: FaunaLayer
## Habitants, troupeaux, voiliers et sons placés ([VillageLife]) ; null sans données.
var life: VillageLife


## Construit le lieu de [param game_state] ; rend null si ses données sont absentes.
static func create(game_state: GameState) -> Place:
	var room := RoomLayout.load_place(game_state.place, str(game_state.flags.get(LIGHTING_FLAG, "")))
	if room.id.is_empty():
		push_error("Lieu inconnu : %s" % game_state.place)
		return null
	var place := Place.new()
	place.name = "Lieu"
	place.layout = room
	place.state = game_state
	return place


func _ready() -> void:
	var problems: Array[String] = []
	var wanted := PlaceClimate.with_saved_moment(climate_override, state.moment)
	climate = PlaceClimate.conditions(ClimateCatalog.shared(), layout.data.get("climat", {}),
		wanted, state.flags, problems)
	for problem in problems:
		push_warning("Climat de %s : %s" % [layout.id, problem])
	var outdoor := not climate.is_empty() and not bool(climate.interieur)
	RoomBuilder.build(layout, self)
	RoomLighting.build(layout, self, outdoor, str(climate.get("moment", "")))
	VillageGlow.build(layout, self, str(climate.get("moment", "")))
	TorchFlames.build(layout, self, str(climate.get("moment", "")))
	BakedLight.attach(layout, self, str(climate.get("moment", "")))
	RoomReflections.attach(layout, self, outdoor)
	# Aplats des zones : banc d'essai et lieux en volumes ; un lieu tracé montre son vrai sol.
	if not layout.has_relief():
		ZonePatches.build(layout.data.get("zones_climat", []), self)
	if outdoor:
		sky = ClimateSky.create(climate, Graphics.tier)
		add_child(sky)
		KitWind.set_sky(sky.profile)
		RunningWater.rain(get_node_or_null("Salle/EauVive"), sky.profile.effets)
		PlaceOutside.tune(layout, self, sky.profile.brouillard_couleur)
		far = FarScenery.create(layout.data, sky.profile)
		if far != null:
			add_child(far)
			FarEdge.build(layout, far, far)
	# Le héros suit l'histoire (drapeau « heros ») : son équipe et son modèle ([HeroSwitch]).
	HeroSwitch.sync(state)
	player = Player.new()
	player.name = "Joueur"
	player.hero = state.party.chief
	var start := state.position if state.position != Vector3.ZERO else layout.spawn
	# Lieu tracé : Kamé arrive posé sur le sol (une scène donne seulement x et z).
	if layout.has_relief():
		start.y = layout.ground_y(start.x, start.z) + 0.02
	player.position = start
	player.sprint_allowed = layout.region != null and player.hero == "kame"
	player.wind_run = bool(state.flags.get("deblocage.vent", false))
	player.set_facing(state.yaw if state.position != Vector3.ZERO else layout.spawn_yaw)
	player.swim.rules.set_zones(layout.data.get("zones", []),
		layout.ground_y if layout.has_relief() else Callable())
	add_child(player)
	if sky != null:
		sky.follow(player)
		ambience = AmbiencePlayer.create(climate)
		add_child(ambience)
	ground = ClimateGround.create(self)
	if ground != null:
		add_child(ground)
	if layout.region != null:
		var grass := RegionGrass.new()
		grass.setup(layout.region, (load(str(layout.data.sol)) as Texture2D).get_image(), player, layout.data.get("herbes", {}))
		add_child(grass)
	followers = PartyFollowers.attach(self)
	RegionRescue.attach(self)
	camera_rig = FollowCamera.new()
	camera_rig.name = "CameraSuiveuse"
	camera_rig.target = player
	camera_rig.open_air = outdoor
	camera_rig.wide = layout.region != null
	camera_rig.height_scale = FollowCamera.height_scale_for(player.hero)
	add_child(camera_rig)
	camera_rig.snap()
	_arrival_look(start)
	if followers != null:
		followers.snap()  # hors du regard de la caméra, qui vient d'arriver
	player.gesture_began.connect(func(kind: String) -> void:
		camera_rig.begin_passage(kind, Settings.values.switch("mouvements_reduits")))
	player.gesture_ended.connect(func(_kind: String) -> void: camera_rig.end_passage())
	shots = PlaceShots.attach(self)
	var layer := CanvasLayer.new()
	layer.name = "Commandes"
	add_child(layer)
	stick = TouchStick.new()
	stick.camera = camera_rig
	layer.add_child(stick)
	player.stick = stick
	story = StoryDirector.new()
	story.name = "Recit"
	story.setup(self)
	add_child(story)
	camp = CampLayer.attach(self)
	journey = JourneyLayer.attach(self)
	army = ArmyLayer.attach(self)
	if StealthField.attach(self):
		tension = TensionLayer3D.attach(self)
	_build_interactions()
	FindSpots.attach(self)
	gestures = GestureLayer.attach(self)
	banners = BannerPoles.attach(self)
	StoryFires.attach(self)
	HingedLeaves.attach(self)
	EncounterField.attach(self)
	# Après les rencontres : une bête déjà postée en ennemi n'est pas reprise en faune.
	fauna = FaunaLayer.attach(self)
	life = VillageLife.attach(self)
	RegionEnergy.attach(self)
	RegionWater.attach(self)
	score = RegionScore.attach(self)
	coach = CoachLayer.attach(self)
	_build_sounds()


## `regard_arrivee` du lieu {deg, depuis [x, z], rayon} : qui arrive là voit d'abord ce que le lieu a de haut.
func _arrival_look(start: Vector3) -> void:
	var look: Dictionary = layout.data.get("regard_arrivee", {})
	if look.is_empty() or absf(wrapf(player.facing, -PI, PI)) > 0.6:
		return
	if Vector2(start.x, start.z).distance_to(Vector2(look.depuis[0], look.depuis[1])) <= float(look.rayon):
		camera_rig.look_up(float(look.deg))


## Pose le héros, ses compagnons et la caméra en [param at] (x, z), dans le même lieu.
func put_hero(at: Vector2, yaw: float) -> void:
	player.global_position = Vector3(at.x, layout.ground_y(at.x, at.y) + 0.02, at.y)
	player.velocity = Vector3.ZERO
	player.set_facing(yaw)
	camera_rig.snap()
	if followers != null:
		followers.snap()


func _physics_process(delta: float) -> void:
	player.camera_yaw = camera_rig.yaw
	state.play_time += delta
	_play_steps()


## Distance de guet d'un groupe qui voit à [param base] mètres d'ordinaire, selon le milieu
## et la météo autour de Kamé ([ClimateGround]).
func watch_range(base: float) -> float:
	return ground.watch_range(base) if ground != null else base


## Recopie le monde dans [param target] (appelé par `Saves` avant d'écrire).
func capture(target: GameState) -> void:
	target.place = layout.id
	target.position = player.global_position
	target.yaw = player.facing


func _build_interactions() -> void:
	for zone: Dictionary in layout.data.get("interactions", []):
		var area := Area3D.new()
		area.name = "Interaction_" + str(zone.get("id", "?"))
		var at: Array = zone.position
		area.position = Vector3(at[0], 1.0 + layout.ground_y(at[0], at[1]), at[1])
		var shape := CylinderShape3D.new()
		shape.radius = zone.get("radius", 1.0)
		shape.height = 2.0
		var collider := CollisionShape3D.new()
		collider.shape = shape
		area.add_child(collider)
		var flag: String = zone.get("flag", "")
		area.body_entered.connect(_on_zone_entered.bind(flag))
		add_child(area)


func _on_zone_entered(body: Node3D, flag: String) -> void:
	if body != player or flag.is_empty() or state.flags.get(flag, false):
		return
	state.flags[flag] = true
	flag_set.emit(flag)


## Musique du lieu, feu des braseros (sons 3D) et pas du joueur ([AudioCatalog]).
func _build_sounds() -> void:
	Audio.on_place(layout.id, climate, str(state.flags.get(LIGHTING_FLAG, "")))
	_steps_sound = Audio.catalog.place_steps(layout.id)
	for torch: Dictionary in layout.data.get("torches", []):
		if not torch.get("flame", true):
			continue
		var fire := Audio.make_player_3d("brasero")
		if fire == null:
			continue
		var at: Array = torch.position
		fire.name = "FeuBrasero%d" % get_child_count()
		fire.position = Vector3(at[0], at[1], at[2])
		add_child(fire)
		_fires.append(fire)


## Départ du lieu (voyage) : ambiance, eaux (couche « milieu ») et feux s'éteignent en
## [param seconds], la durée du voile ; la musique se fond vers celle du lieu d'arrivée (1,2 s).
func fade_out_sounds(seconds: float) -> void:
	if ambience != null:
		ambience.fade_out(seconds)
	if tension != null:
		tension.fade_out(seconds)
	SoundFade.fade(_fires, seconds)


func _play_steps() -> void:
	var phase := player.model.phase if player.model != null else 0.0
	var crossed := Audio.catalog.steps_between(_step_phase, phase)
	_step_phase = phase
	if crossed > 0 and not _steps_sound.is_empty() \
			and player.ground_speed() >= Audio.catalog.steps_min_speed():
		var here := score.step_sound(player.global_position) if score != null else ""
		Audio.play_sound_at(here if not here.is_empty() else _steps_sound, player)
		if score != null:
			score.stride(player.global_position, player.ground_speed())
