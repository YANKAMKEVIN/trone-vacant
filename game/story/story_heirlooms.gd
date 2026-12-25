extends Node
## Les reliques acquises retrouvent leur corps ; Sika garde sa moitié cachée avant le gué.
var place: Place
var elapsed: float = 0.0

static func attach(target: Place) -> void:
 var relics := new()
 relics.name = "ReliquesDuRecit"
 relics.place = target
 target.add_child(relics)
 target.story.line_presented.connect(func(_step:Dictionary)->void:relics.refresh())
 target.story.scene_finished.connect(func(_id:String)->void:relics.refresh())

func _ready() -> void:
 refresh.call_deferred()

func _process(delta: float) -> void:
 elapsed += delta
 if elapsed < .25: return
 elapsed = 0.0
 refresh()

static func form(who: String, flags: Dictionary) -> String:
 if not who in ["kame","alma"]:return ""
 if not bool(flags.get("objet.demi_cle_aube", false)): return ""
 if str(flags.get("ch11.etape", "")) == "cle": return "" # les cordons sont cassés ; la clé est dans l'eau
 if bool(flags.get("alma.nommee", false)): return "reunie" if who == "alma" else ""
 if who == "alma" and (bool(flags.get("prologue.alma_jouee", false)) or bool(flags.get("prologue.fini", false))): return ""
 return "moitie"

func refresh() -> void:
 if not bool(place.state.flags.get("objet.demi_cle_aube", false)): return
 for who: String in ["kame", "alma"]:
  var body := StagingCast.find(place, place.story.cast, who)
  if body.is_empty() and who == "alma": body = StagingCast.find(place, place.story.cast, "sika")
  var skeleton := body.get("skeleton") as Skeleton3D
  if skeleton == null: continue
  var shape := form(who, place.state.flags)
  var name_ := "MoitieCleAube_" + who
  var holder := skeleton.get_node_or_null(name_) as BoneAttachment3D
  if holder != null and str(holder.get_meta("forme", "moitie")) == shape: continue
  if holder != null: holder.free()
  if shape.is_empty(): continue
  var item := LakeVisionKey.create(body.frame, who == "alma", true, shape == "reunie")
  if item != null:
   item.get_parent().name = name_
   item.get_parent().set_meta("forme", shape)
