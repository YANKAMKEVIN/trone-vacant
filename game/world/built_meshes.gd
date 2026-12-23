class_name BuiltMeshes
extends RefCounted
## Formes calculées par le code, gardées d'une construction à l'autre : quand l'heure change, une région
## est rebâtie entière, mais son terrain et ses montagnes n'ont pas bougé. Les recalculer figeait l'écran
## 2,5 s sur un S24. Une seule version par sorte de forme : changer de région remplace l'ancienne.

static var _kept: Dictionary = {}


## La forme [param kind] calculée pour [param stamp] (empreinte de tout ce dont elle dépend), ou le
## résultat de [param maker] si l'empreinte est nouvelle.
static func keep(kind: String, stamp: int, maker: Callable) -> Variant:
	var entry: Dictionary = _kept.get(kind, {})
	if entry.is_empty() or int(entry.stamp) != stamp:
		entry = {"stamp": stamp, "forme": maker.call()}
		_kept[kind] = entry
	return entry.forme


static func clear() -> void:
	_kept.clear()
