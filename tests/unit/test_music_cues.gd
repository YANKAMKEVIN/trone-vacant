extends GutTest
## Musiques branchées par la donnée (`data/audio/declencheurs.json` → « musique », [MusicCues]) :
## phases du duel d'Essomba (66 % et 33 % de ses points de vie), boss du siège, trois fins, jingle
## de fin de chapitre. Aucun son réel n'est joué : les lecteurs sont des enregistreurs.

var music: Array[String] = []
var jingles: Array[String] = []


func before_each() -> void:
	music.clear()
	jingles.clear()
	MusicCues.music_sink = func(id: String) -> void: music.append(id)
	MusicCues.jingle_sink = func(id: String) -> void: jingles.append(id)


func after_each() -> void:
	MusicCues.music_sink = Callable()
	MusicCues.jingle_sink = Callable()


func _enemy(id: String, hp: int, max_hp: int) -> Combatant:
	var c := Combatant.new()
	c.base_id = id
	c.hp = hp
	c.max_hp = max_hp
	return c


func test_every_referenced_music_exists() -> void:
	var catalog := AudioCatalog.load_default()
	var ids: Array[String] = [MusicCues.chapter_jingle()]
	for spec: Dictionary in SoundCues.data().musique.combat.phases.values():
		for id: String in spec.musiques:
			ids.append(id)
	for entry: Dictionary in SoundCues.data().musique.combat.rencontres.values():
		if entry.has("musique"):
			ids.append(str(entry.musique))
	for id: String in SoundCues.data().musique.fins.values():
		ids.append(id)
	for id in ids:
		assert_false(catalog.music(id).is_empty(), "musique inconnue : %s" % id)


func test_every_encounter_exists_and_has_its_target() -> void:
	var encounters := DataFile.load_dict("res://data/battle/rencontres.json")
	for id: String in SoundCues.data().musique.combat.rencontres:
		assert_true(encounters.has(id), "rencontre inconnue : %s" % id)
		var target := str(MusicCues.phases(id).get("cible", ""))
		if target.is_empty():
			continue
		var found := false
		for e: Dictionary in encounters[id].ennemis:
			found = found or str(e.id).begins_with(target)
		assert_true(found, "%s : aucun ennemi « %s »" % [id, target])


func test_essomba_duel_changes_phase_at_66_and_33_percent() -> void:
	var id := "ch14_essomba_1"
	assert_eq(MusicCues.battle_track(id), "duel_essomba_phase1")
	assert_eq(MusicCues.phase_for(id, 1.0), 0)
	assert_eq(MusicCues.phase_for(id, 0.67), 0)
	assert_eq(MusicCues.phase_for(id, 0.66), 1)
	assert_eq(MusicCues.phase_for(id, 0.34), 1)
	assert_eq(MusicCues.phase_for(id, 0.33), 2)
	assert_eq(MusicCues.phase_for(id, 0.0), 2)
	assert_eq(MusicCues.battle_track(id, 1), "duel_essomba_phase2")
	assert_eq(MusicCues.battle_track(id, 2), "duel_essomba_phase3")
	assert_eq(MusicCues.battle_track(id, 9), "duel_essomba_phase3", "au-delà : la dernière")


func test_phase_never_goes_back_when_essomba_heals() -> void:
	assert_eq(MusicCues.phase_for("ch14_essomba_2", 0.9, 2), 2)


func test_every_essomba_fight_has_the_three_phases() -> void:
	for id in ["ch14_essomba_1", "ch14_essomba_2", "ch14_essomba_couronnement",
			"ch14_essomba_prix_fort", "ch14_essomba_exil"]:
		assert_eq(MusicCues.battle_track(id, 2), "duel_essomba_phase3", id)


func test_target_ratio_reads_essomba_only() -> void:
	var enemies := [_enemy("essomba", 330, 1000), _enemy("garde_palais", 10, 10)]
	assert_almost_eq(MusicCues.target_ratio("ch14_essomba_1", enemies), 0.33, 0.001)
	assert_eq(MusicCues.target_ratio("ch14_essomba_1", [_enemy("garde_palais", 1, 10)]), 1.0)
	assert_eq(MusicCues.target_ratio("ch14_essomba_1", []), 1.0)


func test_siege_bosses_play_the_boss_music() -> void:
	for id in ["ch14_modou", "ch14_bakary", "ch14_kouassi", "ch14_kouassi_seule"]:
		assert_eq(MusicCues.battle_track(id), "boss_siege", id)
		assert_true(MusicCues.phases(id).is_empty(), id)
		assert_eq(MusicCues.phase_for(id, 0.1), 0, "un boss n'a pas de phases")


func test_ordinary_fight_keeps_the_ordinary_music() -> void:
	assert_eq(MusicCues.battle_track("ch14_breche"), "")
	assert_eq(MusicCues.battle_track(""), "")


func test_each_ending_has_its_music_played_once() -> void:
	assert_eq(MusicCues.ending("couronnement"), "fin_couronnement")
	assert_eq(MusicCues.ending("prix_fort"), "fin_prix_fort")
	assert_eq(MusicCues.ending("exil"), "fin_exil")
	assert_true(MusicCues.play_ending("exil"))
	assert_false(MusicCues.play_ending("inconnue"))
	assert_eq(music, ["fin_exil"] as Array[String])


func test_each_epilogue_scene_plays_its_ending() -> void:
	for fin in ["couronnement", "prix_fort", "exil"]:
		var scene := DataFile.load_dict("res://data/recit/scenes/ch14_palais_06_%s.json" % fin)
		var found := false
		for step: Dictionary in scene.etapes:
			if step.get("evenement", "") == "musique":
				found = true
				assert_eq(step.fin, fin)
		assert_true(found, fin)


func test_chapter_jingle_only_for_a_chapter_that_just_finished() -> void:
	var flags := {"prologue.fini": true, "chapitre1.fini": true}
	var before := MusicCues.finished_ids({"prologue.fini": true})
	assert_eq(before, ["prologue"])
	assert_eq(MusicCues.just_finished(before, flags), ["chapitre1"] as Array[String])
	assert_eq(MusicCues.just_finished(MusicCues.finished_ids(flags), flags), [] as Array[String])
	assert_true(MusicCues.play_jingle())
	assert_eq(jingles, ["jingle_chapitre"] as Array[String])


func test_last_chapter_has_its_ending_music_instead_of_the_jingle() -> void:
	var flags := {"chapitre14.fini": true}
	assert_eq(MusicCues.just_finished([], flags).has("chapitre14"), false)
