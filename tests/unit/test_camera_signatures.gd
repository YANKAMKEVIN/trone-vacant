extends GutTest
## Point 22 du programme combat : chaque pilote d'attaque a sa propre signature de caméra.
## Deux pilotes ne partagent jamais exactement le même plan (recul, hauteur, côté).

const PATH := "res://data/battle/mises_en_scene.json"
## Plans des pilotes adultes (lance, sabre, masse, projections) ; « large » est le plan par défaut.
const PILOTS: Array[String] = ["duel_lance", "duel_percee", "duel_balayage", "masse_poids",
	"masse_fracas", "masse_tambour", "sabre_croise", "projection_garde", "projection_cercle"]


func _cameras() -> Dictionary:
	return DataFile.load_dict(PATH).cameras


func test_every_pilot_camera_exists_and_is_complete() -> void:
	var cameras := _cameras()
	for id in PILOTS:
		assert_true(cameras.has(id), "plan manquant : %s" % id)
		for key in ["part", "recul", "hauteur", "cote"]:
			assert_true(cameras[id].has(key), "%s : « %s » manquant" % [id, key])


func test_no_two_pilots_share_the_same_framing() -> void:
	var cameras := _cameras()
	var seen := {}
	for id in PILOTS:
		var c: Dictionary = cameras[id]
		var key := "%s/%s/%s" % [c.recul, c.hauteur, c.cote]
		assert_false(seen.has(key), "%s et %s ont le même cadrage" % [id, seen.get(key, "")])
		seen[key] = id


func test_weapon_families_keep_a_recognisable_distance() -> void:
	var cameras := _cameras()
	# Contact rapproché de profil (masse, sabre) contre plans plus larges (lance, projections).
	for id in ["masse_poids", "masse_fracas", "masse_tambour", "sabre_croise"]:
		assert_lt(float(cameras[id].recul), 2.0, "%s : plan serré" % id)
		assert_gt(float(cameras[id].cote), 2.0, "%s : vu de côté" % id)
	for id in ["projection_garde", "projection_cercle"]:
		assert_gt(float(cameras[id].recul), 5.0, "%s : plan large de projection" % id)


## Point 17 : les pouvoirs célestes (foudre) se voient en contre-plongée, d'un plan réel.
func test_sky_powers_are_framed_from_below() -> void:
	var data := DataFile.load_dict(PATH)
	assert_eq(String(data.familles.foudre.camera), "ciel")
	var camera := Camera3D.new()
	autofree(camera)
	camera.transform = Transform3D(Basis(), Vector3(-6, 2.2, -3)).looking_at(Vector3.UP * 0.9)
	var staging := BattleStaging.new()
	staging.data = data
	var cam := BattleCamera.new(camera, staging)
	var focus := Vector3(2, 0, 0)
	for id in ["ciel", "cible"]:
		var xf := cam.frame(staging.camera_shot(id), focus)
		var forward := -xf.basis.z
		if id == "ciel":
			assert_lt(xf.origin.y, focus.y + float(data.cameras.ciel.vise), "caméra sous le point visé")
			assert_gt(forward.y, 0.05, "le plan regarde vers le haut")
		else:
			assert_lt(forward.y, 0.0, "les autres plans restent en plongée légère")


## Point 17, l'autre moitié : la chute décisive se voit en plongée franche.
func test_decisive_fall_is_framed_from_above() -> void:
	var data := DataFile.load_dict(PATH)
	var camera := Camera3D.new()
	autofree(camera)
	camera.transform = Transform3D(Basis(), Vector3(-6, 2.2, -3)).looking_at(Vector3.UP * 0.9)
	var staging := BattleStaging.new()
	staging.data = data
	var cam := BattleCamera.new(camera, staging)
	var xf := cam.frame(staging.camera_shot("chute"), Vector3(2, 0, 0))
	assert_gt(xf.origin.y, 3.0, "caméra haute")
	assert_lt((-xf.basis.z).y, -0.5, "regard nettement vers le sol")


## Point 82 : la victoire montre les vainqueurs de profil, à hauteur d'homme.
func test_victory_shot_is_a_low_profile_on_the_winners() -> void:
	var data := DataFile.load_dict(PATH)
	var camera := Camera3D.new()
	autofree(camera)
	camera.transform = Transform3D(Basis(), Vector3(-6, 2.2, -3)).looking_at(Vector3.UP * 0.9)
	var staging := BattleStaging.new()
	staging.data = data
	var cam := BattleCamera.new(camera, staging)
	var focus := Vector3(-2, 0, 0)
	var xf := cam.frame(staging.camera_shot("victoire"), focus)
	assert_lt(xf.origin.y, 1.8, "à hauteur d'homme")
	assert_lt(absf((-xf.basis.z).y), 0.15, "regard presque horizontal")
	var to_home := Vector3(camera.position.x - focus.x, 0, camera.position.z - focus.z).normalized()
	var to_cam := Vector3(xf.origin.x - focus.x, 0, xf.origin.z - focus.z).normalized()
	assert_lt(absf(to_home.dot(to_cam)), 0.5, "de côté, pas dans le dos des vainqueurs")


## Point 30 : plusieurs cibles font quitter un plan serré pour le plan de groupe.
func test_group_actions_leave_close_shots_for_the_group_shot() -> void:
	var staging := BattleStaging.new()
	staging.data = DataFile.load_dict(PATH)
	assert_eq(staging.group_camera("cible", 1), "cible", "une cible : plan serré gardé")
	assert_eq(staging.group_camera("cible", 3), "zone")
	assert_eq(staging.group_camera("epaule", 2), "zone")
	assert_eq(staging.group_camera("ciel", 3), "ciel", "la contre-plongée reste")
	assert_eq(staging.group_camera("sabre_croise", 2), "sabre_croise", "les profils des duels restent")
	assert_true(staging.data.cameras.has(String(staging.data.groupe.camera)))
