class_name TensionMix
extends RefCounted
## Tension sonore de la discrétion 2D (`data/audio/tension.json`) : logique pure, sans son.
## À chaque image, les gardes du lieu donnent une cible (0 à 1) : un garde pèse de 0 (loin) à 1
## (tout près, ou Kamé dans son regard) ; la couche suit le garde le plus pressant, monte vite
## ([member rise_s]) et retombe lentement ([member fall_s]). Le niveau se traduit en volume
## ([method volume_db]) pour la boucle `tension_discretion`, jouée par-dessus la musique du lieu.
## Un garde : {"at": Vector2 (m), "range": portée de vue (m), "sees": Kamé dans son regard,
## "hunting": il cherche Kamé après l'avoir perdu, "moving": il marche}.

const PATH: String = "res://data/audio/tension.json"

static var _data: Dictionary = {}

## Niveau lissé de la couche, de 0 (muette) à 1.
var level: float = 0.0
var params: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


static func create(settings: Dictionary = {}) -> TensionMix:
	var mix := TensionMix.new()
	mix.params = settings if not settings.is_empty() else data()
	return mix


## Poids d'un garde à [param distance] mètres de Kamé : 0 au-delà de `debut_x_vue` fois sa portée,
## 1 en deçà de `plein_x_vue` fois sa portée, adouci entre les deux (smoothstep).
func proximity(distance: float, sight: float) -> float:
	var far := sight * float(params.get("debut_x_vue", 2.2))
	var near := sight * float(params.get("plein_x_vue", 0.8))
	if far <= near:
		return 1.0 if distance <= near else 0.0
	return smoothstep(far, near, distance)


## Cible de tension (0 à 1) : le garde le plus pressant. [param hidden] : Kamé caché ou voilé.
func target(guards: Array, hero: Vector2, hidden: bool = false) -> float:
	var best := 0.0
	for g: Dictionary in guards:
		var w := proximity((g.at as Vector2).distance_to(hero), float(g.get("range", 6.0)))
		if bool(g.get("sees", false)):
			w = 1.0
		if bool(g.get("hunting", false)):
			w = maxf(w, float(params.get("plancher_recherche", 0.55)))
		best = maxf(best, w)
	if hidden:
		best *= float(params.get("cache_facteur", 0.7))
	return clampf(best, 0.0, 1.0)


## Avance le niveau de [param delta] secondes vers [param goal] (montée et descente linéaires) ;
## rend le niveau.
func step(delta: float, goal: float) -> float:
	var rise := 1.0 / maxf(0.05, float(params.get("montee_s", 1.6)))
	var fall := 1.0 / maxf(0.05, float(params.get("descente_s", 4.5)))
	if goal > level:
		level = minf(goal, level + rise * delta)
	else:
		level = maxf(goal, level - fall * delta)
	return level


## Vrai si la boucle doit jouer (niveau au-dessus du seuil de silence).
func audible() -> bool:
	return level > float(params.get("seuil_silence", 0.02))


## Décalage de volume (dB, ≤ 0) à ajouter au volume du catalogue pour le niveau [param at_level].
func volume_db(at_level: float = -1.0) -> float:
	var l := level if at_level < 0.0 else at_level
	return maxf(-60.0, linear_to_db(pow(clampf(l, 0.0, 1.0), float(params.get("courbe", 1.5)))))


## Garde [param g] qui marche assez près de Kamé pour qu'on l'entende ; rend 0 (rien) à 1 (tout près).
func footstep_closeness(g: Dictionary, hero: Vector2) -> float:
	if not bool(g.get("moving", false)):
		return 0.0
	var hear := float(params.get("pas_garde_m", 7.0))
	var d := (g.at as Vector2).distance_to(hero)
	return clampf(1.0 - d / hear, 0.0, 1.0) if hear > 0.0 else 0.0


## Gain (dB, ≤ 0) du pas d'un garde à la proximité [param closeness] (0 à 1).
func footstep_gain_db(closeness: float) -> float:
	return lerpf(float(params.get("pas_gain_db", -16.0)), 0.0, clampf(closeness, 0.0, 1.0))
