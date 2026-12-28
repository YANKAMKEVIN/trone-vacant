extends RefCounted
## Repères mesurés sur une vraie paume dont l'os Index1 partage l'origine du Hand.
## Les rigs ordinaires gardent le repère anatomique poignet / index / pouce.
const PATH := "res://data/personnages/mains.json"

static func measured(skel: Skeleton3D, hand: String, exported: bool) -> Dictionary:
 var node: Node=skel.get_parent()
 while node!=null and not node is CharacterModel:node=node.get_parent()
 if not node is CharacterModel:return {}
 var side:=hand.trim_suffix("Hand")
 var entry: Dictionary=DataFile.load_dict(PATH).get("mains",{}).get(node.id,{}).get("paumes",{}).get(side,{})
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
