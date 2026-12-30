extends GutTest
## Deux gestes consécutifs du héros : le second démarre depuis le signal du premier.
var previous_flags: Dictionary
var previous_reduced: bool
var chained := false
func before_each() -> void:
	previous_flags=HeroNames.flags
	previous_reduced=Settings.values.switch("mouvements_reduits")
	Settings.values.set_switch("mouvements_reduits",false)
func after_each() -> void:
	HeroNames.flags=previous_flags
	Settings.values.set_switch("mouvements_reduits",previous_reduced)
func _chain(first: ScenePerformance, place: Place) -> void:
	await first.run()
	await ScenePerformance.play(place.story,"sika_jarre_rendre",true)
	chained=true
func test_a_hero_only_take_can_handoff_while_its_finish_signal_is_emitting() -> void:
	var state:=Boot.debug_state("chapitre3_region")
	state.flags.merge({"ch3.etape":"soins","quete.eau":"jarre"},true)
	ChapterCards.mark_seen(state.flags);HeroNames.flags=state.flags
	var place:=Place.create(state);place.shots_enabled=false;add_child_autofree(place)
	place.story.set_process(false);place.story.set_physics_process(false)
	await wait_process_frames(6)
	if place.story.runner!=null:place.story._end(false)
	place.story.runner=StoryRunner.new(StoryCatalog.shared().scene("ch3_q_eau_2"),state.flags)
	place.shots_enabled=true
	var first:=ScenePerformance.new();first.place=place;first.id="qa_approche_seule"
	first.spec={"duree":1.,"heros":{"sika":[{"temps":0.,"position":[-35.4,-40],"yaw":0.},
		{"temps":1.,"position":[-35.4,-40],"yaw":0.}]},
		"plans":[{"duree":1.,"de":[-32,2,-38],"regard":[-35.4,1,-40]}]}
	place.add_child(first);_chain(first,place)
	assert_true(first.playing)
	first.settle()
	assert_true(chained,"la seconde prise doit aller jusqu’au tableau final sans erreur de libération")
	await wait_process_frames(3)
	assert_false(is_instance_valid(first))
	var second:ScenePerformance
	for child:Node in place.get_children():
		if child is ScenePerformance and child.id=="sika_jarre_rendre":second=child
	assert_not_null(second)
	if second!=null:
		assert_false(second.playing)
		assert_true(second.hero.is_empty(),"la fin du portage rend le héros à sa locomotion")
		assert_true(place.player.is_physics_processing())
		assert_true(second.actors.has("porteur_eau"))
	assert_eq(state.flags["quete.eau"],"jarre")
	place.free()
