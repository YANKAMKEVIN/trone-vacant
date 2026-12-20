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
