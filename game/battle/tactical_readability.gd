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
		"conduit":
			var cycle := b.tactics.conduit
			danger = cycle.phase == "charge"
			var target := b.find(cycle.target)
			intent = String(texts.charge).replace("{nom}", target.display_name) 				if danger and target != null else String(texts.get(cycle.phase, texts.pointe))
			if cycle.phase == "pointe" and not cycle.ally_acted:
				intent = String(texts.purge)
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


## Largeur laissée aux plaques : la colonne d'actions du défi de formation reste dégagée.
static func plate_width(b: Battle, width: float) -> float:
	if not b.tactics.active():
		return width
	return width - UiTokens.size("combat_action_largeur") - 2.0 * UiTokens.size("marge_ecran")


## Haut des plaques à l'entraînement : le défi de formation les remonte sous son bandeau.
static func plate_top(b: Battle, practice: bool, top: float) -> float:
	return UiTokens.size("pratique_formation_plaque_y") if practice and b.tactics.active() else top
