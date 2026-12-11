class_name BattleAction
extends RefCounted
## Une décision au tour d'un combattant. [member kind] :
##   technique     FRAPPER, technique, voie ou attaque liée ([member id] = technique)
##   posture       changer de posture ([member id] = posture), action rapide
##   arme          changer d'arme ([member id] = arme), action rapide
##   impregnation  changer d'imprégnation ([member id]), action normale
##   objet         utiliser un objet ([member id]), action rapide
##   defendre      dégâts reçus réduits jusqu'à son prochain tour, gagne de l'Énergie
##   changer       un remplaçant ([member targets][0]) prend sa place
##   fuir          quitter un combat ordinaire
##   avancer       toute l'équipe gagne une case vers la sortie (combat « Fuir », dossier 09)

var kind: String = ""
var actor: String = ""
var id: String = ""
var targets: Array[String] = []
## Jugements offensifs, un par impact ; vide = comportement neutre (anciens journaux).
var timing: String = ""


static func make(kind_: String, actor_: String, id_: String = "",
		targets_: Array[String] = []) -> BattleAction:
	var a := BattleAction.new()
	a.kind = kind_
	a.actor = actor_
	a.id = id_
	a.targets = targets_.duplicate()
	return a


func to_dict() -> Dictionary:
	var data := {"kind": kind, "actor": actor, "id": id, "targets": targets.duplicate()}
	if not timing.is_empty():
		data["timing"] = timing
	return data


static func from_dict(d: Dictionary) -> BattleAction:
	var targets_: Array[String] = []
	targets_.assign(d.get("targets", []))
	var action := make(String(d.get("kind", "")), String(d.get("actor", "")), String(d.get("id", "")),
		targets_)
	action.timing = str(d.get("timing", ""))
	return action
