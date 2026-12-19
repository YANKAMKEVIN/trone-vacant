extends GutTest
## Gestes de combat peints ([CombatPoses2D]) : bonne image au bon moment, garde par défaut.

const SHEET := {
	"planche": "res://assets/deux_d/figures/kame.webp",
	"colonnes": 6,
	"gestes": {"garde": 0, "elan": 1, "frappe": 2, "parade": 3, "touche": 4, "victoire": 5},
}


func _worn(row: String) -> Sprite3D:
	var sprite := Sprite3D.new()
	add_child_autofree(sprite)
	CombatPoses2D.wear(sprite, SHEET, row)
	return sprite


func test_wear_starts_in_guard_on_its_row() -> void:
	var right := _worn("droite")
	assert_eq(right.hframes, 6)
	assert_eq(right.vframes, 2)
	assert_eq(right.frame, 0, "garde, rangée droite")
	var left := _worn("gauche")
	assert_eq(left.frame, 6, "garde, rangée gauche")


func test_gestures_on_two_lines_keep_their_frame() -> void:
	# Planches des armes longues (14/12) : trois gestes par ligne, deux lignes par côté.
	var sheet := SHEET.duplicate(true)
	sheet["colonnes"] = 3
	sheet["lignes"] = 2
	sheet["flamme"] = {"touche": [0.25, 0.5]}
	var expected := {"droite": [0, 2, 4, 5], "gauche": [6, 8, 10, 11]}
	for row: String in expected:
		var sprite := Sprite3D.new()
		add_child_autofree(sprite)
		CombatPoses2D.wear(sprite, sheet, row)
		assert_eq(Vector2i(sprite.hframes, sprite.vframes), Vector2i(3, 4))
		var poses := ["garde", "frappe", "touche", "victoire"]
		for i in poses.size():
			CombatPoses2D.show(sprite, poses[i])
			assert_eq(sprite.frame, expected[row][i], "%s, %s" % [poses[i], row])
		CombatPoses2D.show(sprite, "touche")
		assert_almost_eq(CombatPoses2D.flame_of(sprite).x, 0.25 if row == "droite" else 0.75, 0.001)


func test_unknown_pose_falls_back_to_guard() -> void:
	var sprite := _worn("gauche")
	CombatPoses2D.show(sprite, "danse")
	assert_eq(sprite.frame, 6)


func test_strike_winds_up_then_hits_at_the_impact_then_guards() -> void:
	var sprite := _worn("droite")
	var impact := CombatPoses2D.play(sprite, "frappe_lance", 1.0)
	assert_almost_eq(impact, CombatClips.impact_of("frappe_lance"), 0.001)
	assert_eq(sprite.frame, 1, "élan d'abord")
	await wait_seconds(impact - CombatPoses2D.LEAD + 0.03)
	assert_eq(sprite.frame, 2, "la frappe est à l'écran au moment de l'impact")
	await wait_seconds(CombatPoses2D.HOLD_STRIKE + CombatPoses2D.LEAD + 0.05)
	assert_eq(sprite.frame, 0, "retour en garde")


func test_hit_and_parry_return_to_guard() -> void:
	var sprite := _worn("droite")
	CombatPoses2D.play(sprite, "coup_recu", 1.0)
	assert_eq(sprite.frame, 4)
	await wait_seconds(CombatPoses2D.HOLD_HIT + 0.05)
	assert_eq(sprite.frame, 0)
	CombatPoses2D.play(sprite, "parade", 1.0)
	assert_eq(sprite.frame, 3)
	await wait_seconds(CombatPoses2D.HOLD_GUARD + 0.05)
	assert_eq(sprite.frame, 0)


func test_victory_holds_and_fall_is_left_to_the_stage() -> void:
	var sprite := _worn("droite")
	assert_eq(CombatPoses2D.play(sprite, "victoire", 1.0), 0.0)
	assert_eq(sprite.frame, 5)
	assert_eq(CombatPoses2D.play(sprite, "chute", 1.0), -1.0, "la chute est jouée par la scène")


func test_without_combat_sheet_nothing_is_played() -> void:
	var sprite := Sprite3D.new()
	add_child_autofree(sprite)
	assert_eq(CombatPoses2D.play(sprite, "frappe", 1.0), -1.0)
	assert_true(CombatPoses2D.sheet("mariam", "lance").is_empty())


## Largeur peinte (pixels opaques) d'une case de la rangée droite d'une planche de combat.
func _painted_width(image: Image, columns: int, column: int, lines: int = 1) -> int:
	var cell_w := image.get_width() / columns
	var cell_h := image.get_height() / (2 * lines)
	var used := image.get_region(Rect2i(cell_w * (column % columns),
		cell_h * (column / columns), cell_w, cell_h)).get_used_rect()
	return used.size.x


func test_spear_guard_keeps_his_spear_when_hit() -> void:
	# Retour du 12/12 : le soldat touché lâchait sa lance (case peinte sans arme).
	var sheet: Dictionary = Figure2D.entry("garde_essomba")["combat"]["*"]
	var image := (load(sheet["planche"]) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	var columns := int(sheet["colonnes"])
	var guard := _painted_width(image, columns, int(sheet["gestes"]["garde"]), CombatPoses2D.lines(sheet))
	var hit := _painted_width(image, columns, int(sheet["gestes"]["touche"]), CombatPoses2D.lines(sheet))
	assert_gt(float(hit), 0.8 * guard, "la lance dépasse du corps quand il est touché")


func test_forest_beasts_are_painted_with_their_six_gestures() -> void:
	# Contrôle du 12/12 : les loups et le léopard de la forêt restaient des silhouettes.
	for beast in ["loup_gris", "leopard_brumes"]:
		assert_true(Figure2D.has_art(beast), "planche peinte : %s" % beast)
		var sheet := CombatPoses2D.sheet(beast, "")
		assert_false(sheet.is_empty(), "gestes de combat : %s" % beast)
		assert_eq((sheet["gestes"] as Dictionary).size(), 6)


func test_training_post_is_slender_like_the_painted_posts() -> void:
	# Retour du S24 (13/12) : le poteau du premier plan, trapu et court à côté des poteaux peints.
	assert_gte(Figure2D.height_m("poteau"), 2.0, "aussi haut que les poteaux de la cour")
	var image := (load(Figure2D.entry("poteau")["planche"]) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	var used := image.get_region(Rect2i(0, 0, image.get_width(), image.get_height() / 4)).get_used_rect()
	assert_lt(float(used.size.x) / used.size.y, 0.3, "élancé, pas une souche")


func test_kame_torch_is_painted_with_six_gestures() -> void:
	# Retour du 14/12 : contre les loups et le léopard, Kamé tenait une flamme qui flottait, sans torche
	# dessinée ni posture de combat.
	var sheet := CombatPoses2D.sheet("kame", "torche")
	assert_false(sheet.is_empty(), "planche de gestes avec la torche")
	assert_ne(sheet["planche"], CombatPoses2D.sheet("kame", "lance")["planche"], "pas la planche de la lance")
	assert_eq((sheet["gestes"] as Dictionary).size(), 6)


func test_a_sabre_thrust_keeps_the_sabre() -> void:
	# Défaut vu le 14/12 au duel de Ramata : la Danse des lames finit par un estoc, geste de corps
	# « frappe_lance », et Kamé sortait sa lance.
	for beat in 4:
		var usage := BattleMotions.usage("danse_des_lames", "sabre", "melee", beat)
		assert_eq(CombatPoses2D.weapon_of(usage), "sabre", "coup %d" % beat)
	assert_eq(CombatPoses2D.weapon_of("frappe_masse"), "masse")
	assert_eq(CombatPoses2D.weapon_of("garde"), "")
