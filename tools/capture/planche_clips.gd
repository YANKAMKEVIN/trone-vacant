extends SceneTree
## Planche des clips de combat reciblés (lot A2) : chaque modèle, chaque geste, à trois instants
## (début, milieu, fin d'élan), pour juger le reciblage à l'œil.
##   godot --path . --rendering-driver opengl3 -s tools/capture/planche_clips.gd -- \
##     --sortie=/tmp/planche --modeles=alma,garde_essomba --gestes=frappe_lance,parade

var _out := "/tmp/planche_clips"
var _models: PackedStringArray = ["alma", "garde_essomba", "kame"]
var _usages: PackedStringArray = []


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortie="):
			_out = arg.trim_prefix("--sortie=")
		elif arg.begins_with("--modeles="):
			_models = arg.trim_prefix("--modeles=").split(",")
		elif arg.begins_with("--gestes="):
			_usages = arg.trim_prefix("--gestes=").split(",")
	if _usages.is_empty():
		_usages = PackedStringArray((CombatClips.data().get("usages", {}) as Dictionary).keys())
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(-2.2, 1.1, -2.6)
	cam.look_at_from_position(cam.position, Vector3(0, 0.85, 0))
	cam.fov = 40
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 30, 0)
	stage.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.32, 0.3, 0.28)
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	env.environment.ambient_light_energy = 0.6
	stage.add_child(env)
	for id in _models:
		var body := CharacterModel.create(id)
		if body == null:
			continue
		stage.add_child(body)
		for usage in _usages:
			var clip := CombatClips.LIBRARY + "/" + CombatClips.clip_of(usage)
			if not body.player.has_animation(clip):
				print("Capture ", id, " ", usage, " : absent")
				continue
			var length := body.player.get_animation(clip).length
			for f in [0.0, 0.35, 0.6]:
				body.player.play(clip)
				body.player.seek(length * f, true)
				body.player.pause()
				for i in 3:
					await process_frame
				await RenderingServer.frame_post_draw
				var path := "%s/%s_%s_%02d.png" % [_out, id, usage, int(f * 100)]
				root.get_viewport().get_texture().get_image().save_png(path)
			print("Capture ", id, " ", usage)
		body.queue_free()
		await process_frame
	quit()
