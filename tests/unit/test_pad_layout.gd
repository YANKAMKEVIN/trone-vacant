extends GutTest
## Manette ([PadLayout], docs/tech/manette.md) : chaque action du jeu a son bouton ou son axe, les
## données réelles sont valides, la famille de la manette se lit à son nom, les boutons se
## dessinent selon la marque, et le stick droit répond avec zone morte, courbe et inversion.

const GAME_ACTIONS := ["move_left", "move_right", "move_forward", "move_back", "run", "interact",
	"menu", "parade", "esquive", "saut"]


func test_real_data_is_valid_and_covers_every_action() -> void:
	var layout := PadLayout.load_default()
	assert_eq(layout.validate(GAME_ACTIONS + ["ui_accept", "ui_cancel", "ui_up", "ui_down", "ui_left",
		"ui_right", "camera_left", "camera_right", "camera_up", "camera_down"]), [] as Array[String])
	var keyboard: Dictionary = DataFile.load_dict("res://data/input/actions.json").get("actions", {})
	for action: String in keyboard:
		assert_true(not layout.button_for(action).is_empty() or not layout.axes_for(action).is_empty(),
			"%s se joue aussi à la manette" % action)


func test_layout_matches_the_milestone() -> void:
	var layout := PadLayout.load_default()
	assert_eq(layout.button_for("interact"), "a", "A : action")
	assert_eq(layout.button_for("ui_cancel"), "b", "B : retour")
	assert_eq(layout.button_for("menu"), "start", "Start : menu du royaume")
	assert_eq(layout.axes_for("move_forward"), ["gauche_y-"] as Array[String], "stick gauche : marcher")
	assert_eq(layout.axes_for("camera_left"), ["droite_x-"] as Array[String], "stick droit : caméra")
	assert_eq(layout.button_for("ui_up"), "haut", "croix : menus")
	for action in ["parade", "esquive", "saut"]:
		assert_ne(layout.button_for(action), "b", "%s ne se confond pas avec le retour" % action)
		assert_ne(layout.button_for(action), "a", "%s ne se confond pas avec l'action" % action)


func test_unknown_names_are_reported() -> void:
	var layout := PadLayout.from_data({"boutons": {"interact": ["z9"]}, "axes": {"move_left": ["gauche_q-", "lt"]},
		"familles": {}})
	var problems := layout.validate(["interact"])
	assert_eq(layout.bindings.size(), 0)
	assert_true(problems.has("bouton inconnu « z9 » pour interact"))
	assert_true(problems.has("axe inconnu « gauche_q- » pour move_left"))
	assert_true(problems.has("axe inconnu « lt » pour move_left"), "un axe sans signe est refusé")
	assert_true(problems.has("action sans manette : interact"))
	assert_true(problems.has("famille absente : generique"))


func test_bindings_carry_godot_indices_and_signs() -> void:
	var layout := PadLayout.from_data({"boutons": {"interact": ["a"]}, "axes": {"move_back": ["gauche_y+"]}})
	assert_eq(str(layout.bindings[0].action), "interact")
	assert_eq(str(layout.bindings[0].kind), "bouton")
	assert_eq(int(layout.bindings[0].index), JOY_BUTTON_A)
	assert_eq(int(layout.bindings[1].index), JOY_AXIS_LEFT_Y)
	assert_eq(float(layout.bindings[1].sign), 1.0)
	assert_eq(layout.actions(), ["interact", "move_back"] as Array[String])


func test_family_is_read_from_the_pad_name() -> void:
	var layout := PadLayout.load_default()
	assert_eq(layout.family_of("Xbox Wireless Controller"), "xbox")
	assert_eq(layout.family_of("DualSense Wireless Controller"), "playstation")
	assert_eq(layout.family_of("Wireless Controller"), "playstation", "nom Android d'une DualShock 4")
	assert_eq(layout.family_of("Nintendo Switch Pro Controller"), "nintendo")
	assert_eq(layout.family_of("8BitDo SN30 Pro"), "xbox")
	assert_eq(layout.family_of("USB Gamepad"), "generique")
	assert_eq(layout.family_of(""), "generique")


func test_buttons_are_drawn_per_brand() -> void:
	var layout := PadLayout.load_default()
	assert_eq(layout.glyph("a", "xbox"), "A")
	assert_eq(layout.glyph("a", "playstation"), "@croix")
	assert_eq(layout.glyph("y", "playstation"), "@triangle")
	assert_eq(layout.glyph("a", "nintendo"), "B", "le bouton du bas s'appelle B chez Nintendo")
	assert_eq(layout.glyph("rb", "playstation"), "R1")
	assert_eq(layout.action_glyph("interact", "inconnue"), "A", "famille inconnue : la générique")
	assert_eq(layout.action_glyph("pas_une_action", "xbox"), "")


func test_right_stick_turns_the_camera() -> void:
	var layout := PadLayout.from_data({"camera": {"vitesse_rad_s": 2.0, "inclinaison_rad_s": 1.0,
		"zone_morte": 0.2, "courbe": 2.0, "inverser_y": false}})
	assert_eq(layout.look_delta(Vector2(0.15, 0.0), 1.0), Vector2.ZERO, "zone morte")
	assert_almost_eq(layout.look_delta(Vector2(1.0, 0.0), 0.5).x, -1.0, 0.001,
		"au bout : pleine vitesse, même signe qu'un pouce qui glisse à droite")
	assert_gt(layout.look_delta(Vector2(0.0, -1.0), 1.0).y, 0.0, "stick vers le haut : regarder plus haut")
	var half := absf(layout.look_delta(Vector2(0.6, 0.0), 1.0).x)
	assert_lt(half, 1.0, "courbe : précis au milieu de la course")
	assert_almost_eq(layout.look_delta(Vector2(3.0, 0.0), 1.0).x, -2.0, 0.001, "longueur ramenée à 1")
	layout.camera.inverser_y = true
	assert_lt(layout.look_delta(Vector2(0.0, -1.0), 1.0).y, 0.0, "inversion verticale")
