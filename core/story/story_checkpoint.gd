class_name StoryCheckpoint
extends RefCounted
## Une réplique garde son identité quand une prise est insérée avant elle. Le texte canonique
## sert à l'identifiant ; la langue affichée et les cadrages n'en font pas partie.
const LEGACY := "res://data/recit/reprises_legacy.json"

static func anchors(steps: Array) -> Array[String]:
 var result: Array[String] = []
 var counts := {}
 for value: Variant in steps:
  var step: Dictionary = value if value is Dictionary else {}
  var key := _stem(step)
  counts[key] = int(counts.get(key, 0)) + 1
  result.append(key.sha256_text() + ":" + str(counts[key]))
 return result

static func _stem(step: Dictionary) -> String:
 var kind := StoryScene.kind_of(step)
 var parts: Array[String] = [kind]
 match kind:
  "dit": parts.append(str(step.get("dit", ""))); parts.append(str(step.get("texte", "")))
  "choix":
   var options: Array = step.choix if step.choix is Array else []
   var branches: Array[String] = []
   for option: Variant in options:
    if option is Dictionary:
     var keys: Array = (option.get("pose", {}) as Dictionary).keys() if option.get("pose", {}) is Dictionary else []
     keys.sort()
     branches.append(str(option.get("aller", "")) + ":" + ",".join(keys))
   branches.sort()
   parts.append_array(branches)
  "evenement":
   parts.append(str(step.evenement))
   parts.append(str(step.get("id", step.get("groupe", ""))))
  "pose", "ajoute":
   var changes: Dictionary = step[kind] if step[kind] is Dictionary else {}
   var keys: Array = changes.keys()
   keys.sort()
   for key: String in keys: parts.append(key)
  "cinematique": parts.append("1" if bool(step.cinematique) else "0")
  "notification", "objectif", "etiquette", "aller", "lieu": parts.append(str(step[kind]))
 return "\u001f".join(parts)

static func _ids(scene: StoryScene) -> Array[String]:
 return scene.checkpoints if scene.checkpoints.size() == scene.steps.size() else anchors(scene.steps)

static func capture(scene: StoryScene, index: int, cinematic: bool, after_event: bool = false) -> Dictionary:
 var ids := _ids(scene)
 return {"scene":scene.id, "index":index, "cinematique":cinematic,
  "ancre":ids[index] if index < ids.size() else "fin",
  "suivante":ids[index+1] if index+1 < ids.size() else "fin", "apres_evenement":after_event,
  "genre":StoryScene.kind_of(scene.steps[index]) if index < scene.steps.size() else "fin"}

static func resolve(scene: StoryScene, saved: Dictionary, flags: Dictionary) -> int:
 var ids := _ids(scene)
 var keys: Array[String] = ["ancre"]
 if str(saved.get("genre", "")) == "dit" or bool(saved.get("apres_evenement", false)): keys.append("suivante")
 for key: String in keys:
  var anchor := str(saved.get(key, ""))
  if anchor == "fin": return scene.steps.size()
  var found := ids.find(anchor) if not anchor.is_empty() else -1
  if found >= 0: return found
 var index := int(saved.get("index", -1))
 if index < 0: return index
 var raw: Variant = flags.get("recit.tableau3d", {})
 var tableau: Dictionary = raw if raw is Dictionary else {}
 var tag := str(tableau.get("prise", "")) if str(tableau.get("scene", "")) == scene.id else ""
 var candidates: Array[String] = []
 for version: Dictionary in DataFile.load_dict(LEGACY).get("scenes", {}).get(scene.id, []):
  if index >= version.ancres.size() or not bool(version.valides[index]): continue
  if not tag in version.tableaux[index]: continue
  var anchor := str(version.ancres[index])
  if (anchor == "fin" or ids.has(anchor)) and not anchor in candidates: candidates.append(anchor)
 # Une sauvegarde ancienne ne donne pas sa version de récit : ne pas inventer une migration
 # lorsque deux versions correspondent à des étapes différentes.
 if candidates.size() == 1: return ids.size() if candidates[0] == "fin" else ids.find(candidates[0])
 return index
