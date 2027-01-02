extends RefCounted
## Lecture déterministe ; fondu initial optionnel depuis la pose de base précédente.
const META := "interpretation_transition_clip"
static func apply(model:CharacterModel,sample:Dictionary,performed:PerformancePose)->bool:
 var player:=model.player;var usage:=str(sample.get("clip",""))
 if player==null:return false
 if usage.is_empty():
  preload("res://game/characters/performance_clip_hands.gd").prepare(performed,sample,"")
  if player.has_meta(META):player.remove_meta(META)
  return false
 var clip:=CombatClips.LIBRARY+"/"+CombatClips.clip_of(usage)
 if not player.has_animation(clip):
  preload("res://game/characters/performance_clip_hands.gd").prepare(performed,sample,"")
  return false
 preload("res://game/characters/performance_clip_hands.gd").prepare(performed,sample,clip)
 var duration:=maxf(0.,float(sample.get("clip_blend",0.)))
 var elapsed:=float(sample.clip_time);var ending:=bool(sample.get("clip_end",false))
 var state:Dictionary=player.get_meta(META,{})
 if duration>0. and elapsed<duration and not ending:
  if str(state.get("clip",""))!=clip or elapsed<float(state.get("last",-1.)):
   var poses:Array=[]
   for bone in model.skeleton.get_bone_count():poses.append(model.skeleton.get_bone_pose(bone))
   state={"clip":clip,"poses":poses,"last":elapsed}
  state.last=elapsed;player.set_meta(META,state)
 if player.current_animation!=clip:player.play(clip,0.)
 var length:=player.get_animation(clip).length
 var at:=length if ending else minf(elapsed*float(sample.clip_speed),length)
 player.seek(at,true);player.advance(0.);player.pause()
 if duration>0. and elapsed<duration and not ending and not state.is_empty():
  var weight:=smoothstep(0.,duration,elapsed)
  for bone in model.skeleton.get_bone_count():
   var before:Transform3D=state.poses[bone];var after:=model.skeleton.get_bone_pose(bone)
   var pose:=before.interpolate_with(after,weight)
   model.skeleton.set_bone_pose_position(bone,pose.origin)
   model.skeleton.set_bone_pose_rotation(bone,pose.basis.get_rotation_quaternion())
   model.skeleton.set_bone_pose_scale(bone,pose.basis.get_scale())
 return true
