extends GutTest
## Point 72 : explications contextuelles, une fois par partie.

func test_each_tip_has_a_flag_and_a_text() -> void:
	for type: String in BattleTips.data().astuces:
		var tip: Dictionary = BattleTips.data().astuces[type]
		assert_true(String(tip.drapeau).begins_with("aide.combat."), type)
		assert_false(String(tip.texte).is_empty(), type)

func test_a_tip_is_pending_until_its_flag_is_set() -> void:
	assert_false(BattleTips.pending("faiblesse", {}).is_empty())
	assert_true(BattleTips.pending("faiblesse", {"aide.combat.faiblesse": true}).is_empty())
	assert_true(BattleTips.pending("degats", {}).is_empty(), "pas d'astuce pour un coup ordinaire")

func test_the_tip_shows_then_fades_away() -> void:
	var hud := Control.new()
	hud.size = Vector2(1920, 1080)
	add_child_autofree(hud)
	var l := BattleTips.show(hud, "Essai")
	assert_eq(l.get_parent(), hud)
	assert_gt(l.position.y, 1080 * 0.5, "en bas de l'écran")
	await wait_seconds(0.4)
	assert_gt(l.modulate.a, 0.9)
	var total := float(BattleTips.data().duree) + 2.0 * float(BattleTips.data().fondu)
	await wait_seconds(total)
	assert_false(is_instance_valid(l), "effacée")
