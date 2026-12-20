extends GutTest
## Départ d'un lieu (voyage 3D) : feux et sons posés s'éteignent en fondu, sans son réel.


func _silent_player() -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = AudioStreamGenerator.new()
	add_child_autofree(p)
	return p


func test_playing_players_fade_to_silence() -> void:
	var p := _silent_player()
	p.volume_db = -6.0
	p.play()
	var tween := SoundFade.fade([p], 0.1)
	assert_not_null(tween, "un lecteur en cours : un fondu")
	assert_gt(p.volume_db, AmbiencePlayer.SILENT_DB, "pas coupé net")
	await get_tree().create_timer(0.4, true).timeout
	assert_lte(p.volume_db, AmbiencePlayer.SILENT_DB + 0.5)


func test_idle_or_freed_players_are_ignored() -> void:
	var idle := _silent_player()
	assert_null(SoundFade.fade([idle], 0.1), "à l'arrêt : rien à éteindre")
	var gone := AudioStreamPlayer3D.new()
	gone.free()
	assert_null(SoundFade.fade([gone, null], 0.1), "lecteur libéré : ignoré")


func test_boot_fades_place_sounds_for_the_length_of_the_veil() -> void:
	var src := FileAccess.get_file_as_string("res://game/boot/boot.gd")
	assert_true(src.contains('place.fade_out_sounds(UiTokens.duration("fondu_voyage"))'),
		"le voyage 3D éteint le lieu quitté pendant le voile")
	var fade := src.find("place.fade_out_sounds")
	assert_true(fade > 0 and fade < src.find("await _fade(1.0)"), "avant la fermeture du voile")
	assert_true(FileAccess.get_file_as_string("res://game/world/place.gd").contains("func fade_out_sounds"))
