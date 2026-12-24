class_name RegionKits
extends RefCounted
## Pièces modelées des régions, une classe par région ([KitForest], [KitIron]…) : dossier, formes, collisions, portées. [KitWind] les
## pose et les anime toutes avec la même matière. Une région nouvelle ajoute sa classe à [constant ALL], rien d'autre.
##
## Constantes attendues : DIR, SHAPES, LIGHT, NO_SHADOW, LOOSE, FAR_REACH, MOVES (la pièce a des nœuds qui tournent ou flottent),
## LANDMARKS (repères dont les anneaux tournent encore de loin).

const ALL: Array[GDScript] = [preload("res://game/world/kit_forest.gd"), preload("res://game/world/kit_iron.gd"),
	preload("res://game/world/kit_river.gd"), preload("res://game/world/kit_slate.gd"), preload("res://game/world/kit_mist.gd"),
	preload("res://game/world/kit_peaks.gd"), preload("res://game/world/kit_spring.gd"),
	preload("res://game/world/kit_ford.gd"), preload("res://game/world/kit_capital.gd")]


## Classe qui connaît la pièce [param kind], ou null (pièce des Savanes, [KitWind]).
static func of(kind: String) -> GDScript:
	for kit in ALL:
		if kit.SHAPES.has(kind) or kind in kit.LOOSE:
			return kit
	return null


## Vrai si [param kind] se pose comme une bâtisse (et pas seulement en semis).
static func builds(kind: String) -> bool:
	var kit := of(kind)
	return kit != null and kit.SHAPES.has(kind)


## Vrai si [param kind] est dans la liste [param list] (LIGHT, NO_SHADOW) de sa région.
static func listed(kind: String, list: String) -> bool:
	var kit := of(kind)
	return kit != null and kind in kit.get_script_constant_map()[list]


## Portée [param table] (FAR_REACH, LANDMARKS) de la pièce, ou [param other].
static func reach(kind: String, table: String, other: float) -> float:
	var kit := of(kind)
	return float((kit.get_script_constant_map()[table] as Dictionary).get(kind, other)) if kit != null else other
