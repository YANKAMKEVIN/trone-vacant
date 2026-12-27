extends GutTest
## Un personnage peut parler de deux objets successifs : « garder le plan » ne garde pas le mauvais.
var names: Dictionary
func before_each() -> void: names = HeroNames.flags
func after_each() -> void: HeroNames.flags = names

func _place() -> Place:
	var state := Boot.debug_state("chapitre14_palais_region")
	state.place = "antichambre_trone"
	state.flags["ch14.palais"] = "antichambre"
	state.position = Vector3(0,0,9)
	for trigger: Dictionary in StoryCatalog.triggers(state.place):
		if trigger.get("arrivee",false):state.flags[StoryDirector.runner_flag(str(trigger.recit))]=true
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	place.shots_enabled=false
	await wait_process_frames(6)
	place.story.set_physics_process(false)
	place.story.catalog=StoryCatalog.new()
	place.story.catalog._scenes["essai_inserts"] = StoryScene.from_data({"id":"essai_inserts","etapes":[
		{"evenement":"jeu_scene","id":"antichambre_range"},
		{"dit":"kame","texte":"Regarde ici.","plan":"insert","objet":"akissi"},
		{"dit":"kame","texte":"Puis ici.","plan":"insert","objet":"ngono"},
		{"dit":"kame","texte":"Encore ici.","plan":"insert","objet":"ngono"}]})
	return place

func test_two_inserts_of_the_same_speaker_switch_to_the_second_object() -> void:
	var place := await _place()
	place.story.play("essai_inserts")
	await wait_process_frames(3)
	var staging := place.story.staging
	assert_eq(str(staging.shot.get("objet","")),"akissi")
	var before := staging.camera.global_position
	place.story._next()
	await wait_process_frames(2)
	assert_eq(str(staging.shot.get("objet","")),"ngono","l’objet explicite prend le pas sur la répétition du locuteur")
	assert_gt(staging.camera.global_position.distance_to(before),.5)

func test_two_lines_on_the_same_object_keep_the_same_camera() -> void:
	var place := await _place()
	place.story.play("essai_inserts")
	place.story._next()
	await wait_process_frames(2)
	var staging := place.story.staging
	var before := staging.camera.global_position
	var eye: Vector3 = staging.shot.oeil
	var aim: Vector3 = staging.shot.vise
	place.story._next()
	await wait_process_frames(2)
	assert_eq(str(staging.shot.get("objet","")),"ngono")
	assert_eq(staging.shot.oeil,eye)
	assert_eq(staging.shot.vise,aim)
	assert_lt(staging.camera.global_position.distance_to(before),.05,"la respiration légère de caméra reste autorisée")
