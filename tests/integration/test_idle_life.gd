extends GutTest
## Vie du corps à l'arrêt ([IdleLife]) : les humains respirent au repos, la couche reste petite et
## s'éteint dans les clips de marche et de combat ; les bêtes n'en ont pas.

const HUMANS: Array[String] = ["alma", "sekou", "garde_essomba", "ndoumbe", "tidiane"]


func _pose(body: CharacterModel, bone_name: String) -> Quaternion:
	return body.skeleton.get_bone_pose_rotation(body.skeleton.find_bone("mixamorig_" + bone_name))


func _run(body: CharacterModel, seconds: float) -> void:
	var frames := int(seconds * 30.0)
	for i in frames:
		body.player.advance(1.0 / 30.0)
		body.life._process_modification_with_delta(1.0 / 30.0)


func test_humans_get_idle_life_and_beasts_do_not() -> void:
	for id in HUMANS:
		if not CharacterModel.has_model(id):
			continue
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_not_null(body.life, id + " : souffle posé")
	var wolf := CharacterModel.create("loup_gris")
	add_child_autofree(wolf)
	assert_null(wolf.life, "une bête n'a pas d'os Mixamo")


func test_breath_moves_the_chest_but_stays_small() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	body.life.phase = 0.0
	body.life.weight = 1.0
	body.player.pause()
	var seen_min := 10.0
	var seen_max := -10.0
	for i in 40:
		body.life._clock = 0.1 * i
		body.life._process_modification_with_delta(0.0)
		seen_min = minf(seen_min, body.life.last_breath)
		seen_max = maxf(seen_max, body.life.last_breath)
	assert_gt(seen_max - seen_min, deg_to_rad(1.0), "la poitrine bouge")
	assert_lt(seen_max, deg_to_rad(3.0), "souffle discret")
	assert_lt(seen_min, 0.0, "le souffle va et vient")


func test_inactive_in_walk_and_combat_clips() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	body.play("walk")
	_run(body, 1.0)
	assert_eq(body.life.target, 0.0, "pas de souffle ajouté à la marche")
	assert_almost_eq(body.life.weight, 0.0, 0.001)
	body.play("idle")
	_run(body, 1.0)
	assert_eq(body.life.target, 1.0, "souffle au repos")
	assert_gt(body.life.weight, 0.99)


func test_neighbours_do_not_breathe_in_step() -> void:
	var a := CharacterModel.create("alma")
	var b := CharacterModel.create("sekou")
	add_child_autofree(a)
	add_child_autofree(b)
	assert_ne(a.life.phase, b.life.phase, "phases différentes selon le personnage")


func test_kame_breathes_only_when_standing() -> void:
	var kame := KameModel.new()
	add_child_autofree(kame)
	assert_not_null(kame.life, "souffle posé sur Kamé")
	kame.animate(0.0, 0.0, 1.0 / 60.0)
	assert_eq(kame.life.external, 1.0, "à l'arrêt : souffle")
	kame.animate(4.0, 0.0, 1.0 / 60.0)
	assert_eq(kame.life.external, 0.0, "en course : rien")
