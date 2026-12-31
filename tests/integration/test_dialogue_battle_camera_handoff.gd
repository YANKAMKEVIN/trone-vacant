extends GutTest
const Fixture=preload("res://tests/helpers/mbanda_fixture.gd")
var flags:Dictionary
var reduced:bool
func before_each():
 flags=HeroNames.flags;reduced=Settings.values.switch("mouvements_reduits");Settings.values.set_switch("mouvements_reduits",false)
func after_each():
 HeroNames.flags=flags;Settings.values.set_switch("mouvements_reduits",reduced)
func _start()->EncounterField:
 var d:StoryDirector=await Fixture.create(self)
 d.staging._on_started("ch6_04_nuit")
 d.staging._on_line({"dit":"ndeye","texte":"Une patrouille sort par le même chemin. Elle le suit."})
 d.staging._on_finished("ch6_04_nuit")
 var field:=d.place.get_node("Rencontres") as EncounterField
 var group:=field.group("terrasse_1");assert_false(group.is_empty())
 field.engage(group,"normal");field.battle_scene.set_process(false)
 return field
func test_a_battle_started_during_dialogue_exit_keeps_its_camera():
 var field:=await _start();var battle_camera:=field.battle_scene.stage.camera
 assert_eq(field.get_viewport().get_camera_3d(),battle_camera)
 field.place.story.staging._process(.7)
 assert_eq(field.get_viewport().get_camera_3d(),battle_camera,"le retour tardif du dialogue ne vole pas la caméra de combat")
 assert_false(field.place.camera_rig.camera.current)
 # Le banc vérifie le relais de caméra, puis retire le combat avant son simulateur différé.
 field.remove_child(field.battle_scene)
 field._on_finished({"resultat":"fuite"},field.group("terrasse_1"))
 await wait_physics_frames(4)
func test_exploration_camera_returns_after_the_battle():
 var field:=await _start();field.place.story.staging._process(.7)
 var group:=field.group("terrasse_1")
 field.remove_child(field.battle_scene)
 field._on_finished({"resultat":"fuite"},group)
 await wait_physics_frames(4)
 assert_null(field.battle_scene)
 assert_true(field.place.camera_rig.camera.current)
func test_a_late_patient_tableau_does_not_replace_the_battle_camera():
 var field:=await _start();var battle_camera:=field.battle_scene.stage.camera
 ScenePerformance.play(field.place.story,"mbanda_patient_repos",true)
 assert_eq(field.get_viewport().get_camera_3d(),battle_camera,"un tableau sans caméra ne possède pas celle du combat")
 field.remove_child(field.battle_scene)
 field._on_finished({"resultat":"fuite"},field.group("terrasse_1"))
 await wait_physics_frames(4)
