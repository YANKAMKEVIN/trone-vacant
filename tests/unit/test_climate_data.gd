extends GutTest
## Données du climat (« Climats et milieux » v1) : chaque région a ses quatre moments complets,
## chaque état et chaque zone cités existent, chaque état se lit en français et en anglais.

var cat: ClimateCatalog


func before_all() -> void:
	cat = ClimateCatalog.shared()


func test_ten_regions_and_eleven_states() -> void:
	assert_eq(cat.regions.size(), 10, "dix régions")
	assert_eq(cat.states.size(), 11, "onze états de terrain")
	assert_eq(cat.moments, ["matin", "jour", "soir", "nuit"] as Array[String])


func test_every_region_has_its_four_moments() -> void:
	for id: String in cat.regions:
		var r: Dictionary = cat.regions[id]
		for part in ["lumiere", "meteo", "ambiance"]:
			for m in cat.moments:
				assert_true((r.get(part, {}) as Dictionary).has(m), "%s : %s du %s" % [id, part, m])
		for m in cat.moments:
			var light: Dictionary = r["lumiere"][m]
			for key in ["soleil", "energie", "elevation", "ambiance", "ciel_haut", "ciel_bas"]:
				assert_true(light.has(key), "%s, %s : lumière sans %s" % [id, m, key])
		assert_false((r.get("palette", {}) as Dictionary).is_empty(), "%s : palette" % id)
		assert_false((r.get("chapitres", {}) as Dictionary).is_empty(), "%s : saisons" % id)


func test_states_and_zones_cited_exist() -> void:
	for id: String in cat.regions:
		var r: Dictionary = cat.regions[id]
		if r.get("etat") is Dictionary:
			assert_true(cat.states.has(String(r["etat"]["id"])), "%s : état inconnu" % id)
		for place: String in r.get("milieux", {}):
			var m: Dictionary = r["milieux"][place]
			# Un état vide retire celui de la province (clairière à ciel ouvert, dossier 08).
			if not String(m.get("etat", "")).is_empty():
				assert_true(cat.states.has(String(m["etat"])), "%s/%s : état inconnu" % [id, place])
			for z: String in m.get("zones", []):
				assert_true(cat.zones.has(z), "%s/%s : zone %s inconnue" % [id, place, z])


func test_every_state_reads_in_both_languages() -> void:
	for id: String in cat.states:
		var s: Dictionary = cat.states[id]
		for lang in ["fr", "en"]:
			assert_false(String(s["nom"].get(lang, "")).is_empty(), "%s : nom %s" % [id, lang])
			assert_false(String(s["phrase"].get(lang, "")).is_empty(), "%s : phrase %s" % [id, lang])


## Une salle qui règle sa propre ambiance (`ambient`) est un intérieur : sinon le climat de
## plein air la prenait pour une cour, posait la nuit dehors et ignorait son ambiance. Dix lieux
## (chambre de foudre, geôles, chambre scellée…) arrivaient presque noirs (QA 3D du 16 décembre).
func test_a_room_with_its_own_ambient_is_indoors() -> void:
	for file: String in DirAccess.get_files_at("res://data/lieux"):
		if not file.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lieux/" + file))
		if not data.has("ambient") or data.get("plein_air", false) or not data.has("climat"):
			continue
		# Couverte mais ouverte sur le ciel du climat, à dessein (test_baked_light).
		if data["id"] == "tour_mvondo":
			continue
		var c: Dictionary = data["climat"]
		var m := cat.milieu(String(c["region"]), String(c.get("lieu", "")))
		assert_true(bool(m.get("interieur", false)), "%s : salle à ambiance propre, à déclarer intérieure" % data["id"])
