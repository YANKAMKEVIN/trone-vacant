extends RefCounted
## Repères mesurés sur les mains dont les os ne décrivent pas la surface de peau.
## Les rigs ordinaires gardent le repère anatomique poignet / index / pouce.
const PATH := "res://data/personnages/mains.json"
static var _data: Dictionary = {}

static func measured(skel: Skeleton3D, hand: String, exported: bool) -> Dictionary:
 var entry := _entry(skel,hand)
 var side := hand.trim_suffix("Hand")
 if entry.is_empty():return {}
 var bone:=DialoguePose.bone_of(skel,hand)
 if bone<0:return {}
 var transform:=skel.global_transform*skel.get_bone_global_pose(bone)
 var performed:=skel.get_node_or_null("JeuCorps") as PerformancePose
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
 var node: Node=skel.get_parent()
 while node!=null and not node is CharacterModel:node=node.get_parent()
 if not node is CharacterModel:return {}
 if _data.is_empty():_data = DataFile.load_dict(PATH,false)
 return _data.get("mains",{}).get(node.id,{}).get("paumes",{}).get(hand.trim_suffix("Hand"),{})


## Ouverture mesurée pour une main d’appui ; aucun changement sur les autres corps.
static func lift_thumb(skel: Skeleton3D, side: String, weight: float) -> void:
 var angle := float(_entry(skel,side+"Hand").get("pouce_releve_deg",0.))
 if angle <= 0. or weight <= 0.:return
 var root := DialoguePose.bone_of(skel,side+"HandThumb1")
 var tip := DialoguePose.bone_of(skel,side+"HandThumb3")
 if root < 0 or tip < 0:return
 var palm := measured(skel,side+"Hand",false)
 if palm.is_empty():return
 var axis: Vector3 = (palm.basis as Basis).z
 var lever := (skel.global_transform*skel.get_bone_global_pose(tip)).origin-(skel.global_transform*skel.get_bone_global_pose(root)).origin
 var direction := 1. if axis.cross(lever).dot((palm.basis as Basis).y) >= 0. else -1.
 var parent := skel.get_bone_parent(root)
 if parent < 0:return
 var basis := skel.global_basis*skel.get_bone_global_pose(parent).basis
 var local := (basis.inverse()*axis).normalized()
 skel.set_bone_pose_rotation(root,Quaternion(local,direction*deg_to_rad(angle)*clampf(weight,0.,1.))*skel.get_bone_pose_rotation(root))
