extends GutTest
var previous_language: String
func before_each() -> void:
 previous_language = I18n.language()
func after_each() -> void:
 I18n.set_language(previous_language)

func _scene(steps: Array) -> StoryScene:
 return StoryScene.from_data({"id":"checkpoint_essai", "etapes":steps})

func _loaded(flags: Dictionary) -> Dictionary:
 var state := GameState.new()
 state.flags = flags
 return GameState.from_dict(SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(), 8)).payload).flags

func test_inserted_staging_does_not_repeat_the_loyalty_gain_before_the_saved_line() -> void:
 var steps: Array = [{"dit":"kame", "texte":"Avant"}, {"ajoute":{"relation":4}}, {"dit":"kame", "texte":"Après"}]
 var flags := {}
 var old := StoryRunner.new(_scene(steps), flags, null, true)
 old.start()
 old.advance()
 assert_eq(flags.relation, 4)
 var changed := steps.duplicate(true)
 changed.insert(0, {"evenement":"jeu_scene", "id":"approche"})
 var resumed := StoryRunner.new(_scene(changed), _loaded(flags), null, true)
 assert_eq(resumed.start().texte, "Après")
 assert_eq(resumed.flags.relation, 4)

func test_checkpoint_after_payment_still_resumes_after_payment_when_steps_are_added() -> void:
 var steps: Array = [{"evenement":"cauris", "montant":30}, {"pose":{"quete":"finie"}}, {"notification":"Terminée"}]
 var flags := {}
 var old := StoryRunner.new(_scene(steps), flags, null, true)
 old.start()
 var state := GameState.new()
 state.flags = flags
 state.party.cauris = 30
 old.checkpoint_after_event()
 var wrapped := SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(), 8))
 var saved := GameState.from_dict(wrapped.payload)
 var changed := steps.duplicate(true)
 changed.insert(0, {"evenement":"jeu_scene", "id":"depot"})
 var resumed := StoryRunner.new(_scene(changed), saved.flags, null, true)
 assert_eq(resumed.start().notification, "Terminée")
 assert_eq(saved.flags.quete, "finie")
 assert_eq(saved.party.cauris, 30)

func test_unmade_choice_is_still_a_choice_after_wording_and_order_change() -> void:
 var first := {"texte":"Oui", "pose":{"accord":true}, "aller":"oui"}
 var second := {"texte":"Non", "pose":{"refus":true}, "aller":"non"}
 var steps: Array = [{"choix":[first, second]}, {"etiquette":"oui"}, {"dit":"kame", "texte":"Oui"}, {"fin":true}, {"etiquette":"non"}, {"dit":"kame", "texte":"Non"}]
 var flags := {}
 StoryRunner.new(_scene(steps), flags, null, true).start()
 var changed := steps.duplicate(true)
 changed[0].choix.reverse()
 changed[0].choix[0].texte = "Pas cette fois"
 changed.insert(0, {"attendre":.1})
 var resumed := StoryRunner.new(_scene(changed), _loaded(flags), null, true)
 assert_true(resumed.start().has("choix"))
 assert_false(resumed.flags.has("accord"))
 assert_false(resumed.flags.has("refus"))

func test_rewritten_line_uses_its_successor_without_replaying_a_gain() -> void:
 var steps: Array = [{"ajoute":{"relation":4}}, {"dit":"kame", "texte":"Ancien"}, {"dit":"kame", "texte":"Suite"}]
 var flags := {}
 StoryRunner.new(_scene(steps), flags, null, true).start()
 var changed := steps.duplicate(true)
 changed[1].texte = "Réécrit"
 changed.insert(0, {"attendre":.1})
 var resumed := StoryRunner.new(_scene(changed), _loaded(flags), null, true)
 assert_eq(resumed.start().texte, "Suite")
 assert_eq(resumed.flags.relation, 4)

func test_old_v8_main_checkpoint_after_showing_sika_does_not_repeat_four_points() -> void:
 var flags := {"ch3.montree":true, "deblocage.voie.vision":true, "allegeance.ndeye":4,
  "recit.reprise":{"scene":"ch3_06_autel", "index":10, "cinematique":true}}
 var raw := DataFile.load_dict("res://data/recit/scenes/ch3_06_autel.json", false)
 raw.etapes.insert(1, {"evenement":"jeu_scene", "id":"nouvelle_cachette"})
 var resumed := StoryRunner.new(StoryScene.from_data(raw), _loaded(flags), null, true)
 assert_eq(resumed.start().texte, "Laissez-les. C'est moi que vous regardez.")
 assert_eq(resumed.flags["allegeance.ndeye"], 4)

func test_old_v8_qa_checkpoint_keeps_the_line_after_an_inserted_approach() -> void:
 var flags := {"ch3.montree":true, "deblocage.voie.vision":true, "allegeance.ndeye":4,
  "recit.tableau3d":{"scene":"ch3_06_autel", "prise":"autel_vision"},
  "recit.reprise":{"scene":"ch3_06_autel", "index":11, "cinematique":true}}
 var raw := DataFile.load_dict("res://data/recit/scenes/ch3_06_autel.json", false)
 raw.etapes.insert(1, {"evenement":"jeu_scene", "id":"nouvelle_cachette"})
 var resumed := StoryRunner.new(StoryScene.from_data(raw), _loaded(flags), null, true)
 assert_eq(resumed.start().texte, "Laissez-les. C'est moi que vous regardez.")
 assert_eq(resumed.flags["allegeance.ndeye"], 4)

func test_french_checkpoint_resumes_the_same_line_in_english() -> void:
 I18n.set_language("fr")
 var french := StoryCatalog.shared().scene("ch3_03_exercice")
 var flags := {}
 var old := StoryRunner.new(french, flags, null, true)
 old.start()
 while old.current_kind() != "dit": old.advance()
 var original := str(old.current().texte)
 var saved := _loaded(flags)
 I18n.set_language("en")
 var english := StoryCatalog.shared().scene("ch3_03_exercice")
 var resumed := StoryRunner.new(english, saved, null, true)
 assert_eq(resumed.start().dit, "ahou")
 assert_ne(str(resumed.current().texte), original)
 assert_eq(english.checkpoints, french.checkpoints)

func test_unknown_legacy_scene_keeps_its_index_without_inventing_a_choice() -> void:
 var scene := _scene([{"dit":"kame", "texte":"Avant"}, {"dit":"kame", "texte":"Après"}])
 var flags := {"recit.reprise":{"scene":"checkpoint_essai", "index":1, "cinematique":false}}
 var runner := StoryRunner.new(scene, flags, null, true)
 assert_eq(runner.start().texte, "Après")

func test_identical_lines_keep_distinct_checkpoints_when_camera_metadata_changes() -> void:
 var scene := _scene([{"dit":"sika", "texte":"Les mêmes mots."}, {"dit":"sika", "texte":"Les mêmes mots."}])
 var ids := StoryCheckpoint.anchors(scene.steps)
 assert_ne(ids[0], ids[1])
 var saved := StoryCheckpoint.capture(scene, 1, false)
 var changed := scene.steps.duplicate(true)
 changed[1]["plan"] = "gros_plan"
 changed[1]["humeur"] = "inquiet"
 changed.insert(0, {"evenement":"jeu_scene", "id":"approche"})
 assert_eq(StoryCheckpoint.resolve(_scene(changed), saved, {}), 2)
