extends SceneTree
## Flamme du jeu 2D : la flamme peinte en blanc (`assets/fx/flamme.webp`) reçoit ses couleurs une
## fois pour toutes (bord rouge orangé, corps orange, cœur jaune), car le 2D pose ses flammes par
## transparence : teintée d'une seule couleur, elle devenait une tache unie.
## godot --headless --path . -s tools/assets/flamme_2d.gd

const FROM := "res://assets/fx/flamme.webp"
const TO := "res://assets/fx/flamme_2d.webp"


func _init() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(FROM))
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	var soft := src.duplicate() as Image
	soft.resize(maxi(w / 12, 2), maxi(h / 12, 2), Image.INTERPOLATE_LANCZOS)
	soft.resize(w, h, Image.INTERPOLATE_CUBIC)
	var g := Gradient.new()
	g.set_color(0, Color("b5300f"))
	g.set_color(1, Color("ffe58a"))
	g.add_point(0.45, Color("f0701c"))
	g.add_point(0.75, Color("ffb03a"))
	for y in h:
		for x in w:
			var a := src.get_pixel(x, y).a
			var low := smoothstep(0.25, 0.85, float(y) / h)
			var heat := clampf(soft.get_pixel(x, y).a * (0.45 + 0.6 * low), 0.0, 1.0) * (0.55 + 0.45 * a)
			var c := g.sample(heat)
			c.a = a
			src.set_pixel(x, y, c)
	src.save_webp(ProjectSettings.globalize_path(TO), true, 0.92)
	print("OK %d×%d" % [w, h])
	quit()
