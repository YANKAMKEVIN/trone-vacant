class_name CrowdPace
extends RefCounted
## Rythme d'animation d'un habitant ([VillageLife]) : à chaque image de près, une sur deux puis une sur trois
## au loin, une sur six hors du champ de la caméra. Mesuré sur S24 le 23/12 : seize squelettes animés à
## chaque image prenaient la moitié du temps des scripts à la porte du village.

## [distance (m), une image sur N] ; au-delà de la dernière, le rythme de la dernière [D].
const PACES: Array = [[13.0, 1], [26.0, 2], [1000.0, 3]]
const UNSEEN: int = 6
## Sous cette distance (m), on ne se fie pas au champ de la caméra : un bras ou une ombre y entre vite.
const CLOSE: float = 6.0

var player: AnimationPlayer
var skeleton: Skeleton3D
var _wait: float = 0.0
var _count: int = 0


## Prend la main sur l'animation de [param model] ; [param shift] décale les habitants entre eux.
static func take(model: CharacterModel, shift: int) -> CrowdPace:
	var pace := CrowdPace.new()
	pace.player = model.player
	pace.skeleton = model.skeleton
	pace._count = shift
	if pace.player != null:
		pace.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if pace.skeleton != null:
		pace.skeleton.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL
	return pace


## Une image de jeu ; vrai si le corps a bougé (le temps des images sautées est rattrapé).
func step(delta: float, away: float, seen: bool) -> bool:
	_wait += delta
	_count += 1
	if _count % every(away, seen) != 0:
		return false
	if player != null:
		player.advance(_wait)
	if skeleton != null:
		skeleton.advance(_wait)
	_wait = 0.0
	return true


static func every(away: float, seen: bool) -> int:
	if away < CLOSE:
		return 1
	if not seen:
		return UNSEEN
	for pace: Array in PACES:
		if away < float(pace[0]):
			return int(pace[1])
	return int(PACES[-1][1])
