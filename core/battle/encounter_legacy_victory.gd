extends RefCounted
## Une ancienne victoire ambiguë n'est reprise que si le bestiaire prouve le combat précis.
## Aucun gain ni ancien drapeau n'est réécrit ; les scènes déjà terminées restent terminées.
static func restore(state: GameState, entry: Dictionary) -> bool:
 var legacy: Dictionary=entry.get("victoire_legacy",{})
 if legacy.is_empty():return false
 var flag:="combat."+str(entry.id)
 if state.flags.get(flag,false):return false
 if not state.flags.get(str(legacy.get("drapeau","")),false):return false
 if str(state.flags.get(str(legacy.get("issue","")),""))!="victoire":return false
 if not StoryScene.holds(str(legacy.get("si","")),state.flags):return false
 var fact: Dictionary=state.bestiary.fights.get(str(legacy.get("ennemi","")),{})
 if int(fact.get("vaincus",0))<=0:return false
 state.flags[flag]=true
 state.flags["issue."+str(entry.id)]="victoire"
 return true
