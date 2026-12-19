class_name AdultSpearAttacks3D
extends RefCounted
## Portée de la vraie pointe du clip cuit, dans le repère du corps du joueur.
const PATH := "res://data/battle/duel_adulte_attaques.json"

static func data() -> Dictionary:
	return DataFile.load_dict(PATH)
static func supports(id: String) -> bool:
	return data().has(id) and not id.begins_with("_")
static func prepare(model: KameModel,id: String) -> String:
	return AdultSpearClips3D.prepare(model,id,data()[id])
static func marker(id: String) -> float:
	return float(data()[id].contact_s)
static func tip_at(figure: Node3D,id: String) -> Vector3:
	var model:=AuthoredCombat3D.body(figure)
	var name:=prepare(model,id)
	var fk:=CombatArmPose.sample(model.player.get_animation(name),model.skeleton,marker(id))
	var hand:=DialoguePose.bone_of(model.skeleton,"RightHand")
	var spear:=figure.find_child("Arme_lance",true,false) as MeshInstance3D
	var point:=fk[hand]*(spear.transform*Vector3(0,spear.get_aabb().end.y,0))
	return figure.to_local(model.skeleton.to_global(point))
static func reach(figure: Node3D,id: String) -> float:
	return maxf(.4,-tip_at(figure,id).z)
