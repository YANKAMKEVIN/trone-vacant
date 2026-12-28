extends GutTest
const Cast=preload("res://game/story/performance_dynamic_cast.gd")
func test_only_the_death_branch_uses_the_authored_recovery_variant() -> void:
 var source:=DataFile.load_dict("res://data/recit/interpretation_3d.json").scenes.jonction_debout as Dictionary
 var untouched:=source.duplicate(true)
 var flags:={"fin.issue":"prix_fort","fin.etre_cher":"abena"}
 var before:=flags.duplicate(true)
 var selected:=source.duplicate(true)
 Cast.resolve(selected,flags)
 assert_almost_eq(float(selected.duree),4.8,.001)
 assert_true(selected.acteurs.has("abena"))
 assert_true(selected.poses.has("depose"))
 assert_eq(flags,before,"aucune conséquence de jeu")
 assert_eq(source,untouched,"catalogue partagé intact")
func test_the_injured_and_absent_branches_keep_their_existing_standing_take() -> void:
 var source:=DataFile.load_dict("res://data/recit/interpretation_3d.json").scenes.jonction_debout as Dictionary
 for flags: Dictionary in [{"fin.issue":"couronnement","fin.etre_cher_blesse":"nafi"},{"fin.issue":"exil","fin.etre_cher_blesse":"nafi"},{}]:
  var selected:=source.duplicate(true)
  Cast.resolve(selected,flags)
  assert_almost_eq(float(selected.duree),1.2,.001)
  assert_false(selected.acteurs.has("nafi"))
  assert_eq(selected.heros,source.heros)
func test_the_held_hands_do_not_replace_the_injured_branchs_pose() -> void:
 var source:=DataFile.load_dict("res://data/recit/interpretation_3d.json").scenes.jonction_fleches as Dictionary
 var hurt:=source.duplicate(true)
 Cast.resolve(hurt,{"fin.issue":"couronnement","fin.etre_cher_blesse":"nafi"})
 assert_false(hurt.poses.couche_sol.has("RightForeArm"))
 var loss:=source.duplicate(true)
 Cast.resolve(loss,{"fin.issue":"prix_fort","fin.etre_cher":"nafi"})
 assert_eq(loss.contacts_heros.kame.Right.os,"RightHand")
 assert_eq(loss.contacts.sika.Right.os,"LeftHand")
 assert_eq(loss.contacts.sika.Right.acteur,"nafi")

func test_tidiane_keeps_his_party_identity_and_uses_his_adult_story_body() -> void:
 for who in ["tidiane_guerrier","tidiane_eleve","tidiane"]:
  var flags:={"fin.etre_cher":who}
  var before:=flags.duplicate(true)
  assert_eq(Cast.named("@fin.etre_cher",flags),"tidiane")
  var source: Dictionary=DataFile.load_dict(ScenePerformance.STORY_PATH).scenes.jonction_corps.duplicate(true)
  Cast.resolve(source,flags)
  assert_true(source.acteurs.has("tidiane"))
  assert_true(source.temoins.has("tidiane"))
  assert_eq(flags,before,"l’identité d’équipe / décès n’est jamais réécrite")
