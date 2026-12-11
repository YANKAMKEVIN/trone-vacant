extends SceneTree
## Mesure les foulées de marche et de course sur le modèle de Kamé et les affiche au format
## de `data/player/locomotion.json` (section stride). À relancer quand une animation change :
##   godot --headless --path . -s tools/assets/mesurer_foulees.gd [-- sika]
## (le héros de `data/partie/heros.json` ; Kamé par défaut), ou un fichier de locomotion :
##   … -- res://data/player/locomotion_kame_adulte.json


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var which: String = args[0] if not args.is_empty() else PartyState.leader()
	var loco := Locomotion.from_data(DataFile.load_dict(which)) if which.ends_with(".json") \
		else Locomotion.load_hero(which)
	var model: Node3D = (load(loco.data.model) as PackedScene).instantiate()
	get_root().add_child(model)
	await process_frame
	var result := {}
	for gait in Locomotion.GAITS:
		result[gait] = StrideMeter.measure(model, loco.clips[gait], loco.data.foot_bone)
	print(JSON.stringify(result, "  "))
	quit()
