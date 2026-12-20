extends GutTest
## La pose des combattants d'une rencontre ([BattleRoster]) : l'équipe d'abord, puis les ennemis ;
## les doublons reçoivent un numéro et une lettre, un renfort commence hors du terrain.


func _battle(id: String) -> Battle:
	return Battle.create(BattleCatalog.shared(), id, 1)


func test_team_is_posed_before_the_enemies() -> void:
	var b := _battle("ch1_loups")
	assert_eq(b.fighters.size(), 3)
	assert_eq(b.fighters[0].side, Combatant.ALLY)
	assert_eq(b.fighters[1].side, Combatant.ENEMY)
	assert_eq(b.fighters[2].side, Combatant.ENEMY)
	assert_eq(b.fighters[0].base_id, "kame")
	assert_true(b.fighters[0].active)


func test_duplicate_enemies_get_a_number_and_a_letter() -> void:
	var b := _battle("ch1_loups")
	var enemies := b.side_of(Combatant.ENEMY, true)
	assert_eq(enemies.size(), 2)
	assert_eq(enemies[0].uid, "loup_gris#1")
	assert_eq(enemies[1].uid, "loup_gris#2")
	assert_true(enemies[0].display_name.ends_with(" A"))
	assert_true(enemies[1].display_name.ends_with(" B"))


func test_a_single_enemy_keeps_its_plain_uid() -> void:
	var b := _battle("ch5_la_borgne")
	assert_not_null(b.find("la_borgne"))


func test_a_reinforcement_starts_off_the_field() -> void:
	var b := _battle("ch5_la_borgne")
	var standing := b.side_of(Combatant.ENEMY)
	var all_enemies := b.side_of(Combatant.ENEMY, true)
	assert_eq(all_enemies.size(), 3)
	assert_eq(standing.size(), 2, "le renfort attend d'être appelé")


func test_every_fighter_starts_with_the_catalog_energy() -> void:
	var b := _battle("ch1_loups")
	for c in b.fighters:
		assert_eq(c.energy, int(b.catalog.rule("energie.depart", 40)))
