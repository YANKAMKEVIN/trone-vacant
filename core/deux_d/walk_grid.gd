class_name WalkGrid
extends RefCounted
## Grille de marche d'une carte 2D ([MapLayout2D]) : les cases qu'un corps de
## [member body_radius] px peut occuper sans toucher un mur. Sert au bot (chemin vers le
## déclencheur suivant) et aux tests (chaque déclencheur est atteignable depuis le départ).
## Logique pure.

## Côté d'une case, en px [D].
const CELL: int = 24

var layout: MapLayout2D
var body_radius: float = 20.0
var astar: AStarGrid2D = AStarGrid2D.new()


static func build(map: MapLayout2D, radius: float = 20.0) -> WalkGrid:
	var grid := WalkGrid.new()
	grid.layout = map
	grid.body_radius = radius
	var cells := Vector2i(ceili(map.size.x / CELL), ceili(map.size.y / CELL))
	grid.astar.region = Rect2i(Vector2i.ZERO, cells)
	grid.astar.cell_size = Vector2(CELL, CELL)
	grid.astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.astar.update()
	for x in cells.x:
		for y in cells.y:
			grid.astar.set_point_solid(Vector2i(x, y), not grid.is_free(grid.center(Vector2i(x, y))))
	return grid


## Centre de la case [param cell], en px.
func center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * CELL + Vector2(CELL, CELL) / 2.0


func cell_of(point: Vector2) -> Vector2i:
	var region := astar.region
	return Vector2i(clampi(int(point.x / CELL), 0, region.size.x - 1),
		clampi(int(point.y / CELL), 0, region.size.y - 1))


## Vrai si un corps centré en [param point] ne touche aucun mur (centre et quatre bords).
func is_free(point: Vector2) -> bool:
	for offset in [Vector2.ZERO, Vector2(body_radius, 0), Vector2(-body_radius, 0),
			Vector2(0, body_radius), Vector2(0, -body_radius)]:
		if layout.blocked(point + offset):
			return false
	return true


## Case libre la plus proche de [param point] (recherche en anneaux), ou (-1, -1).
func nearest_free(point: Vector2) -> Vector2i:
	var start := cell_of(point)
	for ring in 12:
		var best := Vector2i(-1, -1)
		var best_d := INF
		for dx in range(-ring, ring + 1):
			for dy in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var c := start + Vector2i(dx, dy)
				if astar.is_in_boundsv(c) and not astar.is_point_solid(c):
					var d := center(c).distance_to(point)
					if d < best_d:
						best_d = d
						best = c
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)


## Chemin en px de [param from] vers [param to] (vide s'il n'y en a pas).
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var a := nearest_free(from)
	var b := nearest_free(to)
	if a.x < 0 or b.x < 0:
		return PackedVector2Array()
	var cells := astar.get_id_path(a, b)
	var out := PackedVector2Array()
	for c in cells:
		out.append(center(c))
	if not out.is_empty():
		out.append(to if is_free(to) else center(b))
	return out
