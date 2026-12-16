extends GutTest
## Lire une réplique dans le banc ne fait pas passer une patrouille devant le bot immobile.

class Pulse extends Node:
	var frames: int = 0
	func _physics_process(_delta: float) -> void:
		frames += 1

class QuietStory extends Node:
	var panel := Control.new()
	var choices := Control.new()
	var layer := CanvasLayer.new()
	func _ready() -> void:
		add_child(layer)
		layer.add_child(panel)
		layer.add_child(choices)
		panel.visible = false


func test_reading_a_line_preserves_the_world_clock_and_restores_the_ui_mode() -> void:
	var pulse := Pulse.new()
	add_child_autofree(pulse)
	var story := QuietStory.new()
	add_child_autofree(story)
	var bot := Node.new()
	add_child_autofree(bot)
	var cap := Engine.max_fps
	Engine.max_fps = 60
	for path in ["qa_parcours_impl.gd", "qa3d_parcours_impl.gd"]:
		var impl: RefCounted = load("res://tools/qa/" + path).new()
		impl.set("_tree", get_tree())
		impl.set("_speed", 1.0)
		impl.set("_bot", bot)
		impl.set("_pending", {"story": story, "who": "test"})
		var before := pulse.frames
		var mode := story.layer.process_mode
		await impl.call("_hold_line")
		assert_eq(pulse.frames, before, path + " : pas de patrouille pendant la lecture")
		assert_false(get_tree().paused)
		assert_eq(story.layer.process_mode, mode)
		assert_eq(bot.process_mode, Node.PROCESS_MODE_INHERIT)
	Engine.max_fps = cap
