extends SceneTree
## Captures du récit du chapitre 5 pour relecture (PR) : le conseil de Kélenga et ses trois choix
## (le jugement de la mère ouvert), puis le serment sous le grand arbre. Enregistre
## build/captures/ch5_recit_*.png.
## Usage : xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##   -s tools/capture/capture_chapitre5_recit.gd -- --depart=chapitre5_justice

var boot: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	boot = load("res://game/boot/boot.tscn").instantiate()
	root.add_child(boot)
	await _frames(10)
	var flags: Dictionary = root.get_node("Saves").state.flags
	flags.merge({"ch5.etape": "falaises", "ch5.pas": 6, "quete.potiere": "finie",
		"recit.ch5_03_feu": true, "recit.ch5_05_camp": true}, true)
	boot.call("travel", {"lieu": "kelenga", "position": [0.0, 4.5], "orientation": 0.0, "moment": "jour"})
	await create_timer(2.5, true, true).timeout
	var place: Node = boot.get("place")
	place.story.play("ch5_07_conseil")
	await create_timer(1.6, true, true).timeout
	_save("ch5_recit_1_conseil")
	for guard in 60:
		if place.story.choices.visible:
			break
		place.story.panel.tap()
		place.story.panel.tap()
		await _frames(2)
	await create_timer(0.6, true, true).timeout
	_save("ch5_recit_2_choix")
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(name: String) -> void:
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
