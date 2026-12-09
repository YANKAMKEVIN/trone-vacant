class_name TitleModel
extends RefCounted
## Ce que propose l'écran titre (`data/ui/titre.json`), selon l'état de la partie, sans nœud :
## « Continuer » seulement s'il y a une partie lisible ; « Nouvelle partie » demande deux
## touchers quand elle effacerait une partie ; une partie illisible ou trop récente n'est jamais
## proposée à l'effacement (elle est protégée, comme dans [SaveSystem]).

const DATA_PATH: String = "res://data/ui/titre.json"

enum Slot { EMPTY, GAME, UNREADABLE, NEWER }

var slot: Slot = Slot.EMPTY
var can_continue: bool = false
## Résumé sous « Continuer » : « Palais d'Ekondo · 0 h 18 ».
var summary: String = ""
## Vrai si « Nouvelle partie » efface une partie : premier toucher = avertissement.
var new_game_needs_confirm: bool = false
## Vrai si « Nouvelle partie » est possible (faux quand la partie est protégée).
var can_start_new: bool = true
var notice: String = ""

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA_PATH)
	return _data


static func text(key: String) -> String:
	return str(data().get("textes", {}).get(key, ""))


## [param open_status] : lecture de l'emplacement (OK, ERR_FILE_NOT_FOUND, ERR_FILE_CORRUPT,
## ERR_INVALID_DATA pour une partie plus récente que le jeu…).
static func build(open_status: Error, state: GameState, place_name: String) -> TitleModel:
	var m := TitleModel.new()
	match open_status:
		OK:
			m.slot = Slot.GAME
		ERR_FILE_NOT_FOUND:
			m.slot = Slot.EMPTY
		ERR_INVALID_DATA:
			m.slot = Slot.NEWER
		_:
			m.slot = Slot.UNREADABLE
	m.can_continue = m.slot == Slot.GAME
	m.new_game_needs_confirm = m.slot == Slot.GAME
	m.can_start_new = m.slot == Slot.GAME or m.slot == Slot.EMPTY
	if m.can_continue:
		m.summary = text("resume").replace("{lieu}", place_name) \
			.replace("{temps}", KingdomMenuModel.play_time_text(state.play_time))
	elif m.slot == Slot.EMPTY:
		m.summary = text("premiere_partie")
	elif m.slot == Slot.NEWER:
		m.notice = text("partie_recente")
	else:
		m.notice = text("partie_illisible")
	return m


## Garde-fou des deux touchers : le premier arme (à [param now_s]), le second, dans le délai
## [param window_s], confirme. Rend vrai quand la nouvelle partie doit commencer.
class Confirm:
	var armed_at: float = -1.0
	var window_s: float = 3.0

	func touch(now_s: float, needs_confirm: bool) -> bool:
		if not needs_confirm:
			return true
		if armed_at >= 0.0 and now_s - armed_at <= window_s:
			armed_at = -1.0
			return true
		armed_at = now_s
		return false

	func is_armed(now_s: float) -> bool:
		return armed_at >= 0.0 and now_s - armed_at <= window_s
