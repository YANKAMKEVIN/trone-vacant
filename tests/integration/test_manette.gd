extends GutTest
## La manette dans le vrai jeu (docs/tech/manette.md) : ses boutons et ses sticks sont dans
## l'InputMap, le stick gauche fait marcher, A presse le bouton d'action offert, un écran se
## parcourt à la croix et A presse la cible tenue, les aides prennent la phrase de la manette.
## L'appareil revient au toucher après chaque test.


func after_each() -> void:
	for axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var e := InputEventJoypadMotion.new()
		e.axis = axis
		e.axis_value = 0.0
		Input.parse_input_event(e)
	Input.flush_buffered_events()
	Manette.force_device(PadDevice.TOUCH)


func _pad_button(button: JoyButton, pressed: bool = true) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = pressed
	return e


func test_input_map_has_the_pad() -> void:
	assert_true(InputMap.action_has_event("interact", _pad_button(JOY_BUTTON_A)), "A : action")
	assert_true(InputMap.action_has_event("menu", _pad_button(JOY_BUTTON_START)), "Start : menu")
	assert_true(InputMap.action_has_event("ui_cancel", _pad_button(JOY_BUTTON_B)), "B : retour")
	assert_true(InputMap.has_action("camera_left"), "stick droit : action créée")
	var still_keys := InputEventKey.new()
	still_keys.physical_keycode = KEY_E
	assert_true(InputMap.action_has_event("interact", still_keys), "le clavier reste")


func test_left_stick_walks() -> void:
	var up := InputEventJoypadMotion.new()
	up.axis = JOY_AXIS_LEFT_Y
	up.axis_value = -1.0
	Input.parse_input_event(up)
	Input.flush_buffered_events()
	var v := Input.get_vector("move_left", "move_right", "move_back", "move_forward", 0.0)
	assert_almost_eq(v.y, 1.0, 0.01, "stick vers le haut : vers l'avant")
	assert_true(Manette.is_pad(), "le stick poussé fait reconnaître la manette")


func test_a_presses_the_offered_action_button() -> void:
	var button := ContextButton.new()
	add_child_autofree(button)
	var count := [0]
	button.pressed.connect(func() -> void: count[0] += 1)
	button._unhandled_input(_pad_button(JOY_BUTTON_A))
	assert_eq(count[0], 0, "rien d'offert : A ne fait rien")
	button.offer("parler")
	button._unhandled_input(_pad_button(JOY_BUTTON_A))
	assert_eq(count[0], 1, "offert : A le presse")
	button._unhandled_input(_pad_button(JOY_BUTTON_A, false))
	assert_eq(count[0], 1, "le relâché ne compte pas")


func test_a_screen_is_walked_with_the_dpad() -> void:
	var screen := Control.new()
	screen.size = Vector2(1920, 1080)
	PadNavigator.screen_root(screen)
	var column := VBoxContainer.new()
	column.position = Vector2(200, 200)
	screen.add_child(column)
	var buttons: Array[Button] = []
	for i in 3:
		var b := Button.new()
		b.custom_minimum_size = Vector2(400, 120)
		b.text = str(i)
		column.add_child(b)
		buttons.append(b)
	buttons[1].disabled = true
	add_child_autofree(screen)
	await wait_process_frames(2)
	Manette.force_device(PadDevice.PAD)
	var nav: PadNavigator = Manette.navigator
	nav.refresh()
	assert_eq(nav.screen, screen)
	assert_eq(nav.focus, buttons[0], "première cible dans l'ordre")
	assert_false(buttons[1] in nav.candidates, "un bouton grisé n'est pas une cible")
	nav.move(Vector2i(0, 1))
	assert_eq(nav.focus, buttons[2], "la croix saute le bouton grisé")
	var pressed := [0]
	buttons[2].pressed.connect(func() -> void: pressed[0] += 1)
	nav._unhandled_input(_pad_button(JOY_BUTTON_A))
	assert_eq(pressed[0], 1, "A presse la cible tenue")
	Manette.force_device(PadDevice.TOUCH)
	nav._unhandled_input(_pad_button(JOY_BUTTON_A))
	assert_eq(pressed[0], 1, "au toucher, le parcours se tait")


## Bug CI du 14 décembre : la vitesse du combat, seule cible avant le tour du joueur, gardait le
## focus quand les grandes actions apparaissaient ; FRAPPER (`pad_premier`) doit le prendre.
func test_an_appearing_first_action_takes_the_focus() -> void:
	var screen := Control.new()
	screen.size = Vector2(1920, 1080)
	PadNavigator.screen_root(screen)
	var speed := Button.new()
	speed.position = Vector2(1700, 40)
	speed.size = Vector2(150, 128)
	screen.add_child(speed)
	var strike := Button.new()
	strike.position = Vector2(1500, 600)
	strike.size = Vector2(380, 128)
	strike.set_meta("pad_premier", true)
	strike.visible = false
	screen.add_child(strike)
	add_child_autofree(screen)
	await wait_process_frames(1)
	Manette.force_device(PadDevice.PAD)
	var nav: PadNavigator = Manette.navigator
	nav.refresh()
	assert_eq(nav.focus, speed, "seule cible : la vitesse")
	strike.visible = true
	nav.refresh()
	assert_eq(nav.focus, strike, "les actions apparaissent : FRAPPER est tenu")
	nav.move(Vector2i(0, -1))
	nav.refresh()
	assert_eq(nav.focus, speed, "le joueur peut repartir vers la vitesse, le focus y reste")


func test_screen_rules_and_declared_targets() -> void:
	var screen := Control.new()
	screen.size = Vector2(1920, 1080)
	PadNavigator.screen_root(screen)
	var card := Control.new()
	card.position = Vector2(100, 100)
	card.size = Vector2(300, 200)
	var hits := [0]
	PadNavigator.target(card, func() -> void: hits[0] += 1)
	screen.add_child(card)
	var hidden := Button.new()
	hidden.position = Vector2(600, 100)
	hidden.size = Vector2(300, 200)
	hidden.set_meta("pad_ignore", true)
	screen.add_child(hidden)
	add_child_autofree(screen)
	await wait_process_frames(1)
	Manette.force_device(PadDevice.PAD)
	var nav: PadNavigator = Manette.navigator
	nav.refresh()
	assert_eq(nav.candidates, [card] as Array[Control], "cible déclarée oui, bouton ignoré non")
	PadNavigator.press(card)
	assert_eq(hits[0], 1, "le geste déclaré est joué")
	screen.visible = false
	nav.refresh()
	assert_null(nav.focus, "écran caché : plus rien n'est tenu")


func test_hints_take_the_pad_sentence() -> void:
	var hint := {"texte": "Touche-le.", "texte_manette": "Appuie sur {action}."}
	assert_eq(CoachHint.text_for(hint), "Touche-le.")
	Manette.force_device(PadDevice.PAD)
	assert_eq(CoachHint.text_for(hint), "Appuie sur %s." % Manette.button_word("action"))
	assert_eq(CoachHint.text_for({"texte": "Seul."}), "Seul.", "sans phrase de manette : celle du toucher")
	assert_eq(Manette.fill("{parade} puis {menu}"), "%s puis %s" % [Manette.button_word("parade"),
		Manette.button_word("menu")])
	assert_false(Manette.fill("{parade}").contains("{"), "aucun jeton ne reste")
