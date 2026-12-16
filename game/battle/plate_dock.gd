class_name PlateDock
extends RefCounted
## Plaques des ennemis : le fond (ce qu'on voit) posé juste au-dessus de la tête, sous la file des
## tours. Des voisins serrés reçoivent des plaques plus étroites (nom sur deux lignes) plutôt que
## de monter en escalier loin des corps ([PlateLayout] ne tranche que ce qui reste).

const GAP: float = 16.0
## Largeur la plus étroite d'une plaque [D].
const NARROW: float = 176.0
## Part de l'écran sous laquelle une plaque ne descend pas [D] : assez bas pour les petites bêtes.
const FLOOR: float = 0.72


static func place(stage: BattleStage, battle: Battle, plates: Dictionary, screen: Rect2,
		banner: Label) -> void:
	var ids: Array[String] = []
	var anchors: Array[Vector2] = []
	for uid: String in plates:
		if (plates[uid] as EnemyPlate).visible:
			ids.append(uid)
			anchors.append(stage.head_on_screen(uid, 0.25))
	var gap := maxf(UiTokens.size("combat_plaque_ecart"), GAP)
	var widths := widths_for(anchors, UiTokens.size("combat_plaque_largeur"), gap)
	var sizes: Array[Vector2] = []
	for k in ids.size():
		var plate: EnemyPlate = plates[ids[k]]
		plate.set_width(widths[k])
		sizes.append(plate.card_rect().size)
	var top := screen.position.y
	var width := preload("res://game/battle/tactical_readability.gd").plate_width(battle, screen.size.x)
	var rects := PlateLayout.arrange(anchors, sizes, Rect2(0, top, width, screen.size.y * FLOOR - top), gap)
	EnemyPlate.settle(plates, ids, rects, banner)


## Largeur de chaque plaque : celle de la bible, resserrée jusqu'à [constant NARROW] quand une
## tête voisine, à peu près à la même hauteur, est plus proche que cela. Calcul pur.
static func widths_for(anchors: Array[Vector2], full: float, gap: float) -> Array[float]:
	var out: Array[float] = []
	for i in anchors.size():
		var room := full
		for j in anchors.size():
			var d := (anchors[j] - anchors[i]).abs()
			if i != j and d.y < 120.0:
				room = minf(room, d.x - gap)
		out.append(clampf(room, NARROW, full))
	return out
