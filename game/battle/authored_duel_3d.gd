class_name AuthoredDuel3D
extends RefCounted
## Lecture de l'estoc : profil plus bas et contact bref, sans masquer le manche.


static func basic(d: BattleDirector, actor: String) -> bool:
	return d._motion_id == "frapper_lance" \
		and not AuthoredCombat3D.spec(d, actor, "estoc").is_empty()


static func plan(d: BattleDirector, value: Dictionary, actor: String) -> Dictionary:
	if not basic(d, actor):
		return value
	var result := value.duplicate(true)
	result.camera = "duel_lance"
	return result


static func contact(d: BattleDirector, actor: String, target: String) -> bool:
	if not basic(d, actor):
		return false
	d.fx.spawn("contact_lance", d._feet(target), Color("e6c58e"), d._height(target))
	return true


static func framing(stage: BattleStage, battle: Battle, value: Dictionary) -> Dictionary:
	if stage is BattleStage2D or battle.side_of(Combatant.ALLY).size() != 1 \
			or battle.side_of(Combatant.ENEMY).size() != 1 \
			or AuthoredCombat3D.body(stage.figure(battle.side_of(Combatant.ALLY)[0].uid)) == null:
		return value
	var result := value.duplicate(true)
	result.merge(value.get("duel_lance", {}), true)
	return result
