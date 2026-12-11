extends GutTest
## Cadrage du combat vu de près (lot A1) : caméra basse derrière le héros, au tiers gauche,
## les ennemis devant lui à gauche de la colonne d'actions, et plus près au tour d'un allié.
## Critères du lot sur le S24 : les personnages font au moins un tiers de la hauteur.

const S24: float = 2340.0 / 1080.0
const WIDE: float = 16.0 / 9.0

var spec: Dictionary


func before_each() -> void:
	spec = BattleSettings.presentation()["camera"]


## Les places du terrain ([method BattleStage.layout]) : alliés vers −x, ennemis vers +x.
func _field(allies: int, enemies: int) -> Dictionary:
	var a: Array = []
	for i in allies:
		a.append(BattleFraming.body(Vector3(-2.1 - 0.9 * i, 0, 1.2 - 1.4 * i), 1.5))
	var e: Array = []
	var rows := ["avant", "avant", "arriere", "arriere"]
	var counts := {"avant": 0, "arriere": 0}
	for i in enemies:
		var back: bool = rows[i] == "arriere"
		var k: int = counts[rows[i]]
		e.append(BattleFraming.body(Vector3(2.1 + 0.9 * k + (1.6 if back else 0.0), 0,
			(-0.4 if back else 1.4) - k * 1.4), 1.8))
		counts[rows[i]] += 1
	return {"allies": a, "enemies": e}


func _base(f: Dictionary, aspect: float) -> Transform3D:
	var a: Array = f["allies"]
	return BattleFraming.base(a[0], a.slice(1, 2), f["enemies"], spec, aspect)


func test_base_shot_is_low_behind_the_hero_on_the_left_third() -> void:
	for aspect in [S24, WIDE]:
		for counts in [[2, 3], [1, 1], [2, 2], [3, 2], [2, 4]]:
			var f := _field(counts[0], counts[1])
			var xf := _base(f, aspect)
			var hero: Dictionary = f["allies"][0]
			var at := BattleFraming.on_screen(xf, spec["champ"], aspect,
				(hero["pieds"] as Vector3) + Vector3.UP * 1.0)
			var label := "%s alliés, %s ennemis, %.2f" % [counts[0], counts[1], aspect]
			assert_between(at.x, 0.2, 0.48, "%s : le héros tient la gauche (%.2f)" % [label, at.x])
			assert_lt(xf.origin.x, (hero["pieds"] as Vector3).x, label + " : la caméra est derrière lui")
			assert_lt(xf.origin.y, 2.6, label + " : la caméra est basse")
			assert_true(BattleFraming.fits(xf, spec["champ"], aspect, hero, (f["allies"] as Array).slice(1, 2),
				f["enemies"], spec), label + " : tout le monde tient dans le cadre")


func test_hero_fills_a_third_of_the_height_on_the_s24() -> void:
	for counts in [[2, 3], [1, 1], [2, 2], [3, 3]]:
		var f := _field(counts[0], counts[1])
		var xf := _base(f, S24)
		var h := BattleFraming.screen_height(xf, spec["champ"], S24, f["allies"][0])
		assert_gt(h, 1.0 / 3.0, "%s contre %s : le héros fait %.2f de la hauteur" % [counts[0], counts[1], h])


func test_enemies_stay_left_of_the_action_column() -> void:
	var f := _field(2, 4)
	var xf := _base(f, S24)
	for e: Dictionary in f["enemies"]:
		var p := BattleFraming.on_screen(xf, spec["champ"], S24, (e["pieds"] as Vector3) + Vector3.UP)
		assert_lt(p.x, float(spec["cadre"]["droite_ennemis"]) + 0.001)


func test_turn_shot_comes_closer_to_the_actor() -> void:
	var f := _field(2, 3)
	var base := _base(f, S24)
	for ally: Dictionary in f["allies"]:
		var feet: Vector3 = ally["pieds"]
		var xf := BattleFraming.turn(ally, f["enemies"], spec, S24)
		assert_lt(xf.origin.distance_to(feet), base.origin.distance_to(feet) + 0.01,
			"la caméra se rapproche de celui qui agit")
		assert_gt(BattleFraming.screen_height(xf, spec["champ"], S24, ally), 0.4)
		var me := BattleFraming.on_screen(xf, spec["champ"], S24, feet + Vector3.UP)
		assert_between(me.x, 0.15, 0.5, "celui qui agit reste à gauche, les ennemis devant lui")


func test_the_camera_never_backs_past_its_limit() -> void:
	var s := spec.duplicate(true)
	s["recul_max"] = 3.0
	var f := _field(4, 4)
	var a: Array = f["allies"]
	var xf := BattleFraming.base(a[0], a.slice(1, 2), f["enemies"], s, S24)
	var flat := Vector2(xf.origin.x - (a[0]["pieds"] as Vector3).x, xf.origin.z - (a[0]["pieds"] as Vector3).z)
	assert_lt(flat.length(), 3.01, "une salle étroite borne le recul")


func test_a_point_behind_the_camera_is_off_screen() -> void:
	var xf := Transform3D(Basis(), Vector3.ZERO).looking_at(Vector3.RIGHT, Vector3.UP)
	var p := BattleFraming.on_screen(xf, 50.0, S24, Vector3.LEFT * 3.0)
	assert_lt(p.x, 0.0)
	var ahead := BattleFraming.on_screen(xf, 50.0, S24, Vector3.RIGHT * 3.0)
	assert_almost_eq(ahead, Vector2(0.5, 0.5), Vector2(0.001, 0.001))
