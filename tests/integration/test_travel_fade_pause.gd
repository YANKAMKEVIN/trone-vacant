extends GutTest
## La lecture capturée fige le monde, pas le fondu qui doit dévoiler sa première réplique.

class QuietBoot extends Boot:
	func _ready() -> void:
		pass

class QuietBoot2D extends Boot2D:
	func _ready() -> void:
		pass

class Pulse extends Node:
	var frames: int = 0
	func _physics_process(_delta: float) -> void:
		frames += 1


func _fade(boot: Node, done: Array[bool]) -> void:
	await boot.call("_fade", 1.0)
	done[0] = true


func test_travel_fade_finishes_while_the_world_remains_paused_in_both_versions() -> void:
	for boot: Node in [QuietBoot.new(), QuietBoot2D.new()]:
		add_child_autofree(boot)
		var pulse := Pulse.new()
		add_child_autofree(pulse)
		await wait_physics_frames(2)
		var before := pulse.frames
		var done: Array[bool] = [false]
		_fade(boot, done)
		get_tree().paused = true
		# Même horloge de moteur que le tween ; le temps mural inclut le chargement initial.
		await get_tree().create_timer(UiTokens.duration("fondu_voyage") + 0.3, true).timeout
		var still := pulse.frames
		get_tree().paused = false
		assert_true(done[0], "le fondu termine sans relancer le monde")
		assert_almost_eq((boot.get("veil") as ColorRect).color.a, 1.0, 0.01)
		assert_eq(still, before, "les patrouilles ne profitent pas de la lecture pour marcher")
