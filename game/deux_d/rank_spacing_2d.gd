class_name RankSpacing2D
extends RefCounted
## Combat 2D vu de côté : deux corps larges d'un même rang (hippopotames, crocodiles) ne doivent pas
## se cacher l'un l'autre (défaut vu le 15/12). Chaque voisin est repoussé vers l'extérieur jusqu'à
## laisser entre deux centres la demi-largeur peinte de chacun, tassée de OVERLAP_KEPT [D].

## Part de la largeur peinte gardée comme encombrement (l'image a des marges, les corps peuvent se frôler) [D].
const OVERLAP_KEPT: float = 0.85
## Demi-encombrement (m) qu'un corps peut avoir sans reculer de la borne des centres [D].
const EDGE_KEPT: float = 0.75

## Le rang de droite reste à gauche des boutons de défense : part de la demi-largeur du terrain [D].
const UI_RIGHT_SHARE: float = 0.7


## Rang trop serré : un corps sur deux recule, l'autre avance (m), pour ne plus se masquer [D].
const ROW_DEPTH: float = 0.8
## Recul apparent par mètre de profondeur vers la caméra : la ligne de devant se resserre d'autant,
## pour ne pas glisser sous les boutons de défense [D].
const PERSPECTIVE: float = 0.147
## Deux mêmes soldats côte à côte : recul (m) d'un sur deux, sinon leurs lances alignées n'en font
## qu'une qui traverse le voisin ; et sa lumière un peu plus sourde, pour les distinguer [D].
const TWIN_DEPTH: float = 0.9
const TWIN_SHADE: float = 0.84


## Profondeurs (m, + vers la caméra) du rang : vide si tout le monde a sa place côte à côte ; sinon
## une ligne sur deux au fond (le plus proche du centre d'abord) et l'autre devant.
static func rows(placed: Array, widths: Array) -> Array:
	for i in range(1, placed.size()):
		var need := (float(widths[i - 1]) + float(widths[i])) * 0.5 * OVERLAP_KEPT
		if float(placed[i]) - float(placed[i - 1]) < need - 0.05:
			return range(placed.size()).map(func(k: int) -> float: return -ROW_DEPTH if k % 2 == 0 else ROW_DEPTH)
	return []


## Profondeurs d'un rang où des voisins portent la même figure : le second de chaque paire recule.
static func twins(names: Array) -> Array:
	var out: Array = []
	out.resize(names.size())
	out.fill(0.0)
	var any := false
	for i in range(1, names.size()):
		if names[i] != "" and names[i] == names[i - 1] and float(out[i - 1]) == 0.0:
			out[i] = -TWIN_DEPTH
			any = true
	return out if any else []


## Borne des centres (m) du rang de [param side] (+1 : droite, côté des boutons de défense).
static func side_limit(side: float, half_width: float, edge: float) -> float:
	return minf(half_width - edge, half_width * UI_RIGHT_SHARE) if side > 0.0 else half_width - edge


## [param xs] : distances au centre, du plus proche au plus loin ; [param widths] : largeurs peintes (m).
## Rend les distances repoussées vers l'extérieur, jamais rapprochées.
## Le dernier corps ne dépasse pas [param limit] (centre) plus la marge que lui laisse sa largeur ;
## sinon le rang est réparti régulièrement entre [param front] et cette borne.
static func spread(xs: Array, widths: Array, limit: float = INF, front: float = 0.0) -> Array:
	var out: Array = xs.duplicate()
	for i in range(1, out.size()):
		var need := (float(widths[i - 1]) + float(widths[i])) * 0.5 * OVERLAP_KEPT
		out[i] = maxf(float(out[i]), float(out[i - 1]) + need)
	if out.size() < 2:
		return out
	var last := limit - maxf(0.0, float(widths[-1]) * 0.5 - EDGE_KEPT)
	var over := float(out[-1]) - last
	if over <= 0.0:
		return out
	if float(out[0]) - over >= front:
		return out.map(func(x: float) -> float: return x - over)
	var first := minf(float(out[0]), maxf(front, float(xs[0])))
	var n := out.size() - 1
	return range(out.size()).map(func(i: int) -> float: return lerpf(first, maxf(first, last), float(i) / n))


## Largeur (m) du corps lui-même, prise sur sa planche de marche (une image, sans l'arme tendue
## des gestes de combat) à sa taille de combat.
static func width_of(root: Node3D) -> float:
	var body := root.get_node_or_null("Peint") as Sprite3D
	var who := str(body.get_meta("figure", "")) if body != null else ""
	if who == "" or not Figure2D.has_art(who):
		return 0.6
	var sheet := load(str(Figure2D.entry(who).planche)) as Texture2D
	var cell := Vector2(sheet.get_size().x / float(Figure2D.columns(who)), sheet.get_size().y / 4.0)
	return float(body.get_meta("taille", 1.7)) * cell.x / cell.y


static func _figure_name(root: Node3D) -> String:
	var body := root.get_node_or_null("Peint") as Sprite3D
	return str(body.get_meta("figure", "")) if body != null else ""


## Applique [method spread] aux deux rangs de [param figures] (uid → Node3D), et garde [param home]
## et les anneaux [param rings] au même pas ; [param limit] : borne des centres (m).
static func unpile(figures: Dictionary, home: Dictionary, rings: Dictionary, limit: float = INF, front: float = 0.0, left_limit: float = -1.0) -> void:
	for side: float in [-1.0, 1.0]:
		var rank: Array = figures.keys().filter(func(uid: String) -> bool: return (figures[uid] as Node3D).position.x * side > 0.0)
		rank.sort_custom(func(a: String, b: String) -> bool:
			return (figures[a] as Node3D).position.x * side < (figures[b] as Node3D).position.x * side)
		var xs := rank.map(func(uid: String) -> float: return (figures[uid] as Node3D).position.x * side)
		var ws := rank.map(func(uid: String) -> float: return width_of(figures[uid]))
		var placed := spread(xs, ws, limit if side > 0.0 or left_limit < 0.0 else left_limit, front)
		var depths := rows(placed, ws)
		if depths.is_empty():
			depths = twins(rank.map(func(uid: String) -> String: return _figure_name(figures[uid])))
		for i in rank.size():
			var f: Node3D = figures[rank[i]]
			f.position.x = side * float(placed[i])
			if not depths.is_empty():
				f.position.z = float(depths[i])
				f.position.x *= minf(1.0, 1.0 - PERSPECTIVE * float(depths[i]))
			home[rank[i]] = f.transform
			if rings.has(rank[i]):
				(rings[rank[i]] as Node3D).position.x = f.position.x
				(rings[rank[i]] as Node3D).position.z = f.position.z
