extends RefCounted
## Les mêmes moitiés de clé passent des mains de Nalé aux enfants, puis à leur cou.

const OWNERS := {"decor": "res://game/story/performance_decor.gd", "pendentif": "res://game/story/performance_pendant.gd", "lien": "res://game/story/performance_bond.gd",
 "animal": "res://game/story/performance_animal.gd",
 "accessoire": "res://game/story/performance_prop.gd", "soin": "res://game/story/performance_heal.gd",
 "marque": "res://game/story/performance_mark.gd", "gerbe": "res://game/story/performance_splash.gd",
	"flamme": "res://game/story/performance_flame.gd", "lueur": "res://game/story/performance_glow.gd", "cle_aube": "res://game/story/performance_key.gd"}

static func update(take: ScenePerformance, at: float) -> void:
 for key: String in take.spec.get("objets", {}):
  var phases: Array = take.spec.objets[key]
  if phases.is_empty(): continue
  if str(phases[0].get("type", "")) == "glyphes":
   preload("res://game/story/performance_glyphs.gd").update(take, key, phases, at)
   continue
  if str(phases[0].get("type", "")) in OWNERS:
   (load(OWNERS[str(phases[0].type)]) as GDScript).update(take, key, phases, at)
   if bool(phases[0].get("appuis_tissu",false)) and take.objects.has(key):
    var entry:Dictionary=take.objects[key];var phase:Dictionary=phases[maxi(0,int(entry.get("phase",0)))]
    var root:=entry.get("node") as Node3D
    if is_instance_valid(root) and not phase.has("acteur"):
     preload("res://game/story/performance_fabric_surface.gd").update(root,root.global_transform,{},take.place,null,"")
   continue
  if str(phases[0].get("type", "")) == "lettre":
   preload("res://game/story/performance_letter.gd").update(take, key, phases, at)
   continue
  var index := 0
  for i in phases.size():
   if float(phases[i].temps) <= at: index = i
  if int(take.objects.get(key, {}).get("phase", -1)) == index: continue
  var phase: Dictionary = phases[index]
  var body := StagingCast.find(take.place, take.place.story.cast, str(phase.acteur))
  var skeleton := body.get("skeleton") as Skeleton3D
  if skeleton == null: continue
  var previous: Node3D = take.objects.get(key, {}).get("node")
  if is_instance_valid(previous):
   previous.visible = false
   previous.get_parent().free()
  var hand := str(phase.get("os", "Neck"))
  var item := LakeVisionKey.create(body.frame, key == "alma", true) if hand == "Neck" else LakeVisionKey.in_hand(skeleton, hand, key == "alma")
  if item == null: continue
  var holder := item.get_parent()
  holder.name = "MoitieCleAube_" + key
  take.objects[key] = {"node": item, "phase": index}
