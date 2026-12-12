class_name TacticalReadability
extends RefCounted
## Explique l'état réel de la formation, sans ajouter de décision au moteur de combat.


static func refresh(b: Battle, c: Combatant, plate: EnemyPlate) -> void:
	var role := b.tactics.role(c)
	if role.is_empty():
		plate.show_tactic("", "", false)
		return
	var texts: Dictionary = b.tactics.data.textes
	var kind := String(role.type)
	var intent := ""
	var danger := b.tactics.prepared.has(c.uid)
	match kind:
		"gardien":
			for ally in b.side_of(c.side):
				if ally.has_effect("protege") and ally.effects.protege.get("source", "") == c.uid:
					intent = String(texts.protege).replace("{nom}", ally.display_name)
		"tireur":
			intent = String(texts.tir)
			var guard := b.guard_of(c.side)
			if c.has_effect("protege") and guard != null:
				intent = String(texts.couvert).replace("{nom}", guard.display_name)
		"meneur":
			intent = String(texts.salve).replace("{nombre}", str(b.tactics.contributors().size())) \
				if danger else String(texts.preparation)
	plate.show_tactic(String(texts.get(kind, "")), intent, danger)


static func summary(b: Battle, report: Dictionary) -> String:
	var text := String(b.tactics.data.textes.bilan)
	for key in ["interceptions", "salves", "interruptions"]:
		text = text.replace("{" + key + "}", str(int(report.get(key, 0))))
	return text
