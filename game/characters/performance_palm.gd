extends RefCounted
## Repères mesurés sur les mains dont les os ne décrivent pas la surface de peau.
## Les rigs ordinaires gardent le repère anatomique poignet / index / pouce.
const PATH := "res://data/personnages/mains.json"
static var _data: Dictionary = {}

static func measured(skel: Skeleton3D, hand: String, exported: bool) -> Dictionary:
 var entry := _entry(skel,hand)
 var side := hand.trim_suffix("Hand")
 if entry.is_empty():return {}
 var performed:=skel.get_node_or_null("JeuCorps") as PerformancePose
 if bool(entry.get("contacts_surface_seulement",false)) and (performed==null or not bool(performed.contacts.get(side,{}).get("paume_surface",false))):return {}
 var bone:=DialoguePose.bone_of(skel,hand)
 if bone<0:return {}
 var transform:=skel.global_transform*skel.get_bone_global_pose(bone)
 if exported and performed!=null:transform=performed.last_palm_frames.get(side,transform)
 var center: Array=entry.centre_m
 var n: Array=entry.normale
 var d: Array=entry.doigts
 var normal: Vector3=(transform.basis*Vector3(n[0],n[1],n[2])).normalized()
 var forward:=transform.basis*Vector3(d[0],d[1],d[2])
 forward=(forward-normal*forward.dot(normal)).normalized()
 var lateral:=normal.cross(forward).normalized()
 return {"wrist":transform.origin,"center":transform*Vector3(center[0],center[1],center[2]),"basis":Basis(lateral,normal,forward)}


static func _entry(skel: Skeleton3D, hand: String) -> Dictionary:
 var performed:=skel.get_node_or_null("JeuCorps") as PerformancePose
 var side:=hand.trim_suffix("Hand")
 if performed!=null and performed.palm_overrides.has(side):return performed.palm_overrides[side]
 var node: Node=skel.get_parent()
 while node!=null and not (node is CharacterModel or node is KameModel):node=node.get_parent()
 if node==null:return {}
 var key:=str((node as KameModel).player.get_meta("figure_originale","")) if node is KameModel else str((node as CharacterModel).id)
 if _data.is_empty():_data=DataFile.load_dict(PATH,false)
 return _data.get("mains",{}).get(key,{}).get("paumes",{}).get(hand.trim_suffix("Hand"),{})



## Ouverture mesurée pour une main d’appui ; aucun changement sur les autres corps.
static func lift_thumb(skel: Skeleton3D, side: String, weight: float) -> void:
 var entry := _entry(skel,side+"Hand")
 if entry.is_empty():return
 var palm := measured(skel,side+"Hand",false)
 if palm.is_empty():return
 if weight>0. and bool(entry.get("pouce_au_repos",false)):
  for joint in range(1,4):
   var bone:=DialoguePose.bone_of(skel,side+"HandThumb"+str(joint))
   if bone>=0:skel.set_bone_pose_rotation(bone,skel.get_bone_pose_rotation(bone).slerp(skel.get_bone_rest(bone).basis.get_rotation_quaternion(),clampf(weight,0.,1.)))
 var angle := float(entry.get("pouce_releve_deg",0.))
 if angle <= 0. or weight <= 0.:return
 var root := DialoguePose.bone_of(skel,side+"HandThumb1")
 var tip := DialoguePose.bone_of(skel,side+"HandThumb3")
 if root < 0 or tip < 0:return
 var axis: Vector3 = (palm.basis as Basis).z
 var measured_axis:Array=entry.get("axe_pouce_m",[])
 if measured_axis.size()==3:
  var hand_bone:=DialoguePose.bone_of(skel,side+"Hand")
  axis=(skel.global_basis*skel.get_bone_global_pose(hand_bone).basis*Vector3(measured_axis[0],measured_axis[1],measured_axis[2])).normalized()
 var lever := (skel.global_transform*skel.get_bone_global_pose(tip)).origin-(skel.global_transform*skel.get_bone_global_pose(root)).origin
 var direction := 1. if axis.cross(lever).dot((palm.basis as Basis).y) >= 0. else -1.
 var parent := skel.get_bone_parent(root)
 if parent < 0:return
 var basis := skel.global_basis*skel.get_bone_global_pose(parent).basis
 var local := (basis.inverse()*axis).normalized()
 skel.set_bone_pose_rotation(root,Quaternion(local,direction*deg_to_rad(angle)*clampf(weight,0.,1.))*skel.get_bone_pose_rotation(root))
