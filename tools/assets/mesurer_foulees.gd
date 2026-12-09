extends SceneTree
## Mesure les foulées de marche et de course sur le modèle de Kamé et les affiche au format
## de `data/player/locomotion.json` (section stride). À relancer quand une animation change :
##   godot --headless --path . -s tools/assets/mesurer_foulees.gd


func _initialize() -> void:
	await process_frame
	var loco := Locomotion.load_default()
	var model: Node3D = (load(loco.data.model) as PackedScene).instantiate()
	get_root().add_child(model)
	await process_frame
	var result := {}
	for gait in Locomotion.GAITS:
		result[gait] = StrideMeter.measure(model, loco.clips[gait], loco.data.foot_bone)
	print(JSON.stringify(result, "  "))
	quit()
