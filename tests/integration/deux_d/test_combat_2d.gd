extends GutTest
## Le combat du jeu 2D ([EncounterField2D], [BattleStage2D]) : le combat du récit des jardins
## (soldats de la porte) se joue avec la logique du 3D, des corps peints debout et le lieu
## voilé derrière ; à la victoire, le drapeau du combat est posé et l'exploration revient.

const FLAGS: Dictionary = {"eclairage": "nuit", "prologue.en_cours": true}


func _place(flags: Dictionary = FLAGS) -> Place2D:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.flags = flags.duplicate()
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _field(place: Place2D) -> EncounterField2D:
	return place.get_node_or_null("Rencontres") as EncounterField2D


func test_gardens_offer_the_story_fight() -> void:
	var place := await _place()
	var field := _field(place)
	assert_not_null(field, "nœud Rencontres posé")
	assert_eq(str(field.group("soldats_porte").get("rencontre", "")), "prologue_jardins")
	assert_eq(field.group("inconnu"), {})


func test_beaten_group_is_not_offered_again() -> void:
	var flags := FLAGS.duplicate()
	flags[EncounterField.flag_of("soldats_porte")] = true
	var place := await _place(flags)
	assert_eq(_field(place).group("soldats_porte"), {})


func test_out_of_prologue_the_gardens_have_no_fight() -> void:
	var place := await _place({"eclairage": "nuit"})
	assert_eq(_field(place).group("soldats_porte"), {})


func test_fight_paints_fighters_and_veils_the_place() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	assert_true(field.busy)
	assert_false(place.hero.visible, "Kamé s'efface")
	var behind := place.get_node_or_null("FondCombat") if field.backdrop().has("image") else place.get_node_or_null("Voile")
	assert_not_null(behind, "le lieu est voilé, ou remplacé par son fond de combat peint")
	var stage := field.battle_scene.stage
	assert_true(stage is BattleStage2D)
	for c in field.battle_scene.battle.fighters:
		var body := stage.figure(c.uid)
		assert_not_null(body.find_child("Peint", true, false), "%s : corps peint" % c.uid)
		assert_gt(float(body.get_meta("taille", 0.0)), 1.0)
	assert_true(field.battle_scene.director.cam.reduced_motion, "caméra fixe devant le décor peint")


func test_won_fight_sets_flag_and_brings_back_exploration() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	var outcome := [""]
	field.resolved.connect(func(_id: String, o: String) -> void: outcome[0] = o)
	field.engage(field.group("soldats_porte"), "normal")
	await wait_until(func() -> bool: return not outcome[0].is_empty(), 90.0)
	assert_eq(outcome[0], "victoire")
	assert_true(place.state.flags.get("combat.soldats_porte", false))
	assert_eq(place.state.flags.get("issue.soldats_porte", ""), "victoire")
	assert_false(field.busy)
	assert_true(place.hero.visible)
	await wait_physics_frames(2)
	assert_null(place.get_node_or_null("Voile"))


func test_painted_backdrop_replaces_the_veil_and_sets_the_camera() -> void:
	# Choix de Kevin du 12/12 (rendu B) : un fond peint à hauteur des corps, avec son plan de caméra ;
	# les corps prennent sa lumière et portent une ombre qui suit leur image.
	var place := await _place()
	var field := _field(place)
	place.layout.data["fond_combat"] = {"image": "res://assets/deux_d/lieux/jardins_fleuve/fond.webp",
		"camera": [0.0, 1.4, 7.0], "regard": [0.0, 1.0, 0.0], "champ": 38.0}
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	var rect := place.get_node_or_null("FondCombat") as TextureRect
	assert_not_null(rect, "le fond peint couvre l'écran")
	assert_null(place.get_node_or_null("Voile"))
	var stage := field.battle_scene.stage as BattleStage2D
	assert_eq(stage.camera_at, Vector3(0.0, 1.4, 7.0))
	assert_almost_eq(stage.camera_spec().get("champ", 0.0), 38.0, 0.001)
	var body := stage.figure("kame")
	var shade := body.get_node_or_null("OmbrePortee") as Sprite3D
	assert_not_null(shade, "ombre portée")
	var sprite := body.get_node("Peint") as Sprite3D
	sprite.frame = sprite.frame + 1
	assert_eq(shade.frame, sprite.frame, "l'ombre suit l'image du corps")
	assert_ne(sprite.modulate, Color.WHITE, "le corps prend la lumière du lieu")


## Demande de Kevin (14/12) : un corps en garde respire, un poteau non, et les pieds restent au sol.
func test_fighters_breathe_and_objects_do_not() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage({"id": "essai_poteau", "rencontre": "ch1_poteau"}, "normal")
	var stage := field.battle_scene.stage as BattleStage2D
	var breath := stage.get_node("Souffle") as BattleBreath2D
	var hero: Array[float] = []
	for i in 120:
		breath._process(0.05)
		for body: Sprite3D in stage.painted_bodies():
			if str(body.get_meta("figure")) == "kame":
				hero.append(body.scale.y)
				assert_almost_eq(body.position.y, 0.0, 0.001)
			else:
				assert_eq(body.scale.y, 1.0, "un objet ne respire pas")
	assert_lt(float(hero.min()), 0.99)
	assert_gt(float(hero.max()), 0.999)


## Contrôle du Mac (12/12) : l'ombre de Kamé était décollée de ses pieds. Couchée en tournant,
## la ligne des pieds de l'ombre partait en biais : un pied gardait son ombre, l'autre non. Elle
## est maintenant couchée en biais : ses pieds restent sur la ligne des pieds du corps (axe x du
## monde, face à la caméra), seul le haut file dans la direction de la lumière.
func test_cast_shadow_keeps_both_feet_under_the_body() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	var stage := field.battle_scene.stage as BattleStage2D
	for uid: String in ["kame"]:
		var body := stage.figure(uid)
		var shade := body.get_node("OmbrePortee") as Sprite3D
		var foot_line := shade.global_transform.basis.x.normalized()
		assert_almost_eq(foot_line.x, 1.0, 0.001, "%s : la ligne des pieds de l'ombre suit celle du corps" % uid)
		var up := shade.global_transform.basis.y
		var to: Array = stage.cast_shadow.get("vers", [-0.6, 0.8])
		var dir := Vector2(float(to[0]), float(to[1])).normalized()
		assert_almost_eq(Vector2(up.x, up.z).normalized().dot(dir), 1.0, 0.001, "%s : le haut file vers la lumière" % uid)
		assert_almost_eq(up.y, 0.0, 0.001, "%s : l'ombre reste au sol" % uid)
		var sprite := body.get_node("Peint") as Sprite3D
		assert_eq(shade.offset, sprite.offset, "%s : l'ombre part des pieds" % uid)
		assert_eq(shade.pixel_size, sprite.pixel_size, "%s : l'ombre a la taille du corps" % uid)


## Contrôle du Mac (12/12) : le poteau glissait tout debout jusqu'à Kamé pour le frapper. Le
## poteau et le mannequin restent plantés (« immobile » de leur profil) ; Kamé avance toujours.
func test_training_post_strikes_without_leaving_its_place() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage({"id": "essai_poteau", "rencontre": "ch1_poteau"}, "normal")
	var stage := field.battle_scene.stage as BattleStage2D
	var post := ""
	for c in field.battle_scene.battle.fighters:
		if c.base_id == "poteau":
			post = c.uid
	assert_ne(post, "", "le poteau est sur le terrain")
	assert_true(stage.rooted(post), "le poteau reste planté")
	assert_false(stage.rooted("kame"), "Kamé avance pour frapper")


func test_painted_body_stands_on_its_feet_at_real_height() -> void:
	var sprite := BattleStage2D.painted("kame", 1.35, BattleStage2D.ROW_ALLY)
	autofree(sprite)
	var frame_h := sprite.texture.get_size().y / float(sprite.vframes)
	assert_almost_eq(sprite.pixel_size * frame_h, 1.35, 0.001)
	var gap := Figure2D.foot_gap(sprite.texture, sprite.vframes)
	assert_almost_eq(sprite.offset.y, frame_h / 2.0 - gap, 0.01, "les pieds touchent le sol, sans le vide du bas de la case")
	assert_eq(sprite.frame, int(Figure2D.ROWS["droite"]) * sprite.hframes + Figure2D.rest_column("kame", "droite"),
		"Kamé regarde l'ennemi, à droite, en pose debout")


## Contrôle du Mac : l'adversaire de l'entraînement (poteau) était un bloc bleu. Le poteau et le
## mannequin de paille ont leur peinture, à leur taille réelle.
func test_training_targets_are_painted() -> void:
	for who in ["poteau", "mannequin_paille"]:
		var sprite := BattleStage2D.painted(who, 1.7, BattleStage2D.ROW_ENEMY)
		autofree(sprite)
		assert_ne(sprite.texture, BattleStage2D.silhouette(), "%s : peint" % who)
		var frame_h := sprite.texture.get_size().y / float(sprite.vframes)
		assert_almost_eq(sprite.pixel_size * frame_h, 1.7, 0.001, "%s : 1,7 m" % who)


func test_body_without_sheet_is_a_neutral_silhouette() -> void:
	var sprite := BattleStage2D.painted("personne_inconnue", 1.6, BattleStage2D.ROW_ENEMY)
	autofree(sprite)
	assert_eq(sprite.texture, BattleStage2D.silhouette())
	assert_almost_eq(sprite.pixel_size * sprite.texture.get_size().y, 1.6, 0.001)


func test_strike_shows_the_stride_then_the_victory_faces_the_camera() -> void:
	# Un combattant sans gestes peints garde la planche de marche (soldat privé de sa planche
	# de combat pour l'essai).
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	var stage := field.battle_scene.stage
	var uid := ""
	for key: String in stage._figures:
		if key != "kame" and key != "fatou":
			uid = key
			break
	var sprite := stage.figure(uid).get_node("Peint") as Sprite3D
	var who := str(sprite.get_meta("figure", ""))
	var walk := BattleStage2D.painted(who, 1.75, BattleStage2D.ROW_ENEMY)
	autofree(walk)
	sprite.remove_meta("planche_combat")
	sprite.texture = walk.texture
	sprite.hframes = walk.hframes
	sprite.vframes = walk.vframes
	sprite.frame = walk.frame
	var row := sprite.frame / sprite.hframes
	assert_eq(stage.play_clip(uid, "frappe"), -1.0, "sans gestes peints : temps communs")
	var cols := Figure2D.columns(who)
	assert_eq(sprite.hframes, cols, "la planche suit le nombre d'images de la fiche")
	assert_eq(sprite.frame, row * cols + Figure2D.stride_column(who))
	stage.play_clip(uid, "victoire")
	assert_eq(sprite.frame, int(Figure2D.ROWS["bas"]) * cols + Figure2D.rest_column(who, "bas"))
