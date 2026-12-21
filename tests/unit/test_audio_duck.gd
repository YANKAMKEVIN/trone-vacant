extends GutTest
## Ducking, volumes par catégorie, menu de pause et arrière-plan de l'appli : logique de [DuckMix],
## [AudioSuspend], [AudioDuck] et câblage. Aucun son réel (lecteurs sur un générateur muet).

const SPEC := {"raisons": {
	"dialogue": {"db": {"Musique": -10.0, "Ambiances": -6.0}, "attaque_s": 0.5, "retour_s": 2.0},
	"pause": {"db": {"Musique": -12.0, "Effets": -80.0}, "attaque_s": 0.0, "retour_s": 1.0},
}}


func after_each() -> void:
	Audio.duck.mix = DuckMix.create()
	Audio.duck.apply()
	Audio.duck.set_background(false)
	SoundCaptions.reset()
	get_tree().paused = false


func _player(bus: String = "Effets", parent: Node = null) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = AudioStreamGenerator.new()
	p.bus = bus
	if parent == null:
		add_child_autofree(p)
	else:
		parent.add_child(p)
	p.play()
	return p


# --- DuckMix -----------------------------------------------------------------

func test_duck_fades_down_then_back_without_a_jump() -> void:
	var mix := DuckMix.create(SPEC)
	assert_true(mix.set_reason("dialogue", true))
	mix.step(0.25)
	assert_almost_eq(float(mix.current.Musique), -5.0, 0.01, "à mi-attaque, mi-baisse")
	assert_almost_eq(float(mix.current.Ambiances), -3.0, 0.01)
	mix.step(0.5)
	assert_almost_eq(float(mix.current.Musique), -10.0, 0.01, "la baisse ne dépasse pas sa valeur")
	mix.set_reason("dialogue", false)
	mix.step(1.0)
	assert_almost_eq(float(mix.current.Musique), -5.0, 0.01, "retour fondu : 10 dB en 2 s")
	assert_lt(float(mix.current.Musique), 0.0)
	mix.step(1.5)
	assert_almost_eq(float(mix.current.Musique), 0.0, 0.001, "revenue au volume du joueur")


func test_strongest_reason_wins_per_bus() -> void:
	var mix := DuckMix.create(SPEC)
	mix.set_reason("dialogue", true)
	mix.set_reason("pause", true)
	assert_eq(mix.target_db("Musique"), -12.0)
	assert_eq(mix.target_db("Ambiances"), -6.0, "la pause ne touche pas ce bus : le dialogue reste")
	assert_eq(mix.target_db("Effets"), -80.0)
	mix.step(0.0)
	assert_eq(float(mix.current.Effets), -80.0, "attaque nulle : tout de suite")
	mix.set_reason("pause", false)
	assert_eq(mix.target_db("Musique"), -10.0)
	assert_eq(mix.target_db("Effets"), 0.0)


func test_hold_expires_and_extends() -> void:
	var mix := DuckMix.create(SPEC)
	assert_true(mix.hold("dialogue", 1.0))
	mix.step(0.6)
	assert_true(mix.is_on("dialogue"))
	mix.hold("dialogue", 1.0)
	mix.step(0.6)
	assert_true(mix.is_on("dialogue"), "prolongée")
	mix.step(0.6)
	assert_false(mix.is_on("dialogue"), "puis elle part d'elle-même")
	mix.set_reason("dialogue", true)
	mix.hold("dialogue", 0.1)
	mix.step(1.0)
	assert_true(mix.is_on("dialogue"), "une raison tenue ne se laisse pas écourter")


func test_unknown_reason_is_refused() -> void:
	var mix := DuckMix.create(SPEC)
	assert_false(mix.set_reason("inconnue", true))
	assert_false(mix.hold("inconnue", 1.0))
	assert_false(mix.step(1.0), "rien n'a bougé")


func test_data_names_existing_buses_and_known_reasons() -> void:
	var reasons: Dictionary = DuckMix.data().raisons
	for id in ["dialogue", "sous_titre", "pause"]:
		assert_true(reasons.has(id), id)
	for bus in DuckMix.create().buses():
		assert_gte(AudioServer.get_bus_index(bus), 0, "bus %s dans default_bus_layout.tres" % bus)
	for reason: Dictionary in reasons.values():
		assert_gt(float(reason.attaque_s), -0.001)
		assert_gt(float(reason.retour_s), 0.0, "un retour fondu, jamais un saut")
		for db: float in (reason.db as Dictionary).values():
			assert_lte(db, 0.0, "une baisse, jamais une hausse")


# --- bus et effets -----------------------------------------------------------

func test_duck_reaches_the_bus_effect_not_the_player_volume() -> void:
	var music := AudioServer.get_bus_index("Musique")
	var before := AudioServer.get_bus_volume_db(music)
	Audio.set_duck("dialogue", true)
	Audio.duck._process(5.0)
	assert_lt(Audio.duck.level_db("Musique"), -1.0, "la musique baisse")
	assert_lt(Audio.duck.level_db("Ambiances"), -1.0, "les ambiances aussi")
	assert_eq(Audio.duck.level_db("Effets"), 0.0, "les effets restent")
	assert_eq(AudioServer.get_bus_volume_db(music), before, "le réglage du joueur est intact")
	Audio.set_duck("dialogue", false)
	Audio.duck._process(10.0)
	assert_almost_eq(Audio.duck.level_db("Musique"), 0.0, 0.01, "retour au volume du joueur")


func test_effect_is_added_once() -> void:
	var music := AudioServer.get_bus_index("Musique")
	var count := func() -> int:
		var n := 0
		for i in AudioServer.get_bus_effect_count(music):
			if AudioServer.get_bus_effect(music, i).resource_name == AudioDuck.EFFECT:
				n += 1
		return n
	Audio.duck.attach_effects()
	Audio.duck.attach_effects()
	assert_eq(count.call(), 1)


# --- volumes par catégorie ---------------------------------------------------

func test_volume_categories_exist_with_buses() -> void:
	var ids: Array[String] = []
	var buses := {}
	for v: Dictionary in PlayerSettings.data().volumes:
		ids.append(v.id)
		buses[v.id] = v.bus
		assert_gte(AudioServer.get_bus_index(v.bus), 0, "bus %s" % v.bus)
	for id in ["general", "musique", "effets", "ambiances"]:
		assert_true(ids.has(id), id)
	assert_eq(buses.general, "Master")
	assert_eq(buses.ambiances, "Ambiances")
	assert_eq(PlayerSettings.defaults().volumes.general, 1.0)


func test_general_and_ambiance_volumes_reach_their_buses() -> void:
	var saved := Settings.values.volumes.duplicate()
	Settings.set_volume("general", 0.5)
	Settings.set_volume("ambiances", 0.25)
	assert_almost_eq(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")), linear_to_db(0.5), 0.01)
	assert_almost_eq(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambiances")), linear_to_db(0.25), 0.01)
	Settings.values.volumes = saved
	Settings.apply_audio()


func test_old_settings_file_gets_the_new_volume_defaults() -> void:
	var s := PlayerSettings.from_dict({"volumes": {"musique": 0.3, "effets": 0.4}})
	assert_eq(s.volumes.musique, 0.3)
	assert_eq(s.volumes.general, 1.0, "absent d'un ancien fichier : le défaut")
	assert_eq(s.volumes.ambiances, 0.9)
	var back := PlayerSettings.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	assert_eq(back.volumes, s.volumes, "sauvegardés et relus")


func test_settings_screen_has_one_slider_per_category() -> void:
	var screen := SettingsScreen.create(false)
	add_child_autofree(screen)
	for id in ["general", "musique", "effets", "ambiances"]:
		assert_true(screen.controls.has("volume:" + id), "curseur %s" % id)


func test_category_names_are_translated() -> void:
	I18n.set_language("en")
	var names := {}
	for v: Dictionary in DataFile.load_dict("res://data/ui/reglages.json").volumes:
		names[v.id] = str(v.nom)
	I18n.set_language("fr")
	assert_eq(names.general, "Master")
	assert_eq(names.ambiances, "Ambience")
	assert_eq(names.musique, "Music")


func test_ambient_sounds_play_on_the_ambiance_bus() -> void:
	assert_eq(Audio.catalog.bus("ambiances"), "Ambiances")
	assert_eq(Audio.catalog.bus("effets"), "Effets")
	assert_eq(str(AmbienceMix.data().bus), "ambiances")
	assert_eq(str(DataFile.load_dict("res://data/monde/faune_voix.json").bus), "ambiances")
	assert_eq(str(Audio.catalog.sound("brasero").bus), "ambiances")
	assert_eq(Audio.catalog.problems(), [] as Array[String], "le catalogue reste valide")


# --- dialogue ----------------------------------------------------------------

func test_dialogue_box_ducks_music_and_ambiances_then_releases() -> void:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(2)
	var director := place.story
	director.panel.visible = true
	assert_true(Audio.duck.mix.is_on("dialogue"), "boîte de réplique visible : ducking")
	director.panel.visible = false
	assert_false(Audio.duck.mix.is_on("dialogue"), "boîte fermée : retour fondu")
	director.panel.visible = true
	place.queue_free()
	await wait_physics_frames(2)
	assert_false(Audio.duck.mix.is_on("dialogue"), "lieu quitté : plus de baisse")


func test_important_sound_caption_ducks_even_with_captions_off() -> void:
	var raised: Array = []
	SoundCaptions.duck_sink = func(reason: String, seconds: float) -> void: raised.append([reason, seconds])
	SoundCaptions.enabled = func() -> bool: return false
	SoundCaptions.announce("alerte")
	SoundCaptions.announce("porte_ouvre")
	SoundCaptions.enabled = Callable()
	SoundCaptions.duck_sink = Audio.duck.hold
	assert_eq(raised.size(), 1, "la cloche creuse, une porte non")
	assert_eq(raised[0][0], "sous_titre")
	assert_gt(float(raised[0][1]), 0.0)


# --- AudioSuspend ------------------------------------------------------------

func test_suspend_pauses_only_what_it_stopped() -> void:
	var root := Node.new()
	add_child_autofree(root)
	var playing := _player("Effets", root)
	var idle := AudioStreamPlayer.new()
	root.add_child(idle)
	var already := _player("Effets", root)
	already.stream_paused = true
	var suspend := AudioSuspend.new()
	assert_eq(suspend.suspend(root), 1)
	assert_true(playing.stream_paused)
	assert_false(idle.stream_paused)
	assert_eq(suspend.resume(), 1)
	assert_false(playing.stream_paused, "reprise")
	assert_true(already.stream_paused, "déjà en pause avant : jamais touché")


func test_suspend_filter_and_freed_players() -> void:
	var root := Node.new()
	add_child_autofree(root)
	var fx := _player("Effets", root)
	var music := _player("Musique", root)
	var suspend := AudioSuspend.new()
	suspend.filter = func(p: Node) -> bool: return str(p.get("bus")) == "Effets"
	suspend.suspend(root)
	assert_true(fx.stream_paused)
	assert_false(music.stream_paused)
	fx.free()
	assert_eq(suspend.resume(), 0, "un lecteur libéré ne fait pas planter")


# --- menu de pause -----------------------------------------------------------

func test_pause_menu_attenuates_music_and_pauses_effects_and_ambiances() -> void:
	var fx := _player("Effets")
	var ambience := _player("Ambiances")
	var music := _player("Musique")
	var ui := _player("Interface")
	var overlay := PauseOverlay.create()
	add_child(overlay)
	assert_true(Audio.duck.mix.is_on("pause"))
	assert_true(fx.stream_paused, "effets en pause")
	assert_true(ambience.stream_paused, "ambiances en pause")
	assert_false(music.stream_paused, "la musique continue")
	assert_false(ui.stream_paused, "l'interface reste audible")
	Audio.duck._process(5.0)
	assert_lt(Audio.duck.level_db("Musique"), -6.0, "musique atténuée")
	overlay.free()
	assert_false(Audio.duck.mix.is_on("pause"))
	assert_false(fx.stream_paused, "reprise propre des effets")
	assert_false(ambience.stream_paused, "reprise propre des ambiances")
	Audio.duck._process(10.0)
	assert_almost_eq(Audio.duck.level_db("Musique"), 0.0, 0.01)


func test_pause_overlay_released_when_going_to_title() -> void:
	var overlay := PauseOverlay.create()
	add_child(overlay)
	overlay.queue_free()
	await wait_physics_frames(2)
	assert_false(Audio.duck.mix.is_on("pause"), "fermé par n'importe quel chemin : la pause audio se lève")


# --- arrière-plan ------------------------------------------------------------

func test_background_cuts_everything_and_foreground_restores() -> void:
	var master := AudioServer.get_bus_index("Master")
	var fx := _player("Effets")
	var music := _player("Musique")
	var held := _player("Interface")
	held.stream_paused = true
	Audio.duck.set_background(true)
	assert_true(AudioServer.is_bus_mute(master), "tout se coupe")
	assert_true(fx.stream_paused and music.stream_paused, "lecteurs en pause")
	Audio.duck.set_background(false)
	assert_false(AudioServer.is_bus_mute(master), "reprise au retour")
	assert_false(fx.stream_paused or music.stream_paused)
	assert_true(held.stream_paused, "ce qui était déjà en pause le reste")


func test_background_notifications_drive_the_cut() -> void:
	var master := AudioServer.get_bus_index("Master")
	Audio.duck._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_true(Audio.duck.background)
	assert_true(AudioServer.is_bus_mute(master))
	Audio.duck._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_false(Audio.duck.background)
	Audio.duck._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_true(Audio.duck.background)
	Audio.duck._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_false(AudioServer.is_bus_mute(master))


func test_background_twice_is_harmless() -> void:
	var fx := _player("Effets")
	Audio.duck.set_background(true)
	Audio.duck.set_background(true)
	Audio.duck.set_background(false)
	assert_false(fx.stream_paused, "un seul retour suffit")
