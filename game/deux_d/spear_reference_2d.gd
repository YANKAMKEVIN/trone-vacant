class_name SpearReference2D
extends RefCounted
## Repères relevés sur les peintures : pied porteur et segment de la lance, en pixels de case.

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict("res://data/deux_d/lance_reference.json")
	return _data


static func profile(sprite: Sprite3D) -> Dictionary:
	if sprite == null or not sprite.has_meta("planche_combat") \
			or bool(sprite.get_meta("sans_reference_lance", false)):
		return {}
	var who := str(sprite.get_meta("figure", ""))
	var found: Dictionary = data().porteurs.get(who, {})
	var sheet: Dictionary = sprite.get_meta("planche_combat")
	return found if str(sheet.get("planche", "")) == str(found.get("planche", "")) else {}


static func point(sprite: Sprite3D, key: String, pose: String = "garde") -> Vector2:
	var spec := profile(sprite)
	if spec.is_empty():
		return Vector2.ZERO
	var overrides: Dictionary = spec.get("reperes", {}).get(pose, {})
	var raw: Array = spec.appuis.get(pose, spec.appuis.garde) if key == "appui" \
		else overrides.get(key, spec.get(key, [0, 0]))
	var p := Vector2(float(raw[0]), float(raw[1]))
	if str(sprite.get_meta("rangee_combat", "droite")) == "gauche":
		p.x = sprite.texture.get_width() / float(sprite.hframes) - p.x
	return p


## Décalage de l'image : le pied porteur dessiné reste sur l'origine de la figure.
static func anchor(sprite: Sprite3D, pose: String) -> void:
	if profile(sprite).is_empty():
		return
	if pose == "garde":
		pose = str(sprite.get_meta("planche_combat", {}).get("repos", pose))
	var size := sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes)
	var foot := point(sprite, "appui", pose)
	sprite.offset = Vector2(size.x * 0.5 - foot.x, foot.y - size.y * 0.5)


static func offset(sprite: Sprite3D, key: String, pose: String = "garde") -> Vector2:
	var delta := point(sprite, key, pose) - point(sprite, "appui", pose)
	return Vector2(delta.x, -delta.y) * sprite.pixel_size
