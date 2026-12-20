extends GutTest
## Le combat du jeu 2D, suite : armes tenues en main, parade de Kamé, colonne d'actions, corps adultes
## (découpé de test_combat_2d.gd pour rester sous 400 lignes).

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


func test_action_column_stays_on_the_right() -> void:
	# Direction du 17/12 : garder les commandes à droite et réserver leur place dans le cadre.
	var place := await _place()
	var field := _field(place)
	field.autoplay = false
	field.engage(field.group("soldats_porte"), "normal")
	await wait_physics_frames(6)
	var actions: ActionPanel = field.battle_scene.hud.actions
	assert_eq(actions.anchor_left, actions.anchor_right)
	assert_eq(actions.anchor_left, 1.0, "à droite aussi dans le jeu 2D")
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
		# Écart jugé à l'écran : un rang serré est sur deux profondeurs (lisibilité, M5).
		var metre := stage.camera.unproject_position(Vector3.RIGHT).x - stage.camera.unproject_position(Vector3.ZERO).x
		var seen: Array[float] = []
		for c in battle.fighters:
			var x := stage.figure(c.uid).position.x
			assert_lte(absf(x), stage.view_half_width() - BattleStage2D.EDGE + 0.01, "%s : %s dans l'écran" % [id, c.uid])
			var at := stage.camera.unproject_position(stage.figure(c.uid).global_position).x
			for other in seen:
				assert_gt(absf(other - at), 0.35 * metre, "%s : %s caché par un autre" % [id, c.uid])
			seen.append(at)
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
