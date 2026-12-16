extends GutTest
## Les rappels d'un geste ancien ne remplacent ni un nouveau coup, ni une chute.

const SHEET := {
	"planche": "res://assets/deux_d/figures/kame.webp", "colonnes": 6,
	"gestes": {"garde": 0, "elan": 1, "frappe": 2, "parade": 3, "touche": 4, "victoire": 5},
}


func _body() -> Sprite3D:
	var body := Sprite3D.new()
	add_child_autofree(body)
	CombatPoses2D.wear(body, SHEET, "droite")
	return body


func test_an_old_hit_does_not_restore_guard_during_the_next_attack() -> void:
	var body := _body()
	CombatPoses2D.play(body, "coup_recu", 1.0)
	await wait_seconds(0.15)
	CombatPoses2D.play(body, "frappe_lance", 1.0)
	await wait_seconds(0.19)
	assert_eq(body.frame, 1, "l'ancien retour en garde ne coupe plus la préparation")


func test_a_fall_or_manual_guard_cancels_the_pending_strike() -> void:
	for pose in ["chute", "victoire"]:
		var body := _body()
		CombatPoses2D.play(body, "frappe_lance", 1.0)
		CombatPoses2D.play(body, pose, 1.0)
		await wait_seconds(0.9)
		assert_eq(body.frame, 4 if pose == "chute" else 5)


func test_changing_weapon_invalidates_the_old_pose_callbacks() -> void:
	var body := _body()
	CombatPoses2D.play(body, "frappe_lance", 1.0)
	CombatPoses2D.wear(body, SHEET, "gauche", "parade")
	await wait_seconds(0.9)
	assert_eq(body.frame, 9)


func test_a_late_hit_does_not_make_a_fallen_body_stand_up() -> void:
	var body := _body()
	CombatPoses2D.play(body, "chute", 1.0)
	CombatPoses2D.play(body, "coup_recu", 1.0)
	await wait_seconds(0.4)
	assert_eq(body.frame, 4)
	CombatPoses2D.show(body, "garde")
	CombatPoses2D.play(body, "frappe_lance", 1.0)
	assert_eq(body.frame, 1, "une relève explicite réautorise les gestes")
