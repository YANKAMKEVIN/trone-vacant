class_name BattleObjective
extends RefCounted
## Objectifs d'une rencontre autres que « vaincre tout le monde » (dossier 09, le Grand Fleuve) [D] :
## - **Fuir** (`fuir` : {cases, nom}) : l'équipe doit rejoindre une sortie (les pirogues). À son
##   tour, un allié peut AVANCER : toute l'équipe gagne une case ; ensuite, chacun des autres
##   alliés debout doit avoir joué avant qu'on avance encore (une case par tour de l'équipe). La
##   sortie atteinte, le combat est gagné, sans expérience (personne n'a été vaincu). Avec
##   `imperdable`, jamais de défaite : on ne revient jamais à la sauvegarde.
## - **La chaîne** (`victoire_si_tombent` : identifiants d'ennemis) : le combat est gagné quand
##   tous ces ennemis sont tombés (les deux treuils de la tour), même si d'autres tiennent encore.

var _ref: WeakRef
var _battle: Battle:
	get:
		return _ref.get_ref()
## Cases jusqu'à la sortie (0 = pas de fuite) et ce qu'on cherche (« Rejoindre les pirogues »).
var cases: int = 0
var label: String = ""
var progress: int = 0
## Vrai quand l'équipe a atteint la sortie.
var escaped: bool = false
## Alliés qui doivent encore jouer avant la prochaine avancée (uid).
var _waiting: Array[String] = []
## Ennemis (profils) dont la chute gagne le combat.
var chain: Array[String] = []


func _init(battle: Battle, data: Dictionary) -> void:
	_ref = weakref(battle)
	var flee: Dictionary = data.get("fuir", {})
	cases = int(flee.get("cases", 0))
	label = String(flee.get("nom", ""))
	for id: Variant in data.get("victoire_si_tombent", []):
		chain.append(String(id))


func is_escape() -> bool:
	return cases > 0


## Raison pour laquelle [param c] ne peut pas avancer maintenant, "" s'il le peut.
func advance_reason(c: Combatant) -> String:
	if not is_escape() or not c.is_ally():
		return I18n.t("Pas de sortie ici.")
	_waiting = _waiting.filter(func(uid: String) -> bool:
		var a := _battle.find(uid)
		return a != null and a.is_fighting())
	if not _waiting.is_empty():
		return I18n.t("Attendre que toute l'équipe ait joué.")
	return ""


## [param c] fait avancer l'équipe d'une case.
func advance(c: Combatant, events: Array[Dictionary]) -> void:
	progress = mini(cases, progress + 1)
	events.append({"type": "avancee", "uid": c.uid, "cases": progress, "sur": cases})
	_waiting.clear()
	for a in _battle.side_of(Combatant.ALLY):
		if a != c and a.is_fighting():
			_waiting.append(a.uid)
	escaped = progress >= cases


## Fin du tour de [param c] : il a joué depuis la dernière avancée.
func on_turn_end(c: Combatant) -> void:
	_waiting.erase(c.uid)


## Vrai si l'objectif propre à la rencontre est atteint (sortie, chaîne tombée).
func won() -> bool:
	if escaped:
		return true
	if chain.is_empty():
		return false
	for e in _battle.side_of(Combatant.ENEMY, true):
		if e.base_id in chain and e.is_up():
			return false
	return true
