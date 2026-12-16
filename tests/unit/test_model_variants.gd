extends GutTest
## Deux versions des modèles de personnages (décision de Kevin du 15 décembre) : la détaillée
## `<nom>_haut.glb` au niveau haut (S23 à S25), l'allégée du S21 ailleurs ou si la détaillée manque.

const KAME := "res://assets/personnages/kame/kame.glb"


func _found(_path: String) -> bool:
	return true


func _missing(_path: String) -> bool:
	return false


func test_high_path_sits_next_to_the_model() -> void:
	assert_eq(ModelVariants.high_path(KAME), "res://assets/personnages/kame/kame_haut.glb")
	assert_eq(ModelVariants.high_path(""), "")
	assert_true(ModelVariants.is_high("res://a/kame_haut.glb"))
	assert_false(ModelVariants.is_high(KAME))


func test_high_tier_loads_the_detailed_version_when_it_exists() -> void:
	assert_eq(ModelVariants.pick(KAME, ModelVariants.HIGH, _found), ModelVariants.high_path(KAME))


func test_high_tier_falls_back_to_the_light_version() -> void:
	assert_eq(ModelVariants.pick(KAME, ModelVariants.HIGH, _missing), KAME)


func test_light_tier_never_loads_the_detailed_version() -> void:
	assert_eq(ModelVariants.pick(KAME, ModelVariants.LIGHT, _found), KAME)
	assert_eq(ModelVariants.pick(KAME, "inconnu", _found), KAME)


func test_no_double_suffix() -> void:
	var high := ModelVariants.high_path(KAME)
	assert_eq(ModelVariants.pick(high, ModelVariants.HIGH, _found), high)
	assert_eq(ModelVariants.pick("", ModelVariants.HIGH, _found), "")


func test_default_lookup_uses_the_resource_loader() -> void:
	# Aucun `_haut.glb` de Kamé dans le dépôt pour l'instant : la version légère reste chargée.
	if ResourceLoader.exists(ModelVariants.high_path(KAME)):
		pass_test("version haute de Kamé présente")
		return
	assert_eq(ModelVariants.pick(KAME, ModelVariants.HIGH), KAME)
