extends RefCounted

func run(tree: SceneTree) -> void:
 var path := ""
 for arg: String in OS.get_cmdline_user_args():
  if arg.begins_with("--sources="): path = arg.get_slice("=", 1)
 if path.is_empty():
  push_error("--sources=<instantanés JSON canoniques> requis"); tree.quit(1); return
 if not FileAccess.file_exists(path):
  push_error("Sources de reprise absentes"); tree.quit(1); return
 var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
 if not parsed is Dictionary or not parsed.get("versions") is Array:
  push_error("Sources de reprise invalides"); tree.quit(1); return
 var source: Dictionary = parsed
 var output := {"_doc":"Reprises sans ancre : repères canoniques de main 143ef044 et du point QA 6540ccee. Les cas ambigus gardent l’index ; les nouveaux points portent leur propre ancre.", "scenes":{}}
 for version: Dictionary in source.versions:
  for raw: Dictionary in version.scenes:
   var scene := StoryScene.from_data(raw)
   var record := {"source":str(version.source), "ancres":scene.checkpoints.duplicate(), "valides":[], "tableaux":_tableaux(scene, version.takes)}
   record.ancres.append("fin")
   for i in scene.steps.size():
    var kind := StoryScene.kind_of(scene.steps[i])
    var after_event := i > 0 and StoryScene.kind_of(scene.steps[i-1]) == "evenement"
    record.valides.append(not kind in ["pose", "ajoute", "etiquette", "aller"] or after_event)
   record.valides.append(true)
   var versions: Array = output.scenes.get(scene.id, [])
   if not versions.any(func(old: Dictionary) -> bool: return old.ancres == record.ancres and old.tableaux == record.tableaux): versions.append(record)
   output.scenes[scene.id] = versions
 var target := FileAccess.open("res://data/recit/reprises_legacy.json", FileAccess.WRITE)
 var names: Array = output.scenes.keys()
 names.sort()
 var rows: Array[String] = ["{\n \"_doc\": " + JSON.stringify(output._doc) + ",\n \"scenes\": {"]
 for i in names.size(): rows.append("  " + JSON.stringify(names[i]) + ": " + JSON.stringify(output.scenes[names[i]]) + ("," if i < names.size()-1 else ""))
 rows.append(" }\n}\n")
 target.store_string("\n".join(rows))
 print("STORY_CHECKPOINTS_BUILT ", output.scenes.size())
 tree.quit()

func _tableaux(scene: StoryScene, takes: Dictionary) -> Array:
 var result: Array = []
 for i in scene.steps.size() + 1: result.append([])
 var pending: Array = [[0, ""]]
 var seen := {}
 while not pending.is_empty():
  var state: Array = pending.pop_back()
  var index := int(state[0])
  var tag := str(state[1])
  var key := str(index) + ":" + tag
  if seen.has(key): continue
  seen[key] = true
  if not tag in result[index]: result[index].append(tag)
  if index == scene.steps.size(): continue
  var step := scene.steps[index]
  var kind := StoryScene.kind_of(step)
  if kind == "evenement" and str(step.get("evenement", "")) == "jeu_scene":
   var next := str(step.get("id", ""))
   if not bool(takes.get(next, {}).get("ephemere", false)):
    pending.append([index + 1, tag])  # prise inactive dans certains anciens lieux ou en 2D
    tag = next
    if not tag in result[index]: result[index].append(tag)
  if kind in ["fin", "lieu"]: continue
  if kind == "choix":
   for option: Dictionary in step.choix:
    pending.append([int(scene.labels[option.aller]) if option.has("aller") else index + 1, tag])
  elif kind == "aller":
   pending.append([int(scene.labels[step.aller]), tag])
   if step.has("si"): pending.append([index + 1, tag])
  else:
   pending.append([index + 1, tag])
 return result
