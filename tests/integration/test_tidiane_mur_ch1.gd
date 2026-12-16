extends GutTest
## Chapitre 1, forêt : Tidiane allié peut lancer « Mur de l'École » sur son tour, et il est au moins
## aussi fort que Kamé (retours de Kevin du 15 décembre).


func _battle() -> Battle:
	var b := Battle.create(BattleCatalog.shared(), "ch1_eclaireurs_1", 3)
	b.start()
	return b


func test_tidiane_can_cast_the_school_wall_at_the_start() -> void:
	var b := _battle()
	var tidiane: Combatant = null
	for c in b.side_of(Combatant.ALLY):
		if c.base_id == "tidiane":
			tidiane = c
	assert_not_null(tidiane)
	assert_true("mur_de_l_ecole" in tidiane.techniques)
	assert_eq(b.rules.technique_reason(tidiane, "mur_de_l_ecole"), "", "pas de raison de refus")
	assert_gte(tidiane.energy, 30)


func test_tidiane_ally_is_not_weaker_than_kame() -> void:
	var f := BattleCatalog.shared().fighters
	assert_gte(int(f.tidiane.stats.force), int(f.kame.stats.force))
	assert_gte(int(f.tidiane.stats.vitesse), int(f.kame.stats.vitesse))
