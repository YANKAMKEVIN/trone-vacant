extends Node
## Un détail du visage joue sous sa réplique, sans retarder le texte ni changer le récit.
## Les reprises et mouvements réduits retrouvent directement l'expression finale.
var director: StoryDirector
var resumed := false
var held: Array[Dictionary] = []
var tweens: Array[Tween] = []

static func attach(target: StoryDirector) -> void:
	var cue := load("res://game/story/performance_face_cue.gd").new() as Node
	cue.director = target
	target.add_child(cue)
	target.scene_started.connect(cue._started)
	target.line_presented.connect(cue._line)
	target.scene_finished.connect(cue._finished)

func _started(id: String) -> void:
	var saved: Variant = director.host.state.flags.get(StoryRunner.RESUME_FLAG,{})
	resumed = saved is Dictionary and str(saved.get("scene","")) == id

func _line(step: Dictionary) -> void:
	var instant := resumed or Settings.values.switch("mouvements_reduits")
	resumed = false
	for who: String in step.get("ferme_yeux", []):
		var body := StagingCast.find(director.place, director.cast, who)
		var face := FaceLife.of(body.get("frame"))
		if face == null: continue
		if not held.any(func(entry: Dictionary) -> bool: return entry.face == face):
			held.append({"face":face,"before":face.claim_lids(self)})
		if instant:
			face.hold_lids(1.0,self)
		else:
			var tween := create_tween()
			tweens.append(tween)
			tween.tween_method(face.hold_lids.bind(self),face.closed_lids,1.0,1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _finished(_id: String) -> void:
	for tween in tweens:
		if tween.is_valid(): tween.kill()
	tweens.clear()
	for entry in held:
		if is_instance_valid(entry.face): entry.face.release_lids(self)
	held.clear()

func _exit_tree() -> void:
	_finished("")
