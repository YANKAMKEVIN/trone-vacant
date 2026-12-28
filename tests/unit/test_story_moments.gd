extends GutTest
## Moments les plus peuplés d'un lieu ([StoryMoments]), pour la mesure des triangles : jamais deux moments mélangés.


func test_branches_read_every_form_of_condition() -> void:
	assert_eq(StoryMoments.branches("ch1.etape=foyer | ch1.etape=lance").size(), 2)
	assert_eq(StoryMoments.branches("ch8.pas>=3 & !ch8.pas>=10")[0], {"ch8.pas": [">=", 3.0]})
	assert_eq(StoryMoments.branches("recit.a & !recit.b")[0], {"recit.a": true, "recit.b": null})
	assert_eq(StoryMoments.branches("")[0], {})


func test_chapter_is_read_from_the_key() -> void:
	assert_eq(StoryMoments.chapter_of("ch12.etape"), 12)
	assert_eq(StoryMoments.chapter_of("recit.ch5_03_feu"), 5)
	assert_eq(StoryMoments.chapter_of("recit.prologue_04"), 0)
	assert_eq(StoryMoments.chapter_of("nafi.compagne"), -1)


func test_compatible_conditions_gather_and_contradictory_ones_do_not() -> void:
	var conditions: Array[String] = ["ch6.etape=soins", "ch6.etape=nuit", "ch6.etape=soins & !recit.ch6_q", "ch7.etape=forge"]
	var most := 0
	for moment in StoryMoments.of(conditions, {}, 6):
		var held := conditions.filter(func(c: String) -> bool: return StoryScene.holds(c, moment.flags))
		most = maxi(most, held.size())
		assert_false("ch7.etape=forge" in held, "autre chapitre")
	assert_eq(most, 2)


func test_steps_fix_what_was_already_played() -> void:
	var scenes := {"ch5_01_a": [{"drapeaux": {"ch5.etape": "un", "ch5.pas": 1}}], "ch5_03_b": [{"drapeaux": {"ch5.etape": "deux", "ch5.pas": 3}}]}
	var steps := StoryMoments.steps_of(scenes, 5)
	assert_eq(steps.size(), 2)
	var conditions: Array[String] = ["ch5.pas>=2", "!recit.ch5_03_b"]
	for moment in StoryMoments.of(conditions, {}, 5, steps):
		if moment.flags.get("ch5.etape", "") == "un":
			assert_false(StoryScene.holds("ch5.pas>=2", moment.flags), "le pas suit l'étape")


func test_prologue_scenes_stand_in_for_steps() -> void:
	var steps := StoryMoments.steps_of({"prologue_04": [], "prologue_06": [], "prologue_02_porte": []}, 0)
	assert_eq(steps.size(), 2)
	var conditions: Array[String] = ["!recit.prologue_04", "recit.prologue_06"]
	for moment in StoryMoments.of(conditions, {}, 0, steps):
		assert_false(conditions.all(func(c: String) -> bool: return StoryScene.holds(c, moment.flags)))
