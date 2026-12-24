extends GutTest
## La conséquence précède sa réplique : l'eau revient réellement avant d'être annoncée.


func test_the_water_is_restored_before_its_announcement_without_changing_the_reward() -> void:
	var flags := {"quete.puits": "cristal", "province.hautes_savanes": true}
	var runner := StoryRunner.new(StoryCatalog.shared().scene("ch5_q_puits_2"), flags)
	var step := runner.start()
	assert_eq(flags["quete.puits"], "cristal", "Kamé commence par proposer l'essai")
	var seen_water := false
	var acts := 0
	for guard in 20:
		if runner.finished: break
		if runner.current_kind() == "dit" and step.get("dit") == "femme_puits":
			seen_water = true
			assert_eq(flags["quete.puits"], "finie", "la pompe ne doit pas se réveiller après la surprise")
			assert_eq(str(step.get("plan", "")), "insert")
			assert_eq(str(step.get("objet", "")), "puits", "le dialogue montre sa conséquence")
		if step.get("evenement") == "acte":
			acts += 1
			assert_eq(str(step.get("acte", "")), "puits_muet")
			assert_true(seen_water, "la reconnaissance vient après le retour de l'eau")
		step = runner.advance()
	assert_true(seen_water)
	assert_true(runner.finished)
	assert_eq(acts, 1, "aucune récompense doublée")
	assert_false(flags.get("region.savanes.rallume", false), "le Tribut reste à résoudre")


func test_reloading_during_the_water_announcement_keeps_the_pending_act() -> void:
	var scene := StoryCatalog.shared().scene("ch5_q_puits_2")
	var flags := {"quete.puits": "cristal"}
	var runner := StoryRunner.new(scene, flags, StoryLog.new(), true)
	runner.start()
	runner.advance() # pause de remise en marche
	runner.advance() # annonce de la femme
	var saved := flags.duplicate(true)
	var restored := StoryRunner.new(scene, saved, StoryLog.new(), true)
	assert_eq(str(restored.start().get("dit", "")), "femme_puits")
	assert_eq(saved["quete.puits"], "finie")
	var act := restored.advance()
	assert_eq(str(act.get("evenement", "")), "acte")
	assert_true(ProvinceEvents.apply(saved, "acte", act), "la récompense reste à attribuer")
	restored.checkpoint_after_event()
	var after_act := StoryRunner.new(scene, saved, StoryLog.new(), true)
	after_act.start()
	assert_true(after_act.finished)
	assert_false(ProvinceEvents.apply(saved, "acte", act), "un nouvel arrêt ne double pas l'acte")
