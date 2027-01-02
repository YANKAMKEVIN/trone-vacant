extends RefCounted
## Une ancienne sauvegarde garde son texte canonique, mais retrouve le geste ajouté avant lui.
## Opt-in par scène et ancien tableau : aucune prise ni conséquence narrative n’est rejouée ici.
static func choose(key: String, data: Dictionary, runner: StoryRunner) -> String:
	if runner == null:return key
	for phase: Dictionary in data.get(runner.scene.id,[]):
		if not StoryScene.holds(str(phase.get("si","")),runner.flags):continue
		if not key in phase.get("anciens_tableaux",[]):continue
		var start := _event(runner.scene,str(phase.get("apres","")))
		var end := _event(runner.scene,str(phase.get("avant","")))
		if bool(phase.get("avant_fin",false)):end=runner.scene.steps.size()
		var before_end:=runner.index<=end if bool(phase.get("inclut_avant",false)) else runner.index<end
		if start >= 0 and end > start and runner.index > start and before_end:
			return str(phase.get("prise",key))
	return key

static func _event(scene: StoryScene, key: String) -> int:
	for i in scene.steps.size():
		var step: Dictionary = scene.steps[i]
		if step.get("evenement","")=="jeu_scene" and step.get("id","")==key:return i
	return -1
