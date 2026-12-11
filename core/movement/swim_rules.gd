class_name SwimRules
extends RefCounted
## La nage (exploration, lot 7), logique pure : où l'eau d'un lieu se nage, à quelle hauteur
## flotte le corps, à quelle vitesse il avance, et quand il sort de l'eau. Réglages
## `data/player/nage.json` ; eaux : zones de surface « eau » d'un lieu (`zones`, dessus à `y`).

const PATH: String = "res://data/player/nage.json"

static var _shared: SwimRules

var data: Dictionary = {}
## Eaux du lieu : [{centre: Vector2, demi: Vector2 (demi-tailles), y: surface}].
var waters: Array[Dictionary] = []


static func load_default() -> SwimRules:
	return SwimRules.from_data(DataFile.load_dict(PATH))


## Réglages partagés (lus une fois), sans eaux : pour les modèles.
static func load_shared() -> SwimRules:
	if _shared == null:
		_shared = load_default()
	return _shared


static func from_data(source: Dictionary) -> SwimRules:
	var rules := SwimRules.new()
	rules.data = source
	return rules


## Retient les eaux parmi les zones [param zones] d'un lieu (surface « eau »). [param ground]
## (x, z) → relief : celui des lieux en plein air, où la dalle est posée sur le sol sous son centre.
func set_zones(zones: Array, ground: Callable = Callable()) -> void:
	waters.clear()
	for zone: Dictionary in zones:
		if str(zone.get("surface", "")) != "eau":
			continue
		var size: Array = zone.get("taille", [0.0, 0.0])
		var at: Array = zone.get("centre", [0.0, 0.0])
		var height := float(zone.get("hauteur", 0.06))
		var top := float(zone.get("y", height))
		if ground.is_valid():  # la dalle est posée sur le relief sous son centre (TrailBuilder.settle)
			top += float(ground.call(float(at[0]), float(at[1])))
		waters.append({"centre": Vector2(float(at[0]), float(at[1])),
			"demi": Vector2(float(size[0]), float(size[1])) / 2.0, "y": top})


## Vrai si le lieu a de l'eau.
func has_water() -> bool:
	return not waters.is_empty()


## Hauteur de la surface de l'eau en [param at] (x, z), NAN hors de l'eau.
func surface_at(at: Vector2) -> float:
	var top := NAN
	for w: Dictionary in waters:
		var off: Vector2 = (at - (w.centre as Vector2)).abs()
		var half: Vector2 = w.demi
		if off.x <= half.x and off.y <= half.y and (is_nan(top) or float(w.y) > top):
			top = float(w.y)
	return top


## Vrai si l'on nage au-dessus d'un sol à [param floor_y] sous une surface à [param surface].
func swims(floor_y: float, surface: float) -> bool:
	return not is_nan(surface) and surface - floor_y >= float(data.get("profondeur_min", 0.9))


## Hauteur des pieds d'un corps qui nage sous la surface [param surface].
func body_y(surface: float) -> float:
	return surface - float(data.get("enfoncement", 0.58))


## Plongée du modèle sous le corps physique (m, visuelle) : [param stroke] 0 sur place (le clip
## tient le corps debout), 1 en nageant : la nuque reste à fleur d'eau.
func sink(stroke: float) -> float:
	return lerpf(float(data.get("plongee_sur_place_m", 0.42)), float(data.get("plongee_nage_m", 0.0)),
		clampf(stroke, 0.0, 1.0))


## Vitesse de nage (m/s) pour une poussée [param push] (0 → 1), [param fast] : course tenue.
func speed(push: float, fast: bool) -> float:
	var top := float(data.get("vitesse_rapide_m_s" if fast else "vitesse_m_s", 1.3))
	return top * clampf(push, 0.0, 1.0)


## Vrai si, contre la berge, le sol devant ([param ahead_floor]) est assez bas pour en sortir.
func can_climb_out(ahead_floor: float, surface: float) -> bool:
	return not swims(ahead_floor, surface) \
		and ahead_floor - surface <= float(data.get("sortie_max_m", 0.9))


## Rythme du clip de nage pour une vitesse [param v] (m/s).
func clip_rate(v: float) -> float:
	var natural := maxf(0.1, float(data.get("vitesse_clip_m_s", 0.9)))
	return clampf(v / natural, float(data.get("rythme_min", 0.7)), float(data.get("rythme_max", 1.8)))
