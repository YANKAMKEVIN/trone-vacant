extends Node
var recorder:Node
var place:Place
var events:Array=[]
func line(step:Dictionary):
 var bodies:Array=[]
 for who:String in StagingCast.visible_ids(place,place.story.cast):
  var body:=StagingCast.find(place,place.story.cast,who)
  if body.is_empty():continue
  var face:=StagingCast.face_of(body,1.48)
  var lens:=get_viewport().get_camera_3d()
  bodies.append({"id":who,"position":str(body.frame.global_position),"ecran":str(lens.unproject_position(face)) if lens!=null else ""})
 events.append({"frame":recorder.frames,"dit":step.get("dit",""),"texte":step.get("texte",""),"corps":bodies})
