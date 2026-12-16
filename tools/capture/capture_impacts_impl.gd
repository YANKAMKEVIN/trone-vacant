extends RefCounted
## Banc natif des réactions : mêmes corps, directions opposées, critique, rafale et chute.
## --controle : contrôles silencieux ; sinon captures et film sous Xvfb en CI uniquement.

const OUT: String = "res://build/captures/impacts"
const CASES: Array[Dictionary] = [
	{"id": "enfant_face", "adulte": false, "source": Vector3.FORWARD},
	{"id": "enfant_dos", "adulte": false, "source": Vector3.BACK},
	{"id": "adulte_gauche", "adulte": true, "source": Vector3.LEFT},
	{"id": "adulte_droite", "adulte": true, "source": Vector3.RIGHT},
	{"id": "adulte_critique", "adulte": true, "source": Vector3.LEFT, "fort": true},
	{"id": "adulte_reduit", "adulte": true, "source": Vector3.LEFT, "fort": true, "reduit": true},
	{"id": "adulte_rafale", "adulte": true, "source": Vector3.LEFT, "rafale": true},
	{"id": "adulte_chute", "adulte": true, "source": Vector3.LEFT, "chute": true},
]
var _control: bool = false
var _results: Array[Dictionary] = []
var _failed: bool = false


var tree: SceneTree


func run(tree_: SceneTree) -> void:
	tree = tree_
	_control = "--controle" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(OUT)
	for item in CASES:
		HeroNames.flags = {"chapitre1.fini": item.adulte, "chapitre3.fini": item.adulte}
		var stage := BattleStage.new()
		tree.root.add_child(stage)
		stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
		stage.reduced_motion = bool(item.get("reduit", false))
		var figure := stage.figure("kame")
		figure.position = Vector3.ZERO
		figure.rotation.y = 0.0
		for uid in ["alma", "garde_essomba#1", "garde_essomba#2"]:
			if stage.figure(uid) != null:
				stage.figure(uid).visible = false
		stage.camera.position = Vector3(2.5, 1.65, 3.8)
		stage.camera.look_at(Vector3(0, 0.9, 0))
		var label := Label.new()
		label.text = String(item.id)
		label.position = Vector2(18, 18)
		stage.add_child(label)
		await _frames(12)
		await _photo(item.id, 0)
		var reaction := BattleHitReaction.of(figure)
		var home := figure.transform
		reaction.play(figure.global_position + (item.source as Vector3),
			bool(item.get("fort", false)), stage.speed, stage.reduced_motion)
		await _frames(2)
		var peak := reaction.last_angle
		await _photo(item.id, 1)
		if item.get("rafale", false):
			reaction.play(figure.global_position - (item.source as Vector3), true, 1.0, false)
		if item.get("chute", false):
			stage.play_fall("kame")
		await _frames(24)
		await _photo(item.id, 2)
		var ok := figure.transform.is_equal_approx(home) and not reaction.active and peak > 0
		_results.append({"cas": item.id, "angle_pic_rad": peak, "ok": ok, "rendu": not _control})
		_failed = _failed or not ok
		stage.queue_free()
		await _frames(2)
	var file := FileAccess.open(OUT + "/impacts.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(_results, "\t"))
	file.close()
	print("IMPACTS : ", _results.size(), " cas ; réussi=", not _failed)
	tree.quit(1 if _failed else 0)


func _frames(count: int) -> void:
	for i in count:
		await tree.process_frame


func _photo(id: String, phase: int) -> void:
	if _control:
		return
	await RenderingServer.frame_post_draw
	tree.root.get_texture().get_image().save_png(OUT + "/" + id + "_" + str(phase) + ".png")
