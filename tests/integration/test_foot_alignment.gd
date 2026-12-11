extends GutTest
## Pieds droits (Kevin, 11 décembre : « ses pieds partent comme des palmes, comme un canard ») :
## les animations Mixamo de Kamé et de Sika ouvrent la pointe du pied de 13 à 29° ; le
## correcteur [FootAligner] la ramène à 6° au plus en marche et en course, sans faire glisser
## les pieds (test_kame_model) et sans toucher la pose de repos.
## Second défaut : en course, le pied lancé derrière se tend dans le prolongement du tibia et
## montre sa semelle comme une palme ; il est relevé à 45° au moins.

const DT: float = 1.0 / 60.0
const TOLERANCE_DEG: float = 1.5

var kame: KameModel


func _make(locomotion_path: String) -> KameModel:
	var body := KameModel.new()
	body.loco = Locomotion.from_data(DataFile.load_dict(locomotion_path))
	add_child_autofree(body)
	body.tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	return body


## Ouverture la plus forte et cheville la plus tendue (degrés) sur deux cycles à [param speed].
func _extremes(body: KameModel, speed: float) -> Vector2:
	var widest := -INF
	var tightest := INF
	for i in 150:
		body.animate(speed, 0.0, DT)
		body.tree.advance(DT)
		await get_tree().process_frame  # les correcteurs du squelette passent en fin d'image
		if i >= 30:
			widest = maxf(widest, maxf(body.feet.last_out_deg.x, body.feet.last_out_deg.y))
			tightest = minf(tightest, minf(body.feet.last_ankle_deg.x, body.feet.last_ankle_deg.y))
	return Vector2(widest, tightest)


func _widest_out(body: KameModel, speed: float) -> float:
	return (await _extremes(body, speed)).x


func test_kame_feet_point_forward_when_walking_and_running() -> void:
	kame = _make("res://data/player/locomotion.json")
	assert_not_null(kame.feet, "correcteur posé")
	var limit := float(kame.loco.data.pieds.ouverture_max_deg) + TOLERANCE_DEG
	for gait in Locomotion.GAITS:
		var widest := await _widest_out(kame, kame.loco.natural_speed(gait))
		assert_true(widest <= limit, "%s : pointe ouverte de %.1f° (max %.1f°)" % [gait, widest, limit])


func test_sika_feet_point_forward_too() -> void:
	var sika := _make("res://data/player/locomotion_sika.json")
	assert_not_null(sika.feet, "correcteur posé")
	var limit := float(sika.loco.data.pieds.ouverture_max_deg) + TOLERANCE_DEG
	for gait in Locomotion.GAITS:
		var widest := await _widest_out(sika, sika.loco.natural_speed(gait))
		assert_true(widest <= limit, "%s : pointe ouverte de %.1f°" % [gait, widest])


func test_adult_feet_point_forward_too() -> void:
	for path in ["res://data/player/locomotion_kame_adulte.json", "res://data/player/locomotion_alma_adulte.json"]:
		var adult := _make(path)
		assert_not_null(adult.feet, "correcteur posé")
		var limit := float(adult.loco.data.pieds.ouverture_max_deg) + TOLERANCE_DEG
		for gait in Locomotion.GAITS:
			var widest := await _widest_out(adult, adult.loco.natural_speed(gait))
			assert_true(widest <= limit, "%s %s : pointe ouverte de %.1f°" % [path, gait, widest])


func test_raw_animation_was_duck_footed() -> void:
	# Garde-fou : si un nouveau modèle n'a plus le défaut, ce test le dira (et le correcteur
	# pourra être retiré). Sans correction, la course ouvre la pointe de plus de 20°.
	kame = _make("res://data/player/locomotion.json")
	kame.feet.max_out_deg = 90.0
	var widest := await _widest_out(kame, kame.loco.natural_speed("run"))
	assert_true(widest > 20.0, "course brute : %.1f°" % widest)


func test_foot_kicked_back_is_not_a_flipper() -> void:
	for path in ["res://data/player/locomotion.json", "res://data/player/locomotion_sika.json",
			"res://data/player/locomotion_kame_adulte.json", "res://data/player/locomotion_alma_adulte.json"]:
		var body := _make(path)
		var limit := float(body.loco.data.pieds.cheville_min_deg) - TOLERANCE_DEG
		var tightest := (await _extremes(body, body.loco.natural_speed("run"))).y
		assert_true(tightest >= limit, "%s : pied tendu à %.1f° (min %.1f°)" % [path, tightest, limit])


func test_raw_run_kicks_a_pointed_foot() -> void:
	kame = _make("res://data/player/locomotion.json")
	kame.feet.min_ankle_deg = 0.0
	var tightest := (await _extremes(kame, kame.loco.natural_speed("run"))).y
	assert_true(tightest < 35.0, "course brute : pied tendu à %.1f°" % tightest)


func test_idle_pose_is_left_alone() -> void:
	kame = _make("res://data/player/locomotion.json")
	await _widest_out(kame, 0.0)
	assert_eq(kame.feet.influence, 0.0, "au repos, la pose d'origine")


func test_companions_get_straight_feet_only_when_walking() -> void:
	var alma := CharacterModel.create("alma")
	add_child_autofree(alma)
	assert_not_null(alma.feet, "Alma (Mixamo) : correcteur posé")
	alma.play("walk")
	assert_eq(alma.feet.influence, 1.0, "en marche")
	alma.play("talk")
	assert_eq(alma.feet.influence, 0.0, "en parlant : pose d'origine")
	var wolf := CharacterModel.create("loup_gris")
	add_child_autofree(wolf)
	assert_null(wolf.feet, "le loup (squelette maison) n'a pas de correcteur")
