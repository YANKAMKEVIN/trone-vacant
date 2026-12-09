extends GutTest
## Réglages du combat : vitesse ×1 / ×1,5 / ×2 gardée, fichier abîmé sans conséquence.

const PATH: String = "user://test_combat_reglages.json"


func after_each() -> void:
	DirAccess.remove_absolute(PATH)


func test_speed_cycles_and_is_kept() -> void:
	var s := BattleSettings.load_from(PATH)
	assert_eq(s.speed(), 1.0)
	assert_eq(s.cycle_speed(), 1.5)
	assert_eq(s.cycle_speed(), 2.0)
	assert_eq(BattleSettings.load_from(PATH).speed(), 2.0, "gardée")
	assert_eq(s.cycle_speed(), 1.0, "puis retour à ×1")


func test_broken_file_gives_defaults() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("{pas du json")
	f = null
	var s := BattleSettings.load_from(PATH)
	assert_eq(s.speed(), 1.0)
	assert_false(s.reduced_motion)


func test_speed_never_touches_thinking_time() -> void:
	assert_true(BattleSettings.presentation()["vitesses"].all(func(v: float) -> bool: return v >= 1.0),
		"elle n'accélère que les animations ; le temps de réflexion reste illimité")
