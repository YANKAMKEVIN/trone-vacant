extends GutTest
## Rejoue les vraies scènes avec leurs sauts et drapeaux, sans remplacer leurs répliques.


func _play(id: String, flags: Dictionary, choice: int = 0) -> Array[String]:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(id), flags)
	var lines: Array[String] = []
	runner.start()
	var guard := 0
	while not runner.finished and guard < 300:
		guard += 1
		if runner.current_kind() == "dit": lines.append(str(runner.current().get("texte", "")))
		if runner.current_kind() == "choix": runner.choose(choice)
		else: runner.advance()
	assert_true(runner.finished, "la branche se termine : " + id)
	return lines


func test_both_hands_preserve_the_key_and_the_chosen_memory() -> void:
	for choice in 2:
		var flags := {}
		_play("prologue_07", flags, choice)
		assert_eq(str(flags["prologue.main"]), "nale" if choice == 0 else "alma")
		assert_true(flags["objet.demi_cle_aube"], "aucun choix ne bloque l’objet indispensable")


func test_truth_and_lie_give_distinct_flags_and_a_later_response() -> void:
	for choice in 2:
		var flags := {"allegeance.tidiane": 15}
		_play("ch1_04_aveu", flags, choice)
		assert_eq(flags.get("ch1.aveu", false), choice == 0)
		assert_eq(flags.get("ch1.mensonge", false), choice == 1)
		assert_eq(flags["allegeance.tidiane"], 18 if choice == 0 else 15)
		var later := _play("ch2_02_maitrise", flags)
		assert_eq(later.has("Tu m'as menti, une fois. Tu avais douze ans, et tu revenais de la Forêt."), choice == 1)


func test_any_scout_fight_can_carry_tidiane_wounded_branch() -> void:
	for group in ["", "eclaireurs_1", "eclaireurs_2", "eclaireurs_3"]:
		var flags := {"allegeance.tidiane": 10}
		if not group.is_empty(): flags["tombe." + group + ".tidiane"] = true
		_play("ch1_04_retour", flags)
		assert_eq(flags["ch1.tidiane"], "sauve" if group.is_empty() else "blesse")
		assert_eq(flags["allegeance.tidiane"], 15 if group.is_empty() else 10)


func test_mercy_changes_the_last_exchange_but_both_paths_reach_adulthood() -> void:
	for mercy in [true, false]:
		var flags := {"trace.misericorde": mercy}
		var lines := _play("ch1_07_saut", flags)
		assert_eq(lines.has("Il est reparti. Je ne l'ai pas blessé."), mercy)
		assert_eq(lines.has("Il est reparti. Je l'ai frappé, pourtant."), not mercy)
		assert_true(flags["chapitre1.fini"])
		assert_eq(flags["ch2.etape"], "retour")


func test_the_lesson_acknowledges_a_hero_who_never_fell() -> void:
	for stopped in [false, true]:
		var flags := {}
		EncounterField.record(flags, "tidiane_1", {"resultat": "defaite", "entrainement_arrete": stopped})
		var lines := _play("ch1_03_cour", flags)
		assert_eq(lines.has("(Il tend une gourde.) Tu ne lâches rien, toi. Bois."), stopped)
		assert_eq(lines.has("Tes appuis tiennent. Maintenant, apprends quand garder ton souffle."), stopped)
		assert_eq(lines.has("(Il tend une gourde.) Bois. Personne ne gagne son premier duel ici."), not stopped)
		assert_true(flags["deblocage.defendre"])
		assert_true(flags["deblocage.objets"])


func test_tidiane_hears_the_chosen_memory_without_changing_allegiance() -> void:
	var memories := {"nale": "Sa main. C'est ça qui me revient : sa main dans la mienne.",
		"alma": "Sa voix. Elle me demandait de protéger Alma. Et moi, je serrais la main de ma sœur.",
		"": "Oui. Surtout sa voix."}
	for hand: String in memories:
		var flags := {"allegeance.tidiane": 18}
		if not hand.is_empty(): flags["prologue.main"] = hand
		var lines := _play("ch2_tidiane_1", flags)
		for variant: String in memories:
			assert_eq(lines.has(memories[variant]), hand == variant)
		assert_true(lines.has("Moi, rien. Sékou dit qu'on m'a trouvé devant la porte. Comme toi, en somme."))
		assert_true(flags["indice.tidiane_1"])
		assert_eq(flags["allegeance.tidiane"], 18, "le souvenir intime n'est pas une récompense stratégique")
