extends GutTest
## Les bannières du camp de l'Aube (dossier 11, chapitre 12) : chaque compagnon gardé, chaque
## province jurée et chaque allié y plante la sienne, rien d'autre.


func _banners() -> Array:
	return RoomLayout.load_place("camp_aube").data.get("bannieres", [])


func _ids(raised: Array[Dictionary]) -> Array:
	return raised.map(func(b: Dictionary) -> String: return b.id)


func test_every_banner_has_a_texture_and_a_reason() -> void:
	var seen := {}
	for b: Dictionary in _banners():
		assert_true(ResourceLoader.exists(str(b.texture)), str(b.id))
		assert_true(b.has("si") or b.has("membre"), "%s : une raison d'être levée" % b.id)
		assert_false(seen.has(b.id), "%s en double" % b.id)
		seen[b.id] = true


func test_companions_raise_their_banner() -> void:
	var raised := _ids(CampBanners.raised(_banners(), {"ch12.etape": "rallier"}, ["kame", "nafi", "ndeye"]))
	assert_true(raised.has("aube"), "la Maison de l'Aube, dès le camp")
	assert_true(raised.has("nafi") and raised.has("ndeye"))
	assert_false(raised.has("abena"), "Abena n'est pas dans l'équipe")
	assert_false(raised.has("collines_de_fer"), "province pas encore jurée")


func test_sworn_provinces_and_allies_raise_theirs() -> void:
	var flags := {"ch12.etape": "rallier", "serment.collines_de_fer": "jure", "serment.lacs_de_brume": "refuse",
		"ch12.aya": "faite"}
	var raised := _ids(CampBanners.raised(_banners(), flags, ["kame"]))
	assert_true(raised.has("collines_de_fer"))
	assert_false(raised.has("lacs_de_brume"), "un refus ne plante rien")
	assert_true(raised.has("veilleuses"), "le pardon d'Aya amène les Veilleuses")


func test_members_cover_both_teams() -> void:
	var state := GameState.new()
	state.party.active = ["kame", "tidiane_guerrier"] as Array[String]
	state.party.reserve = ["ekwalla"] as Array[String]
	state.parties = {"sika": {"actifs": ["sika", "ndeye"], "reserve": ["coumba"]}}
	assert_eq(CampBanners.members_of(state), ["kame", "tidiane_guerrier", "ekwalla", "sika", "ndeye", "coumba"])
