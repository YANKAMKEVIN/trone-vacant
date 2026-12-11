extends GutTest
## Lecteur de cinématique ([MotionPlayer]) et intro d'une nouvelle partie : tableaux qui se
## fondent, mots qui montent, PASSER au toucher, fin vers le prologue.


func _player() -> MotionPlayer:
	var p := MotionPlayer.create(MotionReel.load_reel("intro"))
	p.playing = false
	add_child_autofree(p)
	return p


func test_first_shot_shows_and_its_line_writes_itself() -> void:
	var p := _player()
	p.seek(3.0)
	var back := p.get_node("Tableau0") as TextureRect
	assert_true(back.visible, "premier tableau visible")
	assert_not_null(back.texture)
	assert_gt(back.size.x, p.size.x, "le tableau déborde : la caméra peut glisser")
	var caption := p.get_node("Recit")
	assert_eq(caption.get_child_count(), 1, "une ligne de récit")
	var row := caption.get_child(0) as HBoxContainer
	var first := row.get_child(0).get_child(0) as Label
	var last := row.get_child(row.get_child_count() - 1).get_child(0) as Label
	assert_eq(first.modulate.a, 1.0, "les mots sont posés")
	assert_eq(last.modulate.a, 1.0)
	p.seek(0.85)
	first = (p.get_node("Recit").get_child(0) as HBoxContainer).get_child(0).get_child(0) as Label
	assert_lt(first.modulate.a, 1.0, "le premier mot arrive")


func test_two_shots_cross_during_the_fade() -> void:
	var p := _player()
	var reel := p.reel
	p.seek(reel.starts[1] + reel.fade_s * 0.5)
	assert_true((p.get_node("Tableau0") as TextureRect).visible)
	assert_true((p.get_node("Tableau1") as TextureRect).visible)
	assert_almost_eq((p.get_node("Tableau1") as TextureRect).modulate.a, 0.5, 0.01)


func test_title_closes_the_reel() -> void:
	var p := _player()
	p.seek(p.reel.shots_end() + 2.5)
	assert_true((p.get_node("Titre") as Control).visible, "le titre gravé")
	assert_false((p.get_node("Tableau0") as TextureRect).visible)


func test_touch_reveals_skip_then_skip_finishes() -> void:
	var p := _player()
	assert_false(p.skip_button.visible, "PASSER caché au départ")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	p._gui_input(touch)
	assert_true(p.skip_button.visible, "un toucher montre PASSER")
	watch_signals(p)
	p.skip()
	await wait_for_signal(p.finished, 2.0)
	assert_signal_emitted(p, "finished")
	assert_true(p.done)


func test_playing_to_the_end_finishes() -> void:
	var p := _player()
	watch_signals(p)
	p.playing = true
	p.time = p.reel.duration() - 0.05
	await wait_for_signal(p.finished, 2.0)
	assert_signal_emitted(p, "finished")


func test_images_load_lazily() -> void:
	var p := _player()
	p.seek(2.0)
	assert_lte(p.loaded_count(), 2, "on ne charge pas toute l'intro d'un coup")
	for i in p.reel.shots.size():
		p.seek(p.reel.starts[i] + 2.0)
	assert_lte(p.loaded_count(), 3, "au plus trois tableaux en mémoire (S21)")


func test_new_game_plays_the_intro_then_the_prologue() -> void:
	var boot: Boot = load("res://game/boot/boot.tscn").instantiate()
	boot.slot_override = "test_intro"
	add_child_autofree(boot)
	Saves.open("test_intro", preload("res://tests/helpers/memory_file_system.gd").new())
	Saves.reset(Boot.new_game_state())
	boot.play_intro()
	assert_not_null(boot.cinematic, "l'intro joue")
	assert_eq(boot.cinematic.reel.id, "intro")
	assert_null(boot.place, "pas encore de lieu")
	assert_null(boot.title, "l'écran titre est parti")
	boot.cinematic.skip()
	await wait_until(func() -> bool: return boot.place != null, 10.0)
	assert_not_null(boot.place, "le prologue suit l'intro")
	assert_null(boot.cinematic, "la cinématique est retirée")
	assert_eq(boot.place.layout.id, "appartements_aube")
	Saves.capture = Callable()
	Saves.open("partie")
