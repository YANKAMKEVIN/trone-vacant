class_name Locomotion
extends RefCounted
## Mélange repos / marche / course selon la vitesse au sol (`data/player/locomotion.json`).
## Logique pure : rend les poids des trois animations et fait avancer une phase de pas commune
## à la marche et à la course, réglée sur la distance réellement parcourue. Le pied posé avance
## donc exactement comme le corps : il ne glisse pas, à toutes les vitesses.
##
## Une foulée (`stride`) = un cycle complet (deux pas) : distance parcourue (m), durée de
## l'animation (s) et décalage (fraction du cycle) qui aligne la marche sur la course.

const PATH: String = "res://data/player/locomotion.json"
const GAITS: Array[String] = ["walk", "run"]

var clips: Dictionary = {"idle": "repos", "walk": "marche", "run": "course"}
var stride: Dictionary = {
	"walk": {"distance": 0.9, "duration": 1.0, "offset": 0.0},
	"run": {"distance": 1.6, "duration": 0.625, "offset": 0.0},
}
var move_start: float = 0.02
var move_full_of_walk: float = 0.35
var run_start_of_walk: float = 1.02
var run_full_of_run: float = 0.95
var data: Dictionary = {}


static func load_default() -> Locomotion:
	return Locomotion.from_data(DataFile.load_dict(PATH))


## Animations du héros [param hero] (`data/partie/heros.json`, « locomotion ») ; Kamé par défaut.
## Après son saut de sept ans ([CharacterAge]), celles de son corps adulte
## (« locomotion_adulte ») si elles existent, avec leur modèle ; sinon l'enfant.
static func load_hero(hero: String, flags: Dictionary = HeroNames.flags) -> Locomotion:
	return Locomotion.from_data(DataFile.load_dict(hero_path(hero, flags)))


## Fichier de locomotion du héros [param hero] à son âge du moment.
static func hero_path(hero: String, flags: Dictionary = HeroNames.flags) -> String:
	var settings := HeroSwitch.hero(hero)
	var child := str(settings.get("locomotion", PATH))
	var adult := str(settings.get("locomotion_adulte", ""))
	if adult.is_empty() or not CharacterAge.hero_is_adult(hero, flags) or not FileAccess.file_exists(adult):
		return child
	return adult if ResourceLoader.exists(str(DataFile.load_dict(adult).get("model", ""))) else child


static func from_data(source: Dictionary) -> Locomotion:
	var loco := Locomotion.new()
	loco.data = source
	if source.get("clips") is Dictionary:
		loco.clips.merge(source.clips, true)
	for gait in GAITS:
		var values: Variant = source.get("stride", {}).get(gait)
		if values is Dictionary:
			for key in ["distance", "duration", "offset"]:
				if values.has(key):
					loco.stride[gait][key] = float(values[key])
	var blend: Dictionary = source.get("blend", {})
	for key in ["move_start", "move_full_of_walk", "run_start_of_walk", "run_full_of_run"]:
		if blend.has(key):
			loco.set(key, float(blend[key]))
	return loco


## Vitesse naturelle d'une allure (m/s) : celle où l'animation joue à son rythme d'origine.
func natural_speed(gait: String) -> float:
	var s: Dictionary = stride[gait]
	return s.distance / s.duration if s.duration > 0.0 else 0.0


## Part du mouvement (0 = repos, 1 = en marche ou en course).
func move_amount(speed: float) -> float:
	return smooth(move_start, move_full_of_walk * natural_speed("walk"), speed)


## Part de la course dans le mouvement (0 = marche, 1 = course).
func run_amount(speed: float) -> float:
	return smooth(run_start_of_walk * natural_speed("walk"),
		run_full_of_run * natural_speed("run"), speed)


## Poids des trois animations ; leur somme vaut 1.
func weights(speed: float) -> Dictionary:
	var move := move_amount(speed)
	var run := run_amount(speed)
	return {"idle": 1.0 - move, "walk": move * (1.0 - run), "run": move * run}


## Distance d'un cycle à cette vitesse (mélange des deux foulées).
func cycle_distance(speed: float) -> float:
	return lerpf(stride.walk.distance, stride.run.distance, run_amount(speed))


## Phase suivante (0 à 1) : on avance d'autant de cycles que la distance parcourue en
## représente.
func advance_phase(phase: float, speed: float, delta: float) -> float:
	var distance := cycle_distance(speed)
	if distance <= 0.0:
		return phase
	return fposmod(phase + delta * speed / distance, 1.0)


## Temps (s) où lire l'animation d'une allure pour une phase commune.
func clip_time(gait: String, phase: float) -> float:
	var s: Dictionary = stride[gait]
	return fposmod(phase + s.offset, 1.0) * s.duration


## Courbe douce de 0 (en dessous de [param from]) à 1 (au-dessus de [param to]).
static func smooth(from: float, to: float, x: float) -> float:
	if to <= from:
		return 1.0 if x >= to else 0.0
	var t := clampf((x - from) / (to - from), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
