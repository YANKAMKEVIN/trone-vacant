class_name ArmyEvents
extends RefCounted
## Événements de récit du siège (chapitre 14, dossier 11, sections 6.2 et 6.3), joués par
## [StoryDirector] sur l'état de la partie (drapeaux et équipe) :
##   {"evenement": "fin"}       écrit la fin une seule fois ([SiegeEnding.write_once]) ;
##   {"evenement": "front", "heros": "kame" | "sika", "compagnons": 2, "avec": ["bakary_allie"]}
##       le front divisé ([SplitFront.split]) ;
##   {"evenement": "rejonction"}  les fronts se rejoignent ([SplitFront.rejoin]) ;
##   {"evenement": "tombe"}     l'être cher quitte l'équipe (fin du prix fort seulement).
## Les écrans du conseil et de la bataille (« conseil », « bataille ») sont à [ArmyLayer].
## Logique pure : la scène sauvegarde à sa fin.

const EVENTS: Array[String] = ["fin", "front", "rejonction", "tombe"]


static func handles(event: String) -> bool:
	return event in EVENTS


## Applique [param step] à [param state] ; faux si rien n'a changé.
static func apply(state: GameState, event: String, step: Dictionary) -> bool:
	match event:
		"fin":
			return not SiegeEnding.write_once(state.flags, state.party.members.keys()).is_empty()
		"front":
			return SplitFront.split(state.party, state.flags, str(step.get("heros", "kame")),
				int(step.get("compagnons", 2)), step.get("avec", []))
		"rejonction":
			return SplitFront.rejoin(state.party, state.flags)
		"tombe":
			var who := str(state.flags.get("fin.etre_cher", ""))
			if who.is_empty() or who == PartyState.leader() or not state.party.has_member(who):
				return false
			state.party.active.erase(who)
			state.party.reserve.erase(who)
			state.party.members.erase(who)
			state.flags["mort.%s" % who] = true
			return true
	return false
