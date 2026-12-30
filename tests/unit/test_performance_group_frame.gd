extends GutTest
const Frame=preload("res://game/story/performance_group_frame.gd")
func test_the_entry_camera_fits_near_and_distant_listeners_in_both_aspects():
 var eye:=Vector3(83.7,3.95,73.6);var aim:=Vector3(83.5,1.7,70.45)
 for aspect:float in [1170./540.,960./540.]:
  for listener:Vector3 in [Vector3(84.6,2.95,71.8),Vector3(85.7,2.95,72.8),Vector3(81,2.95,71)]:
   var points:Array[Vector3]=[]
   for face:Vector3 in [listener,Vector3(82.8,2.85,71.2),Vector3(83.5,1.45,70.7)]:
    for offset:Vector3 in [Vector3.ZERO,Vector3.UP*.2,Vector3.DOWN*.15,Vector3.RIGHT*.2,Vector3.LEFT*.2]:points.append(face+offset)
   var fitted:=Frame.fit(eye,aim,48,aspect,points)
   assert_true(Frame.contains(fitted.oeil,fitted.vise,48,aspect,points),"visages dans le cadre : "+str(listener)+" aspect "+str(aspect)+" depuis "+str(fitted.oeil))
   assert_lte((fitted.oeil as Vector3).distance_to(fitted.vise),8.001)
   assert_gt(((fitted.oeil as Vector3)-(fitted.vise as Vector3)).normalized().dot((eye-aim).normalized()),.9999,"l'axe artistique reste le même")
func test_an_already_fitting_or_empty_group_keeps_the_written_eye():
 var eye:=Vector3(0,2,4);var aim:=Vector3(0,1,0);var points:Array[Vector3]=[aim]
 assert_eq(Frame.fit(eye,aim,48,2.,points),{"oeil":eye,"vise":aim})
 assert_eq(Frame.fit(eye,aim,48,2.,[]),{"oeil":eye,"vise":aim})

func test_existing_reference_scenes_without_the_option_keep_all_their_written_data():
 var place:=Place.new()
 var scenes:Dictionary=DataFile.load_dict("res://data/recit/interpretation_3d.json").scenes
 for key:String in ["tamo_soin","essomba_dernier_souffle","antichambre_corps"]:
  var spec:Dictionary=scenes[key].duplicate(true);var before:=spec.duplicate(true)
  Frame.prepare(place,spec);assert_eq(spec,before,"aucun changement de cadrage implicite : "+key)
 place.free()
