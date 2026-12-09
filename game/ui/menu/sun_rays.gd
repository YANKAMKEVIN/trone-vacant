class_name SunRays
extends Control
## Grands rayons solaires gravés derrière les médaillons (« Sceau solaire »), à la manière du
## disque du trône : coins de laiton très transparents, longs et courts en alternance.

const COUNT: int = 40

var center: Vector2 = Vector2.ZERO:
	set(value):
		center = value
		queue_redraw()
var radius: float = 400.0:
	set(value):
		radius = value
		queue_redraw()


func _ready() -> void:
	name = "Rayons"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var brass := UiTokens.color("LAITON")
	for i in COUNT:
		var a := i * TAU / COUNT
		var long := i % 2 == 0
		var inner := radius * (0.42 if long else 0.55)
		var outer := radius * (1.25 if long else 0.98)
		var half := (0.018 if long else 0.012) * PI
		var d := Vector2.RIGHT.rotated(a)
		var points := PackedVector2Array([center + d * inner,
			center + Vector2.RIGHT.rotated(a - half) * outer, center + Vector2.RIGHT.rotated(a + half) * outer])
		var colors := PackedColorArray([Color(brass, 0.0), Color(brass, 0.15 if long else 0.09),
			Color(brass, 0.15 if long else 0.09)])
		draw_polygon(points, colors)
