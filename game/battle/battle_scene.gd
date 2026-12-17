class_name BattleScene
extends Node
## Un combat jouable : la logique ([Battle]), la scène 3D ([BattleStage]) et l'interface
## ([BattleHud]). La boucle : tour suivant → événements joués → décision du joueur (ou de l'IA
## pour les ennemis, et pour tous en [member autoplay]) → événements joués. À la fin, émet
## [signal finished] avec le bilan ([method Battle.results]).

signal finished(results: Dictionary)
## Un moment écrit d'avance se joue (`rencontres.json` → `script`) : le récit peut y placer
## une réplique.
signal scripted(id: String)

## Événements qui ouvrent un groupe (ceux qui suivent sont leurs conséquences).
const STARTERS: Array[String] = ["action", "objet", "tour", "fin", "paralyse", "scripte", "contre"]

var battle: Battle
var ai: BattleAI
var stage: BattleStage
var hud: BattleHud
## Mise en scène des actions ([BattleDirector]) : caméra, gestes, effets, sons ; l'esquive et la
## parade s'accrochent à son signal `impact_ahead` et à son `impact_gate`.
var director: BattleDirector
## L'IA joue aussi l'équipe (bot, tests, captures).
var autoplay: bool = false
## Vitesse et mouvements réduits du joueur (bouton ×1 / ×1,5 / ×2 du combat).
var settings: BattleSettings
## Arène d'essai (sol, lumière) ; false pour un combat sur place, dans la lumière du lieu.
var own_world: bool = true
## Facultatif : attendu à chaque moment écrit (`func(id) -> void`, peut contenir des await) ;
## le combat reprend ensuite. Le récit y joue sa réplique.
var script_pause: Callable
## Facultatif : l'équipe de la partie, qui gagne l'expérience du combat au chapitre
## [member chapter] ([PartyProgress]) ; le bilan reçoit `progression` (une ligne par compagnon).
var party: PartyState = null
## Exercices isolés : pas de bilan persistant, les tours alliés défendent si demandé.
var practice_mode: bool = false
## Drapeaux de la partie : si fournis, le premier combat explique comment se battre (`aide.combat`).
var teach_flags: Dictionary = {}
var teach: bool = false
var practice_defend: bool = false
## Objets prêtés par la rencontre ; le reste vient du sac de la partie ([BattleBag]).
var loaned: Dictionary = {}
var chapter: int = 0
## Esquive et parade (Réglages → Combat : normale, large, tres_large, auto ; [BattleDefense]).
var defense_mode: String = ""
## En jeu automatique : ce que le bot tente à chaque coup ennemi ("" = rien, comme l'équilibrage ;
## « parade » ou « esquive » : il touche pile à l'impact, pour éprouver l'écran et la contre).
var bot_defense: String = ""
## Difficulté imposée au lancement (`--difficulte=`, bots et captures) ; vide = celle des
## Réglages pour le joueur, « normale » en jeu automatique ([BattleDifficulty]).
static var forced_difficulty: String = ""
var defense_view: DefenseWindow
var attack_view: AttackWindow
var _attack: AttackTurn
var _defense: DefenseTurn
var _layer: CanvasLayer


## [param party_] : l'équipe de la partie (ses niveaux, et l'expérience gagnée), ou null.
static func create(encounter: String, seed_: int, opening: String = "normal",
		autoplay_: bool = false, speed: float = 1.0, party_: PartyState = null,
		chapter_: int = 0) -> BattleScene:
	var scene := BattleScene.new()
	scene.name = "Combat"
	scene.party = party_
	scene.chapter = chapter_
	var levels := PartyProgress.new().levels(party_) if party_ != null else {}
	var team: Array = PartyTeam.entries(party_, BattleCatalog.shared().encounters.get(encounter, {}))
	scene.battle = Battle.create(BattleCatalog.shared(), encounter, seed_, opening, {}, levels, team)
	scene.battle.momentum.configure()
	scene.loaned = scene.battle.items.duplicate()
	if party_ != null:
		scene.battle.items = BattleBag.merge(scene.loaned, party_, scene.battle.catalog)
		scene.battle.forge = forge_mults(party_)
		scene.battle.apply_mastery(Mastery.shared().team_effects(party_))
		BattleHealth.restore(scene.battle, party_)
	scene.ai = BattleAI.new(scene.battle, seed_ * 7919 + 1)
	scene.autoplay = autoplay_
	scene.stage = BattleStage.new()
	scene.settings = BattleSettings.load_from() if not autoplay_ else BattleSettings.new()
	scene.stage.speed = speed if autoplay_ else scene.settings.speed()
	scene.stage.reduced_motion = scene.settings.reduced_motion
	scene.defense_mode = Settings.values.defense if not autoplay_ else ""
	BattleDifficulty.apply(scene.battle, difficulty_for(autoplay_))
	scene._defense = DefenseTurn.new(scene, seed_)
	scene._attack = AttackTurn.new(scene)
	return scene


## Difficulté du prochain combat : celle du lancement, sinon celle des Réglages (joueur).
static func difficulty_for(autoplay_: bool) -> String:
	if not forced_difficulty.is_empty():
		return forced_difficulty
	return Settings.values.difficulty if not autoplay_ else BattleDifficulty.NORMAL


## Puissance des armes forgées de l'équipe : compagnon → {arme: multiplicateur}.
static func forge_mults(party_: PartyState) -> Dictionary:
	var out := {}
	var catalog := CraftCatalog.shared()
	var ranks := ForgeRules.team_ranks(party_)
	for id: String in ranks:
		var weapons := {}
		for weapon: String in ranks[id]:
			weapons[weapon] = catalog.power_mult(int(ranks[id][weapon]))
		out[id] = weapons
	return out


func _ready() -> void:
	stage.name = "Scene"
	add_child(stage)
	stage.build(battle, own_world)
	SkinLook.widen_fill_for_combat(stage.camera)
	director = BattleDirector.new(stage, battle)
	_layer = CanvasLayer.new()
	_layer.name = "Interface"
	add_child(_layer)
	hud = BattleHud.new()
	hud.name = "Hud"
	_layer.add_child(hud)
	hud.setup(battle, stage)
	defense_view = DefenseWindow.new()
	defense_view.name = "Defense"
	defense_view.left_handed = Settings.values.switch("gaucher")
	_layer.add_child(defense_view)
	var counter := hud.get_node_or_null("ATenir") as HoldCounter
	if counter != null:
		counter.cues = defense_view
	attack_view = AttackWindow.new()
	attack_view.left_handed = Settings.values.switch("gaucher")
	_layer.add_child(attack_view)
	if not autoplay:
		hud.add_speed_toggle(settings)
	hud.hide_actions()
	Audio.on_battle_start()
	tree_exiting.connect(Audio.set_battle_mix.bind(false))
	_run.call_deferred()


func _run() -> void:
	if not is_inside_tree():
		return
	if teach and not autoplay and not practice_mode and not teach_flags.get("aide.combat", false):
		teach_flags["aide.combat"] = true
		var primer := CombatPrimer.new()
		primer.name = "Primer"
		_layer.add_child(primer)
		await primer.closed
	await _play(battle.start())
	while battle.outcome.is_empty():
		await _play(battle.next_turn())
		if battle.current == null:
			continue
		hud.refresh()
		await _decide_and_act(battle.current)
		await _wait(0.15)
	hud.hide_actions()
	hud.refresh()
	Audio.on_battle_end(battle.outcome)
	match battle.outcome:
		"victoire":
			hud.banner(I18n.t("VICTOIRE"), "OR", 1.2)
			for c in battle.side_of(Combatant.ALLY):
				if c.is_up():
					stage.play_clip(c.uid, "victoire")
		"defaite":
			hud.banner(I18n.t("À TERRE") if battle.moments.training else I18n.t("DÉFAITE"), "BRAISE", 1.2)
	await _wait(1.6)
	var results := battle.results()
	if party != null:
		BattleHealth.settle(party, results)
		results["progression"] = PartyProgress.new().award(party, int(results["experience"]),
			chapter)
		results["sac_utilise"] = BattleBag.settle(party, loaned, battle.items, battle.catalog)
	if not autoplay and not practice_mode:
		await _show_results(results)
	finished.emit(results)


## Le bilan, fermé par un toucher (pas en jeu automatique : le bot et les tests enchaînent).
func _show_results(results: Dictionary) -> void:
	var enemies: Array = []
	for c in battle.side_of(Combatant.ENEMY, true):
		if not c.base_id in enemies:
			enemies.append(c.base_id)
	var panel := ResultsPanel.create(results, battle.catalog, enemies)
	hud.add_child(panel)
	await panel.closed
	panel.queue_free()


func _decide_and_act(c: Combatant) -> void:
	_approach(c)
	while battle.current == c:
		var action: BattleAction
		if c.is_ally() and practice_defend:
			action = BattleAction.make("defendre", c.uid)
		elif c.is_ally() and not autoplay:
			hud.ask(c)
			action = await hud.decided
		else:
			await _wait(0.35)
			action = ai.choose()
			if not c.is_ally() and await _defense.play(action):
				continue
		if c.is_ally() and await _attack.play(action):
			continue
		var events := battle.perform(action)
		if events[0]["type"] == "refus":
			hud.float_text(c.uid, String(events[0]["raison"]), "mot")
			if not c.is_ally() or autoplay:
				push_error("Décision de l'IA refusée : %s" % events[0]["raison"])
				battle.perform(BattleAction.make("defendre", c.uid))
			continue
		await _play(events)


## Au début de chaque tour, la caméra se rapproche de celui qui agit (lot A1) : derrière
## l'épaule d'un allié, ou sur l'ennemi qui va frapper, vu depuis l'équipe.
func _approach(c: Combatant) -> void:
	if stage.figure(c.uid) == null:
		return
	if c.is_ally():
		director.cam.turn_to(stage.turn_frame(c.uid, battle))
	else:
		var feet := stage.home_of(c.uid).origin
		director.cam.aim("cible", feet + Vector3.UP * float(stage.figure(c.uid).get_meta("taille", 1.6)) * 0.6)


## Joue [param events] dans l'ordre : chaque action avec son élan, puis ses conséquences.
func _play(events: Array[Dictionary]) -> void:
	var i := 0
	while i < events.size():
		var e := events[i]
		var group: Array[Dictionary] = []
		var j := i + 1
		while j < events.size() and not events[j]["type"] in STARTERS:
			group.append(events[j])
			j += 1
		match String(e["type"]):
			"debut":
				if e["ouverture"] == "avantage":
					hud.banner(I18n.t("AVANTAGE"), "TURQUOISE")
				elif e["ouverture"] == "embuscade":
					hud.banner(I18n.t("EMBUSCADE"), "BRAISE")
				_show(group)
			"action":
				if String(e["categorie"]) == "liee":
					hud.banner(String(e["nom"]).to_upper(), "TURQUOISE", 1.0)
				elif String(e["categorie"]) != "frapper":
					hud.banner(String(e["nom"]).to_upper(), "OR", 0.5)
				await director.play(e, group, _show.bind(group))
			"objet":
				hud.float_text(e["uid"], String(e["nom"]), "mot")
				_show(group)
			"contre":
				hud.banner(I18n.t("CONTRE-ATTAQUE"), "OR", 0.5)
				var riposte := e.duplicate()
				var striker := battle.find(String(e["uid"]))
				riposte["technique"] = "frapper_" + striker.weapon if striker != null else ""
				riposte["categorie"] = "frapper"
				await director.play(riposte, group, _show.bind(group))
			"scripte":
				hud.banner(String(e["nom"]).to_upper(), "TURQUOISE", 0.8)
				if not String(e["uid"]).is_empty():
					stage.flare(String(e["uid"]))
				scripted.emit(String(e["id"]))
				if script_pause.is_valid():
					await script_pause.call(String(e["id"]))
				# La réplique lue et refermée, le geste se joue à découvert (l'éclair d'Alma).
				var shown := StrayBolt2D.play(stage, String(e["id"]), battle.find(String(e["uid"])),
					battle.side_of(Combatant.ENEMY, true))
				if shown > 0.0:
					await _wait(shown)
				_show(group)
			"paralyse":
				hud.float_text(e["uid"], I18n.t("Paralysé"), "mot")
				_show(group)
				await _wait(0.5)
			_:
				_show([e] as Array[Dictionary] + group)
		hud.refresh()
		i = j
	if not events.is_empty():
		await _wait(0.2)


## Événements de [method Battle.perform] : [method _play] public (coup gardé, [DefenseTurn]).
func play_events(events: Array[Dictionary]) -> void:
	await _play(events)


## Fin du premier groupe (l'action et ses conséquences directes) de [param events].
func first_group_end(events: Array[Dictionary]) -> int:
	var j := 1
	while j < events.size() and not events[j]["type"] in STARTERS:
		j += 1
	return j


## À l'impact d'un coup gardé : ses conséquences directes.
func show_impact(events: Array[Dictionary], animate_hits: bool = true) -> void:
	if not events.is_empty() and events[0]["type"] != "refus":
		_show(events.slice(1, first_group_end(events)), animate_hits)


## Conséquences visibles d'une action : coups, chiffres, chutes, effets, entrées.
func _show(group: Array[Dictionary], animate_hits: bool = true) -> void:
	for e in group:
		var uid := String(e.get("uid", ""))
		var who := battle.find(uid) if not uid.is_empty() else null
		if animate_hits or e["type"] != "degats":
			Audio.on_battle_event(e, who != null and who.is_ally())
		match String(e["type"]):
			"degats":
				var crit := bool(e.get("critique", false))
				if animate_hits:
					stage.play_hit(uid, crit, String(e.get("source", "")))
				if int(e["montant"]) > 0:
					stage.shake(float(_feel("secousse").get("critique" if crit else "coup", 0.0)))
				var kind := "critique" if crit else ("faiblesse" if e.get("faiblesse", false) else "degats")
				hud.float_text(uid, str(e["montant"]) if int(e["montant"]) > 0 else I18n.t("Bloqué"), kind)
				if battle.find(uid).is_ally():
					UiStyle.vibrate("critique_recu" if crit else "coup_recu")
			"soin":
				hud.float_text(uid, "+%d" % int(e["montant"]), "soin")
			"esquive", "parade", "parade_parfaite", "saut":
				DefenseTurn.show_defense(self, String(e["type"]), uid, false)
			"tombe":
				stage.play_fall(uid)
				if not battle.find(uid).is_ally():
					var slow := _feel("ralenti_decisif")
					stage.slow_motion(float(slow.get("echelle", 1.0)), float(slow.get("duree", 0.0)))
			"releve":
				stage.play_rise(uid)
			"effet":
				hud.float_text(uid, String(e["nom"]), "mot")
			"faiblesse":
				hud.float_text(uid, I18n.t("Faiblesse !"), "faiblesse")
			"revele":
				if e.has("prochaine"):
					var turns := int(e.get("dans", 1))
					hud.float_text(uid, I18n.t("Prépare : %s (%s)") % [e["prochaine"],
						I18n.t("son prochain tour") if turns <= 1 else I18n.t("dans %d tours") % turns], "mot")
			"reddition":
				hud.float_text(uid, I18n.t("Se rend"), "mot")
			"renfort":
				stage.set_present(uid, true)
				hud.float_text(uid, I18n.t("Renfort !"), "mot")
			"avance":
				hud.float_text(uid, I18n.t("Avance"), "mot")
			"avancee":
				hud.banner(I18n.t("L'ÉQUIPE AVANCE · %d / %d") % [int(e["cases"]), int(e["sur"])], "TURQUOISE", 0.6)
			"desequilibre", "ouverture":
				hud.float_text(uid, BattleMomentum.text(String(e["type"])), "faiblesse")
			"intervention", "appui_lie":
				hud.banner(BattleMomentum.text("intervention" if e["type"] == "intervention"
					else "appui").replace("{nom}", String(e["nom"])), "TURQUOISE")
				stage.flare(uid)
			"tactique_interrompue":
				hud.float_text(uid, String(e["nom"]), "faiblesse")
			"phase":
				hud.banner(String(e["nom"]).to_upper(), "BRAISE", 0.8)
				stage.flare(uid)
			"premier":
				hud.float_text(uid, I18n.t("Frappe le premier"), "mot")
			"protege_crue":
				hud.float_text(uid, I18n.t("Remous"), "mot")
			"rafale":
				hud.banner(String(e["nom"]).to_upper(), "TURQUOISE", 0.6)
				hud.float_text(uid, I18n.t("Repoussé"), "mot")
			"feu_de_berger":
				hud.banner(I18n.t("FEU DE BERGER · %d TOURS") % int(e["tours"]), "OR", 0.6)
			"lien_vital":
				hud.float_text(uid, I18n.t("Lien vital"), "mot")
			"changement":
				stage.set_present(String(e["sort"]), false)
				stage.set_present(String(e["entre"]), true)
	ConduitVisual2D.sync(stage, battle)
	hud.refresh()


func _feel(key: String) -> Dictionary:
	return BattleSettings.presentation().get(key, {})


func _wait(seconds: float) -> void:
	await PartitionPlay.wait_span(stage, seconds / stage.speed)
