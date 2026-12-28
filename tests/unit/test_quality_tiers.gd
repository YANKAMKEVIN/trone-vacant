extends GutTest
## Niveaux de graphismes : données valides et choix selon le téléphone de Kevin.

var tiers: QualityTiers


func before_each() -> void:
	tiers = QualityTiers.load_default()


func test_real_data_is_valid() -> void:
	assert_eq(tiers.validate(), [] as Array[String])
	assert_eq(tiers.order, ["bas", "moyen", "haut"])


func test_reference_phones() -> void:
	assert_eq(tiers.pick("SM-S921B", true), "haut", "Galaxy S24")
	assert_eq(tiers.pick("SM-S928B", true), "haut", "Galaxy S24 Ultra")
	assert_eq(tiers.pick("SM-S931B", true), "haut", "Galaxy S25")
	assert_eq(tiers.pick("SM-S911B", true), "haut", "Galaxy S23")
	assert_eq(tiers.pick("SM-G991B", true), "moyen", "Galaxy S21, cible minimale")
	assert_eq(tiers.pick("SM-G998B", true), "moyen", "Galaxy S21 Ultra")
	assert_eq(tiers.pick("SM-S901B", true), "moyen", "Galaxy S22")
	assert_eq(tiers.pick("SM-A536B", true), "bas", "Galaxy A53 5G, hors cible")
	assert_eq(tiers.pick("SM-A175F", true), "bas", "Galaxy A17, hors cible")
	assert_eq(tiers.pick("sm-a176b", true), "bas", "casse ignorée")


func test_defaults_and_override() -> void:
	assert_eq(tiers.pick("Pixel 7", true), "moyen")
	assert_eq(tiers.pick("GenericDevice", false), "haut")
	assert_eq(tiers.pick("SM-S921B", true, "bas"), "bas", "le choix du joueur gagne")
	assert_eq(tiers.pick("SM-S921B", true, "ultra"), "haut", "un choix inconnu est ignoré")


func test_lower_steps_down_once() -> void:
	assert_eq(tiers.lower("haut"), "moyen")
	assert_eq(tiers.lower("moyen"), "bas")
	assert_eq(tiers.lower("bas"), "bas")


func test_lower_tiers_never_cost_more() -> void:
	for pair in [["haut", "moyen"], ["moyen", "bas"]]:
		var high := tiers.settings(pair[0])
		var low := tiers.settings(pair[1])
		assert_true(low.render_scale <= high.render_scale, "%s ≤ %s" % [pair[1], pair[0]])
		assert_true(low.shadow_size <= high.shadow_size)
		assert_true(low.max_fps <= high.max_fps)
		assert_true(int(low.msaa) <= int(high.msaa))
		assert_true(not low.positional_shadows or high.positional_shadows)


func test_s21_floor_keeps_the_lighting() -> void:
	# Le S21 est la cible minimale (décision de Kevin du 11 décembre) : son niveau garde la lumière
	# qui fait la DA (ombres des torches, ombre douce de la lune) et un anticrénelage MSAA.
	var floor_tier := tiers.settings(tiers.pick("SM-G991B", true))
	assert_true(floor_tier.positional_shadows, "ombres des torches")
	assert_true(floor_tier.soft_shadows, "ombre douce de la lune")
	assert_gte(int(floor_tier.shadow_size), 2048)
	assert_gte(int(floor_tier.msaa), 2)
	# Rendu à 0,75 : seul vrai levier mesuré sur le S21 (11 décembre), 30 images/s tenues 10 min.
	assert_gte(float(floor_tier.render_scale), 0.75)
	# Décision de Kevin du 11 décembre, après la mesure sur le S21 Ultra : 30 images/s stables,
	# visuels gardés ; le S24 reste à 60.
	assert_eq(int(floor_tier.max_fps), 30)
	assert_eq(int(tiers.settings(tiers.pick("SM-S921B", true)).max_fps), 60)


func test_validate_reports_problems() -> void:
	var broken := QualityTiers.from_data({"order": ["x"], "tiers": {"y": {"render_scale": 2.0, "msaa": 3}}},
		{"rules": [{"prefix": "A", "tier": "z"}], "android_default": "q", "desktop_default": "y"})
	var problems := broken.validate()
	assert_has(problems, "niveau x absent de tiers")
	assert_has(problems, "y : render_scale hors de [0.5, 1]")
	assert_has(problems, "y : msaa doit valoir 0, 2 ou 4")
	assert_has(problems, "règle A : niveau inconnu")
	assert_has(problems, "défaut q inconnu")


func test_tried_settings_keep_types_and_reject_unknown_keys() -> void:
	# Mesures sur le S21 : essayer un réglage sans reconstruire l'APK (`--reglages`).
	var rejected: Array[String] = []
	var tried := tiers.parse_overrides("moyen",
		"msaa:0,fxaa:oui,render_scale:0.75,max_fps:30,ultra:1,label:x,glow", rejected)
	assert_eq(tried.keys(), ["msaa", "fxaa", "render_scale", "max_fps"])
	assert_eq(int(tried.msaa), 0)
	assert_eq(tried.fxaa, true)
	assert_almost_eq(float(tried.render_scale), 0.75, 0.001)
	assert_eq(int(tried.max_fps), 30)
	assert_eq(rejected, ["ultra:1", "label:x", "glow"] as Array[String])
	assert_eq(tiers.parse_overrides("moyen", ""), {})
	assert_eq(tiers.parse_overrides("moyen", "positional_shadows:peut-etre", rejected), {})


func test_high_end_phones_get_the_detailed_models() -> void:
	# Décision de Kevin du 15 décembre : un S24 ou un S25 n'est plus bridé par le S21.
	for model in ["SM-S921B", "SM-S928B", "SM-S931B", "SM-S938B", "SM-S911B"]:
		assert_eq(tiers.model_detail(tiers.pick(model, true)), ModelVariants.HIGH, model)
	assert_eq(tiers.model_detail(tiers.pick("Mac", false)), ModelVariants.HIGH, "ordinateur")


func test_s21_keeps_the_light_models() -> void:
	for model in ["SM-G991B", "SM-G998B", "SM-S901B"]:
		assert_eq(tiers.model_detail(tiers.pick(model, true)), ModelVariants.LIGHT, model)
	assert_eq(tiers.model_detail(tiers.pick("SM-A536B", true)), ModelVariants.LOW, "sous la cible : encore plus léger")
	assert_eq(tiers.model_detail("inconnu"), ModelVariants.LIGHT)


func test_high_tier_is_the_full_experience() -> void:
	var high := tiers.settings("haut")
	for key in ["positional_shadows", "soft_shadows", "glow", "fog", "light_shafts", "decor_dense", "tissus", "reflets"]:
		assert_true(bool(high[key]), key)
	assert_eq(float(high.render_scale), 1.0)
	assert_gte(int(high.shadow_size), 4096, "ombre de la lune plus fine qu'au S21")
	assert_eq(int(high.max_fps), 60)
	assert_true(int(high.shadow_size) > int(tiers.settings("moyen").shadow_size))


func test_bad_model_detail_is_reported() -> void:
	var broken := QualityTiers.from_data({"order": ["haut"], "tiers": {"haut": tiers.settings("haut").merged({"modeles": "ultra"}, true)}},
		{"android_default": "haut", "desktop_default": "haut"})
	assert_eq(broken.validate().size(), 1)
	assert_string_contains(broken.validate()[0], "modeles")
