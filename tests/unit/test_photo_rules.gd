extends GutTest
## Mode photo, logique pure : caméra bornée autour de Kamé, murs, zoom, inclinaison, flou selon
## le niveau, filtres de la palette, nom et dossier des images.

var r: PhotoRules


func before_each() -> void:
	r = PhotoRules.load_default()


func test_data_is_complete() -> void:
	assert_gt(float(r.settings.get("rayon", 0.0)), 0.0)
	assert_eq(r.filters()[0].id, "naturel", "le premier filtre ne change rien")
	assert_gte(r.filters().size(), 4)
	for f: Dictionary in r.filters():
		assert_true(float(f.force) >= 0.0 and float(f.force) <= 1.0, "force de %s" % f.id)
		assert_true(float(f.vignette) >= 0.0 and float(f.vignette) <= 1.0)
	for key in ["titre", "zoom", "inclinaison", "flou", "filtre", "compagnons", "prendre", "galerie", "jeu", "echec"]:
		assert_ne(r.text(key), key, "texte %s" % key)


func test_opens_only_in_3d_outside_combat_and_scenes() -> void:
	assert_true(PhotoRules.can_open(true, false))
	assert_false(PhotoRules.can_open(true, true), "combat ou scène en cours")
	assert_false(PhotoRules.can_open(false, false), "Trône vacant 2D")


func test_reset_keeps_the_exploration_yaw_and_shows_everyone() -> void:
	r.companions = false
	r.set_filter("terre")
	r.reset(1.0)
	assert_almost_eq(r.yaw, 1.0, 0.0001)
	assert_true(r.companions)
	assert_eq(r.filter_id, "naturel")
	assert_eq(r.blur, 0.0)


func test_aim_stays_within_the_radius_and_heights() -> void:
	for i in 200:
		r.move(Vector2(300, -300))
	var radius := float(r.settings.rayon)
	assert_lte(Vector2(r.offset.x, r.offset.z).length(), radius + 0.0001)
	assert_almost_eq(r.offset.y, float(r.settings.hauteur_max), 0.0001)
	for i in 400:
		r.move(Vector2(-300, 300))
	assert_almost_eq(r.offset.y, float(r.settings.hauteur_min), 0.0001)
	assert_lte(Vector2(r.offset.x, r.offset.z).length(), radius + 0.0001)


func test_orbit_turns_and_pitch_is_bounded() -> void:
	var yaw := r.yaw
	r.orbit(Vector2(100, 0))
	assert_ne(r.yaw, yaw)
	r.orbit(Vector2(0, 100000))
	assert_almost_eq(r.pitch, deg_to_rad(float(r.settings.inclinaison_deg.min)), 0.0001)
	r.orbit(Vector2(0, -100000))
	assert_almost_eq(r.pitch, deg_to_rad(float(r.settings.inclinaison_deg.max)), 0.0001)


func test_looking_down_puts_the_eye_above_the_aim() -> void:
	r.orbit(Vector2(0, 10000))  # le plus plongeant
	var eye := r.wanted_eye(Vector3.ZERO)
	assert_gt(eye.y, r.target(Vector3.ZERO).y)
	assert_almost_eq(eye.distance_to(r.target(Vector3.ZERO)), float(r.settings.distance), 0.001)


func test_zoom_pinch_and_limits() -> void:
	r.set_zoom(0.0)
	assert_almost_eq(r.fov, float(r.settings.champ_deg.max), 0.001)
	r.set_zoom(1.0)
	assert_almost_eq(r.fov, float(r.settings.champ_deg.min), 0.001)
	r.set_zoom(0.5)
	r.pinch(100.0)
	assert_gt(r.zoom(), 0.5, "écarter les doigts zoome")
	r.pinch(-100000.0)
	assert_almost_eq(r.zoom(), 0.0, 0.0001)


func test_tilt_rolls_the_horizon_within_limits() -> void:
	r.set_tilt(1.0)
	assert_almost_eq(rad_to_deg(r.roll), float(r.settings.roulis_deg.max), 0.001)
	r.set_tilt(-5.0)
	assert_almost_eq(rad_to_deg(r.roll), float(r.settings.roulis_deg.min), 0.001)
	r.set_tilt(0.5)
	var t := r.camera_transform(Vector3(0, 2, 3), Vector3(0, 1, 0))
	assert_ne(t.basis.x.y, 0.0, "l'horizon penche")
	assert_almost_eq(r.tilt(), 0.5, 0.001)


func test_wall_pulls_the_eye_in_front_of_it_but_never_onto_the_face() -> void:
	var from := Vector3(0, 1, 0)
	var to := Vector3(0, 1, 4)
	assert_eq(r.pulled(from, to, null), to, "rien sur le trajet")
	var eye := r.pulled(from, to, Vector3(0, 1, 2))
	assert_almost_eq(eye.z, 2.0 - float(r.settings.marge_mur), 0.0001)
	var close := r.pulled(from, to, Vector3(0, 1, 0.1), r.min_distance())
	assert_almost_eq(close.z, r.min_distance(), 0.0001)


func test_blur_only_on_listed_tiers() -> void:
	r.set_blur(1.0)
	assert_true(r.blur_allowed("haut"))
	assert_false(r.blur_allowed("moyen"), "budget du S21 : pas de flou de profondeur")
	assert_almost_eq(r.blur_amount("haut"), float(r.settings.flou.max), 0.0001)
	assert_eq(r.blur_amount("moyen"), 0.0)
	r.set_blur(3.0)
	assert_eq(r.blur, 1.0)


func test_filters_parse_their_tint_and_ignore_unknown_ids() -> void:
	r.set_filter("aube")
	assert_eq(r.filter_id, "aube")
	assert_true(r.filter().teinte is Color)
	r.set_filter("neon")
	assert_eq(r.filter_id, "aube", "un filtre inconnu ne change rien")
	assert_eq(r.filter("inconnu").id, "naturel")


func test_file_name_is_dated_and_unique() -> void:
	var when := {"year": 2026, "month": 12, "day": 14, "hour": 3, "minute": 5, "second": 9}
	assert_eq(PhotoRules.file_name(when), "trone_vacant_20261214_030509.png")
	assert_eq(PhotoRules.file_name(when, 2), "trone_vacant_20261214_030509_2.png")


func test_gallery_first_on_phones_then_the_game_folder() -> void:
	var android := r.folders("Android", "/storage/emulated/0/Pictures")
	assert_eq(android.size(), 2)
	assert_eq(android[0], "/storage/emulated/0/Pictures/Le Trône vacant")
	assert_true(r.is_gallery(android[0]))
	assert_eq(android[1], "user://photos")
	assert_false(r.is_gallery(android[1]))
	assert_eq(r.folders("Linux", "/home/x/Images"), ["user://photos"] as Array[String])
	assert_eq(r.folders("Android", ""), ["user://photos"] as Array[String], "pas de galerie : repli")
