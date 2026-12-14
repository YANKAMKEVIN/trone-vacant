extends SceneTree
## Découpe les bustes des dialogues 2D dans les planches peintes : fond retiré depuis les bords
## (couleur proche du fond voisin), contour adouci et débarrassé de la couleur du fond.
## godot --headless --path . -s tools/assets/portraits_2d.gd -- <dossier des planches>

const SPEC: String = "res://tools/assets/portraits_2d.json"
const OUT: String = "res://assets/deux_d/portraits/"
## Écart de couleur au fond estimé sous lequel un pixel atteint depuis le bord est du fond.
const NEAR: float = 0.075
const SIZE: int = 320
## Rayon (px) des encoches rebouchées dans la silhouette.
const NICK: int = 2


func _init() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SPEC))
	for who: String in spec.bustes:
		var one: Dictionary = spec.bustes[who]
		var source := str(one.source)
		var path := folder.path_join(source.get_file())
		if source.begins_with("medaillons/"):
			path = ProjectSettings.globalize_path("res://assets/ui/portraits/" + source.get_file())
		elif source.begins_with("figures/"):
			path = ProjectSettings.globalize_path("res://assets/deux_d/figures/" + source.get_file())
		var image := Image.load_from_file(path)
		image.convert(Image.FORMAT_RGBA8)
		var zone: Array = one.zone
		var side := int(zone[2])
		var bust := image.get_region(Rect2i(int(zone[0]), int(zone[1]), side, side))
		if not bool(one.get("plein", false)):
			cut(bust, bool(one.get("bas", false)), float(one.get("ecart", NEAR)))
		bust.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
		bust.save_webp(ProjectSettings.globalize_path(OUT + who + ".webp"), true, 0.93)
		print(who)
	quit()


## [param low] : le fond se voit aussi sous les bras, jusqu'en bas de l'image.
static func cut(image: Image, low: bool, near: float) -> void:
	var w := image.get_width()
	var h := image.get_height()
	var outside := PackedByteArray()
	outside.resize(w * h)
	var queue: Array[Vector2i] = []
	for x in w:
		queue.append(Vector2i(x, 0))
	for y in (h if low else int(h * 0.55)):
		queue.append(Vector2i(0, y))
		queue.append(Vector2i(w - 1, y))
	var base := _base(image)
	var head := 0
	while head < queue.size():
		var p := queue[head]
		head += 1
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or outside[p.y * w + p.x] == 1:
			continue
		if _gap(image.get_pixelv(p), base[p.y]) > near:
			continue
		outside[p.y * w + p.x] = 1
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			queue.append(p + d)
	# Les trous de fond entre deux mèches ou sous un bras, fermés par le dessin.
	for y in h:
		for x in w:
			if outside[y * w + x] == 0 and _gap(image.get_pixel(x, y), base[y]) < near * 0.3 and _flat(image, x, y):
				outside[y * w + x] = 1
	_fill_nicks(outside, w, h)
	_keep_body(outside, w, h)
	var source := image.duplicate() as Image
	for y in h:
		for x in w:
			var sum := 0.0
			var weight := 0.0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q := Vector2i(clampi(x + dx, 0, w - 1), clampi(y + dy, 0, h - 1))
					var k := 2.0 if dx == 0 and dy == 0 else 1.0
					sum += k * (1 - outside[q.y * w + q.x])
					weight += k
			var a := smoothstep(0.4, 1.0, sum / weight)
			var c := source.get_pixel(x, y)
			if a > 0.02 and a < 0.99:
				var bg := base[y]
				c = Color(clampf((c.r - (1.0 - a) * bg.r) / a, 0, 1), clampf((c.g - (1.0 - a) * bg.g) / a, 0, 1), clampf((c.b - (1.0 - a) * bg.b) / a, 0, 1))
			c.a = a
			image.set_pixel(x, y, c)


## Rebouche les encoches étroites : le fond ne garde que les endroits où tient un disque de
## [constant NICK] pixels.
static func _fill_nicks(outside: PackedByteArray, w: int, h: int) -> void:
	var kept := PackedByteArray()
	kept.resize(w * h)
	for y in h:
		for x in w:
			if outside[y * w + x] == 0 or not _disc(outside, w, h, x, y):
				continue
			for dy in range(-NICK, NICK + 1):
				for dx in range(-NICK, NICK + 1):
					var q := Vector2i(x + dx, y + dy)
					if dx * dx + dy * dy <= NICK * NICK and q.x >= 0 and q.y >= 0 and q.x < w and q.y < h:
						kept[q.y * w + q.x] = 1
	for i in w * h:
		outside[i] = mini(outside[i], kept[i])


static func _disc(outside: PackedByteArray, w: int, h: int, x: int, y: int) -> bool:
	for dy in range(-NICK, NICK + 1):
		for dx in range(-NICK, NICK + 1):
			var q := Vector2i(x + dx, y + dy)
			if dx * dx + dy * dy <= NICK * NICK and q.x >= 0 and q.y >= 0 and q.x < w and q.y < h \
					and outside[q.y * w + q.x] == 0:
				return false
	return true


## Ne garde que la plus grande forme : les taches de fond oubliées disparaissent.
static func _keep_body(outside: PackedByteArray, w: int, h: int) -> void:
	var seen := PackedInt32Array()
	seen.resize(w * h)
	var best := 0
	var best_size := 0
	var mark := 0
	for start in w * h:
		if outside[start] == 1 or seen[start] != 0:
			continue
		mark += 1
		var stack: Array[int] = [start]
		seen[start] = mark
		var count := 0
		while not stack.is_empty():
			var i: int = stack.pop_back()
			count += 1
			var x := i % w
			for j: int in [i - 1 if x > 0 else -1, i + 1 if x < w - 1 else -1, i - w, i + w]:
				if j >= 0 and j < w * h and outside[j] == 0 and seen[j] == 0:
					seen[j] = mark
					stack.append(j)
		if count > best_size:
			best_size = count
			best = mark
	for i in w * h:
		if seen[i] != best:
			outside[i] = 1


## Fond de chaque ligne : moyenne des deux bords, gardée plus bas quand les épaules les touchent.
static func _base(image: Image) -> PackedColorArray:
	var out := PackedColorArray()
	var last := (image.get_pixel(2, 2) + image.get_pixel(image.get_width() - 3, 2)) / 2.0
	for y in image.get_height():
		var now := (image.get_pixel(2, y) + image.get_pixel(image.get_width() - 3, y)) / 2.0
		if _gap(now, last) < NEAR * 0.5:
			last = last.lerp(now, 0.2)
		out.append(last)
	return out


static func _gap(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


static func _flat(image: Image, x: int, y: int) -> bool:
	var c := image.get_pixel(x, y)
	for d: Vector2i in [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2)]:
		var q := Vector2i(clampi(x + d.x, 0, image.get_width() - 1), clampi(y + d.y, 0, image.get_height() - 1))
		if _gap(image.get_pixelv(q), c) > 0.03:
			return false
	return true
