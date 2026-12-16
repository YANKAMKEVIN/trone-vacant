extends GutTest
## QA interface du chapitre 1 : états grisés visibles, bilan défilant, bouton toujours à l'écran.


func test_disabled_combat_button_is_dimmed() -> void:
	var b := Button.new()
	add_child_autofree(b)
	b.disabled = true
	CombatUi.dim_if_disabled(b)
	assert_lt(b.modulate.a, 0.6)
	b.disabled = false
	CombatUi.dim_if_disabled(b)
	assert_eq(b.modulate, Color.WHITE)


func test_long_results_scroll_and_keep_the_button_outside() -> void:
	var team: Array = []
	for i in 4:
		team.append({"id": "kame", "pv": 10, "pv_max": 40})
	var panel := ResultsPanel.create({"resultat": "victoire", "tours": 5, "equipe": team,
		"progression": [], "bestiaire": {}}, BattleCatalog.shared(), [])
	add_child_autofree(panel)
	await get_tree().process_frame
	assert_not_null(panel.scroll)
	assert_false(panel.scroll.is_ancestor_of(panel.button), "Continuer reste hors du défilement")
	assert_true(panel.scroll.is_ancestor_of(panel.rows))
