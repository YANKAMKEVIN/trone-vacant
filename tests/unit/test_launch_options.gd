extends GutTest


func test_parse_all_options() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--bot=salle_du_trone", "--graphismes=bas", "--mesure-perf=15"]))
	assert_eq(o.bot, "salle_du_trone")
	assert_eq(o.debug_start, "salle_du_trone", "le bot part de son lieu")
	assert_eq(o.graphics, "bas")
	assert_eq(o.perf_seconds, 15.0)
	assert_eq(o.unknown, [] as Array[String])


func test_slots_never_touch_the_player_game() -> void:
	assert_eq(LaunchOptions.parse(PackedStringArray()).save_slot(), "partie")
	assert_eq(LaunchOptions.parse(PackedStringArray(["--depart=x"])).save_slot(), "debug")
	assert_eq(LaunchOptions.parse(PackedStringArray(["--bot=x"])).save_slot(), "bot")


func test_unknown_and_bad_values_are_reported() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--vite", "--mesure-perf=abc"]))
	assert_eq(o.unknown, ["--vite", "--mesure-perf=abc"] as Array[String])
	assert_eq(o.perf_seconds, 0.0)


func test_is_ours() -> void:
	assert_true(LaunchOptions.is_ours("--bot=x"))
	assert_false(LaunchOptions.is_ours("--path"))


func test_combat_option() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--combat=essai_gardes"]))
	assert_eq(o.combat, "essai_gardes")
	assert_true(o.unknown.is_empty())
	assert_true(LaunchOptions.is_ours("--combat=essai_gardes"))


func test_story_option() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--recit=essai_chanson"]))
	assert_eq(o.story, "essai_chanson")
	assert_eq(o.unknown, [])
	assert_true(LaunchOptions.is_ours("--recit=essai_chanson"))


func test_tried_graphics_settings_option() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--graphismes=moyen", "--reglages=msaa:0,fxaa:true"]))
	assert_eq(o.graphics_overrides, "msaa:0,fxaa:true")
	assert_eq(o.unknown, [] as Array[String])
	assert_true(LaunchOptions.is_ours("--reglages=msaa:0"))
