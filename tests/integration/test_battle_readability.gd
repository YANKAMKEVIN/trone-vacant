extends GutTest
## Lot A6 « lisibilité » : dans le plan de base, aucun ennemi n'est caché derrière un autre, et
## les plaques de noms ne se touchent pas.

const SPEED: float = 60.0
const ENCOUNTERS: Array[String] = ["essai_gardes", "ch5_falaises", "ch5_massamba", "ch9_mangrove_2",
	"ch4_siege_2", "ch6_camp_torches"]


func _scene(encounter: String) -> BattleScene:
	var scene := BattleScene.create(encounter, 3, "avantage", false, SPEED)
	add_child_autofree(scene)
	return scene


## Silhouette de [param uid] à l'écran (des pieds à la tête, largeur d'épaules).
func _silhouette(scene: BattleScene, uid: String) -> Rect2:
	var f := scene.stage.figure(uid)
	var cam := scene.stage.camera
	var h := float(f.get_meta("taille", 1.6))
	var right := cam.global_basis.x * 0.25
	var pts: Array[Vector2] = []
	for p in [f.global_position - right, f.global_position + right,
			f.global_position + Vector3.UP * h - right, f.global_position + Vector3.UP * h + right]:
		pts.append(cam.unproject_position(p))
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r


func test_no_enemy_hides_behind_another() -> void:
	for id in ENCOUNTERS:
		var scene := _scene(id)
		await wait_physics_frames(3)
		var shown: Array = []
		for c in scene.battle.side_of(Combatant.ENEMY):
			if c.active and scene.stage.figure(c.uid) != null:
				shown.append(c)
		for a in shown.size():
			for b in range(a + 1, shown.size()):
				var ra := _silhouette(scene, shown[a].uid)
				var rb := _silhouette(scene, shown[b].uid)
				var cover := ra.intersection(rb).get_area() / minf(ra.get_area(), rb.get_area())
				assert_lt(cover, 0.45, "%s : %s et %s se cachent" % [id, shown[a].uid, shown[b].uid])
		scene.queue_free()
		await wait_physics_frames(1)


## Défaut relevé (Reportés) : « Porte-brandonGarde d'Essomba A », deux noms collés côte à côte.
func test_enemy_plates_never_touch() -> void:
	for id in ENCOUNTERS:
		var scene := _scene(id)
		await wait_physics_frames(4)
		scene.hud._process(0.0)  # placement avec la taille actuelle des plaques (une plaque qui
		# grandit d'une image à l'autre faisait échouer l'essai une fois sur quatre)
		var rects: Array[Rect2] = []
		for plate: EnemyPlate in scene.hud._plates.values():
			if plate.visible:
				rects.append(plate.card_rect())  # le fond visible (la zone au-dessus est transparente)
				# fond sur le contenu seul : pas de grand cadre vide au-dessus du nom
				assert_true(plate.get_theme_stylebox("normal") is StyleBoxEmpty, "%s : zone à toucher sans fond" % id)
				assert_lt(plate.card.size.y, plate.size.y + 0.5, "%s : le fond suit le contenu" % id)
		for a in rects.size():
			for b in range(a + 1, rects.size()):
				var side := BattleHud.PLATE_GAP / 2.0 - 1.0
				assert_false(rects[a].grow_individual(side, 0, side, 0).intersects(
					rects[b].grow_individual(side, 0, side, 0)), "%s : deux plaques se touchent" % id)
		scene.queue_free()
		await wait_physics_frames(1)


## Les personnages nommés qui ont leur modèle le portent en combat (ils prenaient le corps du
## capitaine d'Essomba : Modou, Kouassi et Bakary se ressemblaient tous).
func test_named_foes_wear_their_own_model() -> void:
	var combatants: Dictionary = BattleCatalog.shared().fighters
	for id in ["modou", "modou_embuscade", "modou_siege", "kouassi", "kouassi_siege", "bakary", "bakary_siege"]:
		var own: String = id.get_slice("_", 0)
		assert_eq(String((combatants[id] as Dictionary).get("figure", "")), own, id)
		assert_true(CharacterModel.has_model(own), "%s : modèle présent" % own)


## Le chiffre d'un coup (« Paralysie », dégâts) ne couvre jamais la plaque du combattant, et deux
## chiffres d'un même combattant ne se superposent pas (planche du Mac, lot 5 de la 2D).
func test_floating_text_stays_above_the_plate_and_stacks() -> void:
	var size := Vector2(120, 40)
	var plate := Rect2(Vector2(300, 150), Vector2(180, 50))
	var first := BattleHud.float_anchor(Vector2(390, 220), size, plate, 0)
	assert_false(Rect2(first, size).intersects(plate), "au-dessus de la plaque")
	assert_almost_eq(first.x + size.x / 2.0, 390.0, 0.01, "centré sur la tête")
	var second := BattleHud.float_anchor(Vector2(390, 220), size, plate, 1)
	assert_false(Rect2(second, size).intersects(Rect2(first, size)), "le deuxième monte d'un cran")
	var alone := BattleHud.float_anchor(Vector2(390, 220), size, Rect2(), 0)
	assert_eq(alone, Vector2(330, 180), "sans plaque : juste au-dessus de la tête")


func test_cancel_target_clears_turquoise_selection() -> void:
	var scene := _scene("essai_gardes")
	await wait_until(func() -> bool: return scene.hud.actions.visible, 5.0)
	scene.hud._on_command("frapper")
	var plates: Array = scene.hud._plates.values()
	assert_eq(plates.filter(func(p: EnemyPlate) -> bool: return p.selected).size(), 1)
	scene.hud._on_back()
	assert_eq(plates.filter(func(p: EnemyPlate) -> bool: return p.selected).size(), 0)


## Bogue de la PR 162 : pendant une défense, « SAUTEZ ! » et ses annonces couvraient la plaque
## d'un garde. En réaction, les plaques descendent sous les annonces.
func test_plates_stay_below_defense_cues() -> void:
	var scene := _scene("essai_gardes")
	await wait_physics_frames(4)
	scene.hud.reaction(true)
	await wait_physics_frames(2)
	for plate: EnemyPlate in scene.hud._plates.values():
		if plate.visible:
			assert_gte(plate.position.y, DefenseWindow.cue_bottom() - 0.5, "plaque sous les annonces")
	scene.hud.reaction(false)
	await wait_physics_frames(2)
	var tops: Array = scene.hud._plates.values().filter(func(p: EnemyPlate) -> bool: return p.visible) \
		.map(func(p: EnemyPlate) -> float: return p.position.y)
	assert_false(tops.is_empty())
