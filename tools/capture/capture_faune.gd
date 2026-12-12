extends SceneTree
## La faune ambiante (lot F1, docs/tech/faune.md) vue de près : dans chaque lieu demandé, une
## photo par groupe posé (bête, vol, petits oiseaux, insectes, poissons), caméra tournée vers
## lui depuis le côté de Kamé. Interface masquée.
## Résultat : build/captures/faune_<lieu>_<moment>_<n>_<genre>.png.
## Usage : xvfb-run godot --path . -s tools/capture/capture_faune.gd [-- lieu:moment …]

const DEFAULT: Array[String] = [
	"bergeries:jour", "lisiere:matin", "lisiere:nuit", "mbanda:jour", "gue_hippopotames:matin",
]
## Distance de la caméra à chaque genre de groupe, en mètres [D].
const DISTANCE := {"FaunaBeast": 6.0, "BirdFlock": 4.5, "InsectSwarm": 3.0, "FishSchool": 5.0}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var shots: Array = OS.get_cmdline_user_args()
	if shots.is_empty():
		shots = DEFAULT
	for spec: String in shots:
		var parts := spec.split(":")
		var state: RefCounted = load("res://core/state/game_state.gd").new()
		state.place = parts[0]
		state.moment = parts[1] if parts.size() > 1 else "jour"
		state.flags = {"prologue.fini": true, "ch1.etape": "fin"}
		var place: Node3D = load("res://game/world/place.gd").create(state)
		root.add_child(place)
		for i in 30:
			await process_frame
		for layer in place.find_children("*", "CanvasLayer", true, false):
			layer.visible = false
		if place.get("fauna") == null:
			print("Pas de faune : ", spec)
			place.queue_free()
			await process_frame
			continue
		var camera := Camera3D.new()
		camera.fov = 55.0
		camera.far = 400.0
		place.add_child(camera)
		camera.make_current()
		var n := 0
		for member in place.fauna.members:
			n += 1
			var kind: String = member.get_class() if member.get_script() == null \
				else String(member.get_script().get_global_name())
			_aim(camera, place, member, kind)
			for i in 8:
				await process_frame
			_aim(camera, place, member, kind)
			await process_frame
			var path := "res://build/captures/faune_%s_%d_%s.png" % [spec.replace(":", "_"), n, kind]
			root.get_viewport().get_texture().get_image().save_png(path)
			print("Capture : ", path)
		place.queue_free()
		await process_frame
	quit()


func _aim(camera: Camera3D, place: Node3D, member: Node3D, kind: String) -> void:
	var focus := _focus(member)
	var kame: Vector3 = place.get("player").global_position + Vector3.UP * 1.6
	if kind == "FaunaFlier":
		camera.global_position = kame
		camera.look_at(focus)
		return
	var away := Vector3(focus.x - kame.x, 0.0, focus.z - kame.z)
	away = away.normalized() if away.length() > 0.1 else Vector3.FORWARD
	var d: float = DISTANCE.get(kind, 5.0)
	var lift := 2.5 if kind == "FishSchool" else d * 0.3
	camera.global_position = focus - away * d + Vector3.UP * lift
	camera.look_at(focus)


func _focus(member: Node3D) -> Vector3:
	var kind: String = String(member.get_script().get_global_name())
	if kind == "BirdFlock":
		return member.get("mind").get("centre") + Vector3.UP * 0.2
	if kind == "InsectSwarm" and not (member.get("homes") as Array).is_empty():
		return member.get("homes")[0] + Vector3.UP * 1.0
	if kind == "FishSchool" and not (member.get("centres") as Array).is_empty():
		return member.get("centres")[0]
	return member.global_position + Vector3.UP * 0.5
