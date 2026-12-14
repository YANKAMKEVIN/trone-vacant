extends GutTest
## Le contrôle sans fenêtre parcourt aussi les soins, pas uniquement les cibles ennemies.


func test_every_capture_target_shape_returns_a_typed_uid_array() -> void:
	var helper := load("res://tools/capture/capture_mouvements_impl.gd").new() as RefCounted
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	for kind in ["soi", "allie", "allies", "allie_tombe", "ennemi", "ennemis", "deux_ennemis"]:
		var targets: Array = helper.call("_targets", battle, "alma", kind)
		assert_eq(targets.get_typed_builtin(), TYPE_STRING, kind)
		assert_false(targets.is_empty(), kind)
		for uid in targets:
			assert_not_null(battle.find(uid))
