class_name RegionMap
extends RefCounted
## Relief d'une région continue, calculé d'avance (`data/regions/<id>.json`, écrit par
## `tools/region/`) : une hauteur et une matière par mètre. Le calculer au chargement, comme un lieu
## tracé ([TrailField]), prendrait plusieurs secondes sur téléphone. Logique pure.

const DIR: String = "res://data/regions/%s.json"
enum Matter { HERBE, CHEMIN, ROCHE, CHAMP, LIT }

var id: String = ""
## Points de grille par côté, et mètres entre deux points.
var side: int = 0
var step: float = 1.0
var heights: PackedFloat32Array = PackedFloat32Array()
var matters: PackedByteArray = PackedByteArray()
## Creux sans retour, un bit par case (`tools/region/pieges.py`) ; vide : aucun.
var traps: PackedByteArray = PackedByteArray()


static func load_region(region_id: String) -> RegionMap:
	return RegionMap.from_data(DataFile.load_dict(DIR % region_id))


## Null si les données manquent ou n'ont pas la bonne taille.
static func from_data(data: Dictionary) -> RegionMap:
	var map := RegionMap.new()
	map.id = str(data.get("id", ""))
	map.side = int(data.get("cote", 0))
	map.step = float(data.get("pas", 1.0))
	var raw := Marshalls.base64_to_raw(str(data.get("hauteurs", "")))
	map.matters = Marshalls.base64_to_raw(str(data.get("matieres", "")))
	map.traps = Marshalls.base64_to_raw(str(data.get("pieges", "")))
	var count := map.side * map.side
	if count == 0 or raw.size() != count * 2 or map.matters.size() != count:
		push_error("Région illisible : %s" % map.id)
		return null
	map.heights.resize(count)
	for i in count:
		map.heights[i] = raw.decode_s16(i * 2) / 100.0
	return map


## Demi-côté de la région, en mètres.
func half() -> float:
	return (side - 1) * step / 2.0


func at(column: int, row: int) -> float:
	return heights[clampi(row, 0, side - 1) * side + clampi(column, 0, side - 1)]


func matter(column: int, row: int) -> int:
	return matters[clampi(row, 0, side - 1) * side + clampi(column, 0, side - 1)]


## Matière sous le point (x, z).
func matter_at(point: Vector2) -> int:
	var g := (point + Vector2.ONE * half()) / step
	return matter(roundi(g.x), roundi(g.y))


func has_traps() -> bool:
	return not traps.is_empty()


## Vrai si, de (x, z), aucune pente ne ramène à un chemin.
func trapped(point: Vector2) -> bool:
	if traps.is_empty():
		return false
	var g := (point + Vector2.ONE * half()) / step
	var i := clampi(roundi(g.y), 0, side - 1) * side + clampi(roundi(g.x), 0, side - 1)
	return (traps[i >> 3] >> (7 - (i & 7))) & 1 == 1


## Hauteur du sol en (x, z), interpolée entre les quatre points voisins.
func height_at(point: Vector2) -> float:
	var g := (point + Vector2.ONE * half()) / step
	var c := clampi(floori(g.x), 0, side - 2)
	var r := clampi(floori(g.y), 0, side - 2)
	var u := clampf(g.x - c, 0.0, 1.0)
	var v := clampf(g.y - r, 0.0, 1.0)
	return lerpf(lerpf(at(c, r), at(c + 1, r), u), lerpf(at(c, r + 1), at(c + 1, r + 1), u), v)


func normal_at(column: int, row: int) -> Vector3:
	return Vector3(at(column - 1, row) - at(column + 1, row), 2.0 * step,
		at(column, row - 1) - at(column, row + 1)).normalized()
