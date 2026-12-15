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


func test_fatou_fights_with_her_knife_in_hand() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	var sprite := field.battle_scene.stage.figure("fatou").get_node("Peint") as Sprite3D
	assert_eq(sprite.texture.resource_path, str(CombatPoses2D.sheet("fatou", "couteau").planche),
		"le couteau se voit dès la garde")


## Les soldats d'Essomba se battent lance en main (ils frappaient à mains nues).
func test_soldiers_fight_with_their_spear_in_hand() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	var stage := field.battle_scene.stage
	var seen := 0
	for uid: String in stage._figures:
		if not uid.begins_with("soldat"):
			continue
		var sprite := stage.figure(uid).get_node("Peint") as Sprite3D
		assert_eq(sprite.texture.resource_path, "res://assets/deux_d/figures/garde_lance.webp", uid)
		seen += 1
	assert_gt(seen, 0, "des soldats dans la rencontre")


## Contrôle du Mac : le détourage perçait la lame et les lèvres de Fatou (décor visible à travers).
## Aucun petit trou fermé dans ses gestes ; un vrai jour entre le bras et le corps est plus grand.
func test_fatou_knife_and_lips_are_solid() -> void:
	var img := (load(str(CombatPoses2D.sheet("fatou", "couteau").planche)) as Texture2D).get_image()
	var fw := img.get_width() / 6
	var fh := img.get_height() / 2
	for c in 6:
		var cell := img.get_region(Rect2i(c * fw, 0, fw, fh))
		for hole in _closed_holes(cell):
			assert_gt(hole, 150, "geste %d : trou fermé de %d px" % [c, hole])


## Contrôle du Mac : en parade, la pointe de la lance de Kamé avait disparu (tache effacée sans
## pointe repeinte). La lance dressée dépasse au-dessus de sa tête.
func test_kame_parry_keeps_its_spear_tip() -> void:
	var s := CombatPoses2D.sheet("kame", "lance")
	var img := (load(str(s.planche)) as Texture2D).get_image()
	var fw := img.get_width() / int(s.colonnes)
	var cell := img.get_region(Rect2i(int(s.gestes["parade"]) * fw, 0, fw, img.get_height() / 2))
	var used := cell.get_used_rect()
	assert_lt(used.position.y, 12, "la pointe monte jusqu'en haut de l'image")


## Tailles des zones transparentes fermées (non reliées au bord) de [param img].
func _closed_holes(img: Image) -> Array[int]:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var out: Array[int] = []
	for start in w * h:
		if seen[start] or img.get_pixel(start % w, start / w).a >= 0.5:
			continue
		var stack: Array[int] = [start]
		seen[start] = 1
		var size := 0
		var open := false
		while not stack.is_empty():
			var i: int = stack.pop_back()
			var x := i % w
			var y := i / w
			size += 1
			if x == 0 or y == 0 or x == w - 1 or y == h - 1:
				open = true
				continue
			for j: int in [i - 1, i + 1, i - w, i + w]:
				if not seen[j] and img.get_pixel(j % w, j / w).a < 0.5:
					seen[j] = 1
					stack.append(j)
		if not open:
			out.append(size)
	return out


func test_kame_fights_with_his_spear_in_hand() -> void:
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	field.engage(field.group("soldats_porte"), "normal")
	var stage := field.battle_scene.stage
	var sprite := stage.figure("kame").get_node("Peint") as Sprite3D
	var poses := CombatPoses2D.sheet("kame", "lance")
	assert_false(poses.is_empty(), "planche de la lance")
	assert_eq(sprite.texture.resource_path, str(poses.planche), "la lance se voit dès la garde")
	assert_eq(sprite.frame, 0, "garde, tourné vers l'ennemi")
	var impact := stage.play_clip("kame", "frappe_lance")
	assert_almost_eq(impact, CombatClips.impact_of("frappe_lance"), 0.001, "l'estoc tombe sur l'impact")
	assert_eq(sprite.frame, 1, "élan")
	var frame_h := sprite.texture.get_size().y / float(sprite.vframes)  # une ou deux lignes par sens
	assert_almost_eq(sprite.pixel_size * frame_h * float(poses.part_corps), Figure2D.height_m("kame"), 0.01,
		"même taille qu'en marche")


func test_held_thumb_does_not_drag_the_fight_backdrop() -> void:
	# Contrôle du 14/12 : pouce gardé sur le joystick au départ du combat, le héros caché continuait
	# d'avancer, la caméra suivait et le fond de combat glissait (526 px en 3 s).
	var place := await _place()
	var field := _field(place)
	field.autoplay = true
	place.stick.vector = Vector2(1, 0)
	field.engage(field.group("soldats_porte"), "normal")
	var hero_before := place.hero.position
	var camera_before := place.camera.position
	await wait_physics_frames(30)
	assert_eq(place.hero.position, hero_before, "le héros caché ne marche pas")
	assert_eq(place.camera.position, camera_before, "la caméra est figée devant le fond de combat")
	assert_eq(place.stick.vector, Vector2.ZERO, "le joystick est relâché")


func test_action_column_sits_between_the_fighters() -> void:
	# Retour du 14/12 : la colonne FRAPPER / TECHNIQUES / POSTURE / OBJETS, à droite, cachait le second
	# ennemi et sa barre de vie : en 2D elle se pose au centre, entre les combattants.
	var place := await _place()
	var field := _field(place)
	field.autoplay = false
	field.engage(field.group("soldats_porte"), "normal")
	await wait_physics_frames(6)
	var actions: ActionPanel = field.battle_scene.hud.actions
	assert_eq(actions.anchor_left, 0.5)
	assert_eq(actions.anchor_right, 0.5)
	var docked := ActionPanel.new()
	autofree(docked)
	docked.dock(1.0, 16.0)
	assert_eq(docked.anchor_left, 1.0, "en 3D, toujours à droite")


## Défaut vu le 14/12 : dans la forêt, le second éclaireur était à moitié hors de l'écran.
func test_every_fighter_stands_inside_the_screen() -> void:
	var frame: Dictionary = MapLayout2D.load_place("foret_brumes").data.fond_combat
	for id: String in ["prologue_jardins", "ch1_eclaireurs_1", "ch1_eclaireurs_2", "ch1_eclaireurs_3", "ch1_loups",
			"ch2_loups", "ch4_siege_2"]:
		var stage := BattleStage2D.new()
		stage.frame_for(frame)
		add_child_autofree(stage)
		var battle := Battle.create(BattleCatalog.shared(), id, 1)
		stage.build(battle)
		var seen: Array[float] = []
		for c in battle.fighters:
			var x := stage.figure(c.uid).position.x
			assert_lte(absf(x), stage.view_half_width() - BattleStage2D.EDGE + 0.01, "%s : %s dans l'écran" % [id, c.uid])
			for other in seen:
				assert_gt(absf(other - x), 0.35, "%s : %s caché par un autre" % [id, c.uid])
			seen.append(x)
		gut.p("%s %s" % [id, seen])


func test_hero_fights_with_his_grown_up_body_after_the_leap() -> void:
	# Défaut vu le 14/12 : au chapitre 2, Kamé marchait adulte et se battait enfant.
	var before: Dictionary = HeroNames.flags
	for grown: bool in [false, true]:
		HeroNames.flags = {"chapitre1.fini": grown}
		var scene := BattleScene.create("ch2_loups", 1, "normal", true, 4.0)
		var stage := BattleStage2D.new()
		add_child_autofree(stage)
		stage.build(scene.battle)
		var kame: Combatant = scene.battle.side_of(Combatant.ALLY)[0]
		var body := stage.figure(kame.uid)
		var paint := body.find_child("Peint", true, false) as Sprite3D
		assert_string_contains(paint.texture.resource_path, "kame_adulte" if grown else "kame_lance")
		assert_almost_eq(float(body.get_meta("taille")), 1.78 if grown else 1.35, 0.2)
		scene.free()
	HeroNames.flags = before


func test_enemies_stay_clear_of_defense_buttons() -> void:
	# QA 2D du 16/12 : le dernier ennemi du rang de droite disparaissait derrière le bouton PARADE.
	var frame: Dictionary = MapLayout2D.load_place("foret_brumes").data.fond_combat
	for id: String in ["ch1_eclaireurs_3", "ch1_loups", "ch2_loups", "ch4_siege_2"]:
		var stage := BattleStage2D.new()
		stage.frame_for(frame)
		add_child_autofree(stage)
		stage.build(Battle.create(BattleCatalog.shared(), id, 1))
		for uid: String in stage._figures:
			var x := stage.figure(uid).position.x
			assert_lte(x, stage.view_half_width() * BattleStage2D.UI_RIGHT_SHARE + 0.01, "%s : %s sous les boutons de défense" % [id, uid])
