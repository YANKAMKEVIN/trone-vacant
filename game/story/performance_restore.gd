extends RefCounted
## Une reprise ancienne peut précéder les tableaux sauvegardés : rétablir d’abord les
## interlocuteurs dans leur vrai lieu, sans rejouer les effets du récit.

static func run(d: StoryDirector, scene_id: String) -> void:
 if not d.host.casts_3d(): return
 var raw: Variant = d.host.state.flags.get(ScenePerformance.TABLEAU_FLAG,{})
 var saved: Dictionary = raw if raw is Dictionary else {}
 var key := str(saved.get("prise","")) if str(saved.get("scene","")) == scene_id else ""
 var story := DataFile.load_dict(ScenePerformance.STORY_PATH)
 key = preload("res://game/story/performance_resume_phase.gd").choose(key,story.get("reprises_phases",{}),d.runner)
 var context := str(story.get("reprises_contextuelles",{}).get(scene_id,""))
 if key.is_empty() and not context.is_empty() and d.runner != null:
  # Une nouvelle lecture ou une reprise avant l’entrée jouera encore ce geste.
  for i in d.runner.scene.steps.size():
   var step := d.runner.scene.steps[i]
   if step.get("evenement","") == "jeu_scene" and step.get("id","") == context:
    if i >= d.runner.index: return
    break
 var keys: Array[String] = []
 if not context.is_empty() and context != key: keys.append(context)
 if not key.is_empty():
  var data: Dictionary = DataFile.load_dict(ScenePerformance.PATH).get("scenes",{}).get(key,{})
  if data.is_empty(): data = story.get("scenes",{}).get(key,{})
  for previous: String in data.get("restaure_avant",[]): keys.append(previous)
  keys.append(key)
 var played := {}
 for take_id: String in keys:
  if played.has(take_id): continue
  played[take_id] = true
  for old: Node in d.place.get_children():
   if old is ScenePerformance and old.id == take_id:
    preload("res://game/story/performance_actor_handoff.gd").release_all(old)
    old.free()
  ScenePerformance.play(d,take_id,true)
