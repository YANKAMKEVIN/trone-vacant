extends GutTest
## L'objet explique son effet avant la sélection de cible, dans les deux langues.


var _language: String


func before_each() -> void:
	_language = I18n.language()
	I18n.set_language("fr")


func after_each() -> void:
	I18n.set_language(_language)


func test_combat_items_show_effect_and_action_weight_in_both_languages() -> void:
	var b := Battle.create(BattleCatalog.shared(), "ch1_tidiane_2", 3)
	b.items = {"baume": 2, "sel_de_reveil": 1, "tonique": 1, "remede": 1}
	var menu := BattleMenu.new(b)
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var rows := menu.entries(b.find("kame"), "objets")
		for row: Dictionary in rows:
			if row.kind != "objet": continue
			var effect := BagModel.effect_text(str(row.id), b.catalog.items[row.id], b.catalog)
			assert_true(str(row.detail).begins_with(effect))
			assert_true(str(row.detail).ends_with(I18n.t("Action rapide")))
			match str(row.id):
				"baume": assert_true(str(row.detail).contains("60"))
				"sel_de_reveil": assert_true(str(row.detail).contains("25"))
				"tonique": assert_true(str(row.detail).contains("30"))
			assert_ne(str(row.detail), "Action rapide")
			assert_ne(str(row.detail), "Quick action")


func test_effect_uses_the_battle_values_instead_of_a_stale_shared_item() -> void:
	assert_eq(BagModel.effect_text("baume", {"soin": 77, "cible": "allie"}),
		"Rend 77 PV à un allié.")


func test_revival_is_disabled_until_an_ally_falls_without_spending_an_item() -> void:
	var b := Battle.create(BattleCatalog.shared(), "ch1_tidiane_2", 3)
	b.items = {"sel_de_reveil": 1}
	var menu := BattleMenu.new(b)
	var kame := b.find("kame")
	var rows := menu.entries(kame, "objets")
	assert_false(bool(rows[0].enabled), "aucune sélection vide quand tout le monde est debout")
	assert_true(str(rows[0].reason).contains(I18n.t("Aucune cible.")))
	var fatou := Combatant.from_profile("fatou", b.catalog.fighters.fatou, Combatant.ALLY, 1)
	b.fighters.append(fatou)
	fatou.hp = 0
	rows = menu.entries(kame, "objets")
	assert_true(bool(rows[0].enabled), "l'objet redevient disponible pour une vraie cible")
	assert_eq(menu.target_choices(kame, "objet", "sel_de_reveil"), [fatou.uid] as Array[String])
	assert_eq(int(b.items.sel_de_reveil), 1, "consulter les menus n'utilise aucun objet")
