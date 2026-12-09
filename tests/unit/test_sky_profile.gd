extends GutTest
## Ce que montrent le ciel, le soleil, le brouillard et la météo : tiré des données, réduit par
## niveau sans perdre d'information, jamais au hasard.

var cat: ClimateCatalog
var render: Dictionary


func before_all() -> void:
	cat = ClimateCatalog.shared()
	render = SkyProfile.render_data()


func _profile(region: String, moment: String, tier: String, place: String = "") -> Dictionary:
	return SkyProfile.build(ClimateResolver.resolve(cat, region, place, moment, 1), tier)


func _effect(profile: Dictionary, id: String) -> Dictionary:
	for effect: Dictionary in profile.effets:
		if effect.id == id:
			return effect
	return {}


func test_every_weather_of_every_region_has_a_rendering() -> void:
	var known: Dictionary = render.meteo
	for id: String in cat.regions:
		var region: Dictionary = cat.regions[id]
		var all: Array = []
		for moment: String in region.meteo:
			all.append_array(region.meteo[moment])
		for milieu: Dictionary in (region.get("milieux", {}) as Dictionary).values():
			all.append_array(milieu.get("meteo", []))
		for weather: String in all:
			assert_true(known.has(weather), "%s : météo « %s » sans rendu" % [id, weather])


func test_every_graphics_tier_has_its_weather_settings() -> void:
	for tier in Graphics.tiers.order:
		assert_true((render.niveaux as Dictionary).has(tier), tier)


func test_rain_thins_out_with_the_tier_but_never_disappears() -> void:
	var full := int(render.meteo.averse.quantite)
	var counts := {}
	for tier in ["haut", "moyen", "bas"]:
		counts[tier] = int(_effect(_profile("lacs_de_brume", "jour", tier), "averse").quantite)
	assert_eq(counts.haut, full)
	assert_lt(counts.moyen, counts.haut)
	assert_lt(counts.bas, counts.moyen)
	assert_gt(counts.bas, 0, "il pleut encore au niveau bas")


func test_mist_keeps_its_fog_on_the_low_tier() -> void:
	var high := _profile("lacs_de_brume", "matin", "haut")
	var low := _profile("lacs_de_brume", "matin", "bas")
	assert_false(_effect(high, "brume").is_empty(), "nappes au niveau haut")
	assert_true(_effect(low, "brume").is_empty(), "pas de nappe au niveau bas")
	assert_true(low.brouillard_essentiel, "la brume réduit le guet : son brouillard reste")
	assert_eq(low.brouillard_densite, high.brouillard_densite, "même brouillard à tous les niveaux")
	assert_gt(high.brouillard_hauteur, 0.0)
	assert_eq(low.brouillard_hauteur, 0.0, "brouillard de hauteur coupé au niveau bas")


func test_mist_thickens_the_fog_and_dims_the_sun() -> void:
	var misty := _profile("lacs_de_brume", "matin", "haut")
	var light: Dictionary = cat.regions.lacs_de_brume.lumiere.matin
	assert_gt(misty.brouillard_densite, float(light.brouillard.densite) * float(render.ciel.brouillard_mult))
	assert_almost_eq(misty.soleil_energie, float(light.energie) * float(render.meteo.brume.assombrit), 0.0001)


func test_sun_follows_the_moment() -> void:
	var morning := _profile("hautes_savanes", "matin", "haut")
	var noon := _profile("hautes_savanes", "jour", "haut")
	var evening := _profile("hautes_savanes", "soir", "haut")
	assert_lt(morning.soleil_rotation.x, 0.0, "le soleil éclaire vers le bas")
	assert_lt(noon.soleil_rotation.x, morning.soleil_rotation.x, "plus haut à midi")
	assert_ne(morning.soleil_rotation.y, evening.soleil_rotation.y, "levant et couchant opposés")
	assert_eq(morning.moment, "matin")


## Planche du 9 décembre : la nuit de la Forêt des Racines laissait Kamé invisible.
func test_darkest_night_stays_readable() -> void:
	var minimum := float(render.ciel.ambiance_lisible_min)
	for region: String in cat.regions:
		for moment in cat.moments:
			var ambient: Color = _profile(region, moment, "moyen").ambiance
			assert_gt(ambient.get_luminance(), minimum - 0.01, "%s, %s" % [region, moment])
	var forest: Color = _profile("foret_des_racines", "nuit", "moyen").ambiance
	var raw := Color(String(cat.regions.foret_des_racines.lumiere.nuit.ambiance))
	assert_gt(forest.g, forest.r, "la teinte verte de la forêt est gardée")
	assert_gt(forest.get_luminance(), raw.get_luminance(), "éclaircie")


func test_indoor_has_no_weather() -> void:
	var conditions := ClimateResolver.resolve(cat, "lacs_de_brume", "", "jour", 6)
	conditions.meteo = [] as Array[String]
	assert_eq((SkyProfile.build(conditions, "haut").effets as Array).size(), 0)


func test_unknown_tier_falls_back_to_medium() -> void:
	var odd := _profile("lacs_de_brume", "jour", "ultra")
	var medium := _profile("lacs_de_brume", "jour", "moyen")
	assert_eq(_effect(odd, "averse").quantite, _effect(medium, "averse").quantite)


func test_same_conditions_same_sky() -> void:
	assert_eq(_profile("collines_de_fer", "soir", "moyen"), _profile("collines_de_fer", "soir", "moyen"))


func test_lightning_is_a_fixed_rhythm() -> void:
	var spec: Dictionary = render.meteo.orage_sec
	var period := float(spec.periode)
	var duration := float(spec.duree)
	assert_gt(SkyProfile.flash(duration / 2.0, period, duration), 0.9, "au cœur de l'éclair")
	assert_eq(SkyProfile.flash(duration * 2.0, period, duration), 0.0, "noir entre deux éclairs")
	assert_almost_eq(SkyProfile.flash(period + 0.1, period, duration),
		SkyProfile.flash(0.1, period, duration), 0.0001, "chaque période se répète")
	assert_eq(SkyProfile.flash(1.0, 0.0, 0.2), 0.0, "sans période, pas d'éclair")
