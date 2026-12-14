class_name BattleTargetPreview
extends RefCounted
## L'aperçu distingue la cible choisie de celui qui prend réellement le coup.


static func show(menu: BattleMenu, actor: Combatant, technique: String, uid: String,
		plates: Dictionary) -> void:
	var preview := menu.preview(actor, technique, uid)
	(plates[uid] as EnemyPlate).show_preview(float(preview.loss), String(preview.words))
	var receiver := String(preview.get("receiver", ""))
	if plates.has(receiver):
		(plates[receiver] as EnemyPlate).show_preview(float(preview.redirect_loss),
			I18n.t("Intercepte"))
