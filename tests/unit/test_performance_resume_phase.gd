extends GutTest
## Une migration de tableau reste bornée aux répliques concernées et aux anciens identifiants.
const PATH := "res://data/recit/interpretation_3d.json"
const ID := "ch14_palais_06_couronnement"
func _index(scene: StoryScene, key: String) -> int:
	for i in scene.steps.size():
		if scene.steps[i].get("id","")==key:return i
	return -1

func test_an_old_reply_uses_the_new_gesture_only_inside_its_phase() -> void:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(ID),{})
	var phases: Dictionary = DataFile.load_dict(PATH).reprises_phases
	var start := _index(runner.scene,"couronnement_premier_lien")
	var end := _index(runner.scene,"couronnement_retrait_mains")
	var helper = preload("res://game/story/performance_resume_phase.gd")
	runner.index=start
	assert_eq(helper.choose("couronnement_fete",phases,runner),"couronnement_fete","ne pas jouer le geste avant son événement")
	runner.index=start+1
	assert_eq(helper.choose("couronnement_fete",phases,runner),"couronnement_premier_lien")
	assert_eq(helper.choose("",phases,runner),"couronnement_premier_lien","ancienne reprise sans tableau 3D")
	runner.index=end
	assert_eq(helper.choose("couronnement_fete",phases,runner),"couronnement_fete","le retrait appartient à l’étape suivante")

func test_a_current_tableau_and_an_unrelated_scene_are_not_replaced() -> void:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(ID),{})
	runner.index=_index(runner.scene,"couronnement_premier_lien")+1
	var phases: Dictionary = DataFile.load_dict(PATH).reprises_phases
	var helper = preload("res://game/story/performance_resume_phase.gd")
	assert_eq(helper.choose("couronnement_mains",phases,runner),"couronnement_mains")
	runner.scene=StoryScene.from_data({"id":"autre","etapes":[{"dit":"kame","texte":"…"}]})
	assert_eq(helper.choose("couronnement_fete",phases,runner),"couronnement_fete")

func test_sekous_old_reply_restores_his_contact_without_replaying_the_walk() -> void:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(ID),{"ch13.sekou":"revenu"})
	runner.index=_index(runner.scene,"couronnement_sekou_approche")+1
	var phases: Dictionary = DataFile.load_dict(PATH).reprises_phases
	assert_eq(preload("res://game/story/performance_resume_phase.gd").choose("couronnement_fete",phases,runner),"couronnement_sekou_approche")
