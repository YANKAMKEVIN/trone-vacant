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
		var rects: Array[Rect2] = []
		for plate: EnemyPlate in scene.hud._plates.values():
			if plate.visible:
				rects.append(Rect2(plate.position, plate.size))
		for a in rects.size():
			for b in range(a + 1, rects.size()):
				var side := BattleHud.PLATE_GAP / 2.0 - 1.0
				assert_false(rects[a].grow_individual(side, 0, side, 0).intersects(
					rects[b].grow_individual(side, 0, side, 0)), "%s : deux plaques se touchent" % id)
		scene.queue_free()
		await wait_physics_frames(1)


## Deux plaques voulues bord à bord (même hauteur) : la seconde s'écarte, les noms ne se collent plus.
func test_plates_side_by_side_are_stacked() -> void:
	var size := Vector2(200, 60)
	var placed: Array[Rect2] = [Rect2(Vector2(400, 300), size)]
	var at := BattleHud.place_plate(Vector2(600, 300), size, placed, 100.0)
	assert_false(Rect2(at, size).grow_individual(15, 0, 15, 0).intersects(placed[0]),
		"bord à bord : la seconde s'écarte")
	assert_lt(at.distance_to(Vector2(600, 300)), 40.0, "en bougeant le moins possible")
	var far := BattleHud.place_plate(Vector2(640, 300), size, placed, 100.0)
	assert_eq(far, Vector2(640, 300), "assez loin : elle reste à sa place")
	var low := BattleHud.place_plate(Vector2(560, 110), size, [Rect2(Vector2(400, 110), size)] as Array[Rect2], 100.0)
	assert_false(Rect2(low, size).grow_individual(15, 0, 15, 0).intersects(Rect2(Vector2(400, 110), size)),
		"contre la file des tours : elle s'écarte quand même (dessous ou à côté)")
	assert_gte(low.y, 100.0, "jamais sur la file des tours")


## Deux soldats proches : la seconde plaque monte au-dessus de la première plutôt que de
## descendre se poser sur la tête du soldat (vu sur S24, soldat B).
func test_crowded_plate_goes_up_not_onto_the_head() -> void:
	var size := Vector2(200, 60)
	var placed: Array[Rect2] = [Rect2(Vector2(500, 270), size)]
	var at := BattleHud.place_plate(Vector2(540, 290), size, placed, 100.0)
	assert_lte(at.y, 290.0, "elle ne descend pas sur la tête")
	assert_false(Rect2(at, size).grow_individual(15, 0, 15, 0).intersects(placed[0]), "sans chevaucher")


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
