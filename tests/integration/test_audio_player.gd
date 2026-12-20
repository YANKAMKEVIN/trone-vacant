extends GutTest
## L'autoload Audio joue la musique en fondu, les bruitages sur leur bus, et la salle du trône
## pose le feu des braseros et la musique de son lieu.


func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func test_music_crossfades_and_does_not_restart() -> void:
	Audio.play_music("salle_du_trone")
	assert_eq(Audio.current_music, "salle_du_trone")
	var first := Audio._music[Audio._active]
	assert_true(first.playing)
	Audio.play_music("salle_du_trone")
	assert_eq(Audio._music[Audio._active], first, "la même musique ne repart pas")
	Audio.play_music("combat")
	assert_eq(Audio.current_music, "combat")
	assert_ne(Audio._music[Audio._active], first, "l'autre lecteur prend le relais")


func test_sound_plays_on_an_existing_bus() -> void:
	var player := Audio.play_sound("ui_valider")
	assert_not_null(player)
	assert_true(AudioServer.get_bus_index(player.bus) >= 0, "bus %s" % player.bus)
	assert_true(player.playing)
	assert_null(Audio.play_sound("inconnu"))


func test_battle_end_replaces_music_with_jingle() -> void:
	Audio.on_battle_start()
	assert_eq(Audio.current_music, "combat")
	Audio.on_battle_end("victoire")
	assert_eq(Audio.current_music, "", "la musique de combat s'efface")


func test_looping_sound_is_a_3d_loop() -> void:
	var fire := Audio.make_player_3d("brasero")
	assert_not_null(fire)
	assert_true((fire.stream as AudioStreamOggVorbis).loop)
	assert_true(fire.autoplay)
	fire.free()
	var step := Audio.make_player_3d("pas_marbre")
	assert_false((step.stream as AudioStreamOggVorbis).loop)
	step.free()


func test_throne_room_has_its_music_and_fires() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	assert_eq(Audio.current_music, "salle_du_trone")
	var flames := 0
	for torch: Dictionary in place.layout.data.torches:
		if torch.get("flame", true):
			flames += 1
	var fires := place.find_children("FeuBrasero*", "AudioStreamPlayer3D", false, false)
	assert_eq(fires.size(), flames, "un feu qui crépite par brasero allumé")


func test_climate_place_plays_its_region_at_its_moment() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/chapitre1.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	var region := String(place.climate.get("region", ""))
	assert_eq(region, "monts_voiles")
	assert_eq(Audio.current_music, Audio.catalog.region_music(region, String(place.climate.moment)))


func test_place_music_comes_back_after_a_battle() -> void:
	Audio.on_place("cour_armes", {"region": "monts_voiles", "moment": "jour"})
	assert_eq(Audio.current_music, "monts_voiles_jour")
	Audio.on_battle_start()
	Audio.on_battle_end("victoire")
	assert_eq(Audio.current_music, "")
	Audio.resume_place()
	assert_eq(Audio.current_music, "monts_voiles_jour", "la région revient après le jingle")


func test_same_region_keeps_its_loop_from_place_to_place() -> void:
	Audio.on_place("cour_armes", {"region": "monts_voiles", "moment": "jour"})
	var first := Audio._music[Audio._active]
	Audio.on_place("ecole_monts", {"region": "monts_voiles", "moment": "matin"})
	assert_eq(Audio._music[Audio._active], first, "la boucle continue sans repartir")
	Audio.on_place("sentier_brumes", {"region": "monts_voiles", "moment": "nuit"})
	assert_eq(Audio.current_music, "monts_voiles_nuit")


func _mix_enabled() -> int:
	var bus := AudioServer.get_bus_index("Musique")
	var i := Audio._mix_effect(bus)
	if i < 0:
		return -1
	return 1 if AudioServer.is_bus_effect_enabled(bus, i) else 0


func test_battle_ducks_music_under_hits_only_in_battle() -> void:
	Audio.on_battle_start()
	assert_eq(_mix_enabled(), 1, "en combat, la musique s'efface sous les coups")
	var bus := AudioServer.get_bus_index("Musique")
	var comp := AudioServer.get_bus_effect(bus, Audio._mix_effect(bus)) as AudioEffectCompressor
	assert_eq(String(comp.sidechain), "Effets", "déclenché par les bruitages")
	Audio.on_battle_end("victoire")
	assert_eq(_mix_enabled(), 0, "en exploration, les pas ne creusent pas la musique")
	Audio.on_battle_start()
	Audio.set_battle_mix(false)
	assert_eq(AudioServer.get_bus_effect_count(bus), Audio._mix_effect(bus) + 1, "un seul compresseur")


func test_essomba_duel_music_follows_his_health() -> void:
	var essomba := Combatant.new()
	essomba.base_id = "essomba"
	essomba.max_hp = 1000
	essomba.hp = 1000
	Audio.on_battle_start("ch14_essomba_1")
	assert_eq(Audio.current_music, "duel_essomba_phase1")
	essomba.hp = 600
	Audio.on_battle_progress("ch14_essomba_1", [essomba])
	assert_eq(Audio.current_music, "duel_essomba_phase2")
	essomba.hp = 300
	Audio.on_battle_progress("ch14_essomba_1", [essomba])
	assert_eq(Audio.current_music, "duel_essomba_phase3")
	essomba.hp = 900
	Audio.on_battle_progress("ch14_essomba_1", [essomba])
	assert_eq(Audio.current_music, "duel_essomba_phase3", "pas de retour en arrière")
	Audio.on_battle_end("victoire")


func test_siege_boss_music_then_place_music_comes_back() -> void:
	Audio.on_place("plaine_siege")
	var place := Audio.current_music
	Audio.on_battle_start("ch14_modou")
	assert_eq(Audio.current_music, "boss_siege")
	Audio.on_battle_end("victoire")
	Audio.resume_place()
	assert_eq(Audio.current_music, place, "la musique du lieu revient")


func test_ordinary_battle_start_is_unchanged() -> void:
	Audio.on_battle_start("ch14_breche")
	assert_eq(Audio.current_music, "combat")
	Audio.on_battle_end("victoire")
