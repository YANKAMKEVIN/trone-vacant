class_name BattleEventView
extends RefCounted
## Ce que le joueur voit d'un groupe d'événements du combat ([BattleScene]) : sons, coups, chiffres
## flottants, bandeaux, chutes, entrées et sorties du terrain. Découpé de la scène.


## Conséquences visibles de [param group] : coups, chiffres, chutes, effets, entrées.
static func show_group(scene: BattleScene, group: Array[Dictionary], animate_hits: bool = true) -> void:
	var wave := _hit_wave(scene, group)
	for e in group:
		BattleTips.maybe(scene, String(e.get("type", "")))
		var uid := String(e.get("uid", ""))
		var who := scene.battle.find(uid) if not uid.is_empty() else null
		if animate_hits or e["type"] != "degats":
			Audio.on_battle_event(e, who != null and who.is_ally())
		match String(e["type"]):
			"degats":
				var crit := bool(e.get("critique", false))
				if animate_hits:
					BattleHitStagger.play_hit(scene.stage, uid, crit, String(e.get("source", "")),
						float(wave.get(uid, 0.0)))
				if int(e["montant"]) > 0:
					scene.stage.shake(float(_feel("secousse").get("critique" if crit else "coup", 0.0)))
				var kind := "critique" if crit else ("faiblesse" if e.get("faiblesse", false) else "degats")
				scene.hud.float_text(uid, str(e["montant"]) if int(e["montant"]) > 0 else I18n.t("Bloqué"), kind)
				if scene.battle.find(uid).is_ally():
					UiStyle.vibrate("critique_recu" if crit else "coup_recu")
					if animate_hits and int(e["montant"]) > 0:
						BattleAllyBrace.play(scene.stage, scene.battle, uid, String(e.get("source", "")))
			"soin":
				scene.hud.float_text(uid, "+%d" % int(e["montant"]), "soin")
			"esquive", "parade", "parade_parfaite", "saut":
				DefenseTurn.show_defense(scene, String(e["type"]), uid, false)
			"tombe":
				scene.stage.play_fall(uid)
				if not scene.battle.find(uid).is_ally():
					var slow := _feel("ralenti_decisif")
					scene.stage.slow_motion(float(slow.get("echelle", 1.0)), float(slow.get("duree", 0.0)))
					_decisive_fall(scene, uid)
			"releve":
				scene.stage.play_rise(uid)
			"effet":
				scene.hud.float_text(uid, String(e["nom"]), "mot")
			"faiblesse":
				scene.hud.float_text(uid, I18n.t("Faiblesse !"), "faiblesse")
			"revele":
				if e.has("prochaine"):
					var turns := int(e.get("dans", 1))
					scene.hud.float_text(uid, I18n.t("Prépare : %s (%s)") % [e["prochaine"],
						I18n.t("son prochain tour") if turns <= 1 else I18n.t("dans %d tours") % turns], "mot")
			"reddition":
				scene.hud.float_text(uid, I18n.t("Se rend"), "mot")
			"renfort":
				scene.stage.set_present(uid, true)
				scene.hud.float_text(uid, I18n.t("Renfort !"), "mot")
			"avance":
				scene.hud.float_text(uid, I18n.t("Avance"), "mot")
			"avancee":
				scene.hud.banner(I18n.t("L'ÉQUIPE AVANCE · %d / %d") % [int(e["cases"]), int(e["sur"])], "TURQUOISE", 0.6)
			"desequilibre", "ouverture":
				scene.hud.float_text(uid, BattleMomentum.text(String(e["type"])), "faiblesse")
			"intervention", "appui_lie":
				scene.hud.banner(BattleMomentum.text("intervention" if e["type"] == "intervention"
					else "appui").replace("{nom}", String(e["nom"])), "TURQUOISE")
				scene.stage.flare(uid)
			"tactique_interrompue":
				scene.hud.float_text(uid, String(e["nom"]), "faiblesse")
			"phase":
				scene.hud.banner(String(e["nom"]).to_upper(), "BRAISE", 0.8)
				scene.stage.flare(uid)
			"premier":
				scene.hud.float_text(uid, I18n.t("Frappe le premier"), "mot")
			"protege_crue":
				scene.hud.float_text(uid, I18n.t("Remous"), "mot")
			"rafale":
				scene.hud.banner(String(e["nom"]).to_upper(), "TURQUOISE", 0.6)
				scene.hud.float_text(uid, I18n.t("Repoussé"), "mot")
			"feu_de_berger":
				scene.hud.banner(I18n.t("FEU DE BERGER · %d TOURS") % int(e["tours"]), "OR", 0.6)
			"lien_vital":
				scene.hud.float_text(uid, I18n.t("Lien vital"), "mot")
			"changement":
				scene.stage.set_present(String(e["sort"]), false)
				scene.stage.set_present(String(e["entre"]), true)
	ConduitVisual2D.sync(scene.stage, scene.battle)
	scene.hud.refresh()


static func _feel(key: String) -> Dictionary:
	return BattleSettings.presentation().get(key, {})


## Point 24 : le dernier ennemi qui tombe se voit d'en haut (plan « chute », plongée [D]).
static func _decisive_fall(scene: BattleScene, uid: String) -> void:
	if scene.director == null or scene.stage is BattleStage2D or scene.stage.figure(uid) == null:
		return
	for c in scene.battle.side_of(Combatant.ENEMY):
		if c.uid != uid and c.is_up():
			return
	scene.director.cam.aim("chute", scene.stage.figure(uid).position)


## Vague des coups reçus d'un même groupe ([BattleHitStagger]) : uid → délai.
static func _hit_wave(scene: BattleScene, group: Array[Dictionary]) -> Dictionary:
	var hit: Array = []
	var source := ""
	for e in group:
		if String(e.get("type", "")) == "degats" and not String(e.get("uid", "")) in hit:
			hit.append(String(e.get("uid", "")))
			source = String(e.get("source", source))
	var wave := BattleHitStagger.delays(scene.stage, source, hit)
	for e in group:
		if String(e.get("type", "")) == "tombe":
			wave.erase(String(e.get("uid", "")))  # qui tombe réagit tout de suite, avant sa chute
	return wave
