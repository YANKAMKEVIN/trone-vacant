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
