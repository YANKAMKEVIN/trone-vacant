extends GutTest
## Une mère adulte ne reçoit pas les proportions d'un enfant simplement agrandi.
func test_the_mother_uses_an_adult_body_independently_of_the_heroes_ellipses() -> void:
 var models:=DataFile.load_dict(CharacterModel.PATH)
 var mother:Dictionary=models.mere_kossa
 for child:String in CharacterAge.data().figures:
  assert_ne(str(mother.model),str(models[child].model),"la mère ne réutilise pas un corps d'enfant")
  assert_ne(str(mother.get("corps","")),child,"pas de proportions enfant derrière une taille adulte")
 assert_between(float(mother.taille),1.55,1.9)
 for flags:Dictionary in [{},{"chapitre1.fini":true,"chapitre3.fini":true}]:
  assert_eq(CharacterModel.figure_for("mere_kossa",flags),"mere_kossa","le rôle adulte ne dépend pas du saut des jumeaux")

func test_the_outfit_and_skin_mask_belong_to_the_same_adult_body() -> void:
 var mother:=CharacterModel.entry_of("mere_kossa")
 var outfits:=DataFile.load_dict("res://data/personnages/tenues.json")
 assert_eq(str(outfits.tenues.mere_kossa.corps),str(mother.corps),"la génération de tenue suit le vrai corps")
 var skin:=DataFile.load_dict("res://data/personnages/peau.json")
 var mask:String=skin.personnages.mere_kossa.masque
 assert_eq(mask.get_base_dir(),str(mother.model).get_base_dir(),"pas de masque UV d'enfant sur un corps adulte")
 assert_true(ResourceLoader.exists(str(mother.tenue)))
 assert_true(ResourceLoader.exists(mask))

func test_the_adult_role_loads_with_its_existing_gestures_and_keeps_mariam_unchanged() -> void:
 var mother:=CharacterModel.create("mere_kossa");assert_not_null(mother)
 if mother==null:return
 add_child_autofree(mother);await wait_process_frames(4)
 assert_not_null(mother.skeleton);assert_not_null(mother.player)
 for usage:String in ["idle","walk","talk"]:assert_false(mother.play(usage).is_empty(),"clip disponible "+usage)
 assert_eq(str(CharacterModel.entry_of("mariam").model),"res://assets/personnages/mariam/mariam.glb")
 assert_almost_eq(float(CharacterModel.entry_of("mariam").taille),1.15,.001,"Mariam garde ses proportions canoniques")


func test_the_mother_faces_the_calling_side_instead_of_showing_her_back() -> void:
 var data:=DataFile.load_dict("res://data/recit/declencheurs/source_region.json")
 var body:Dictionary={};var call:Dictionary={}
 for actor:Dictionary in data.acteurs:
  if actor.get("id")=="mere_malade":body=actor
 for trigger:Dictionary in data.declencheurs:
  if trigger.get("id")=="mere_kossa":call=trigger
 assert_false(body.is_empty());assert_false(call.is_empty())
 if body.is_empty() or call.is_empty():return
 var angle:=deg_to_rad(float(body.orientation_deg))
 var facing:=Vector2(-sin(angle),-cos(angle))
 var direction:=Vector2(float(call.position[0])-float(body.position[0]),float(call.position[1])-float(body.position[1])).normalized()
 assert_gt(facing.dot(direction),.9,"le buste s’adresse au côté d’arrivée de Sika")
