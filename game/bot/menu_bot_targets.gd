class_name MenuBotTargets
extends RefCounted
## Ce que le bot des menus sait viser, attendre et vérifier (noms de `data/bot/menus.json`).
##   cibles   : titre:<carte>, menu:bouton, menu:retour, menu:<entrée>, reglages:<réglage>:<option>,
##              reglages:ecran_titre, cinematique:ecran (un toucher montre PASSER), cinematique:passer
##   états    : titre, cinematique, cinematique_passer, lieu, menu, ecran
##   contrôles: titre:sans_continuer, titre:avec_continuer, monde_fige, monde_relance,
##              aucun_ecran, graphismes:<niveau>, choix:<groupe>:<id>, interrupteur:<id>:<oui|non>,
##              partie_sauvee, reglages_gardes


## Contrôle visé par [param target], ou null s'il n'est pas (encore) à l'écran.
static func find(boot: Boot, target: String) -> Control:
	var parts := target.split(":")
	match parts[0]:
		"titre":
			if boot.title == null or boot.title.settings != null:
				return null
			return boot.title.cards.get(parts[1]) as Control
		"menu":
			var layer := boot.menu_layer
			if layer == null:
				return null
			if parts[1] == "bouton":
				return layer.button if layer.button.visible else null
			if layer.menu == null or layer.menu.busy:
				return null
			if parts[1] == "retour":
				return layer.menu.back
			return layer.menu.medallions.get(parts[1]) as Control
		"cinematique":
			var reel := boot.cinematic
			if reel == null or not reel.is_inside_tree():
				return null
			if parts[1] == "passer":
				return reel.skip_button if reel.skip_button.visible else null
			return reel
		"reglages":
			var screen := settings_screen(boot)
			if screen == null:
				return null
			var control: Control = screen.controls.get(parts[1])
			if control != null:
				screen.reveal(control)
			if control != null and parts.size() > 2:
				return control.get_node_or_null("Choix_" + parts[2]) as Control
			return control
		"equipe":
			var team := current_screen(boot) as TeamScreen
			return team.cards.get(parts[1]) as Control if team != null else null
		"sac":
			var bag := current_screen(boot) as BagScreen
			if bag == null:
				return null
			match parts[1]:
				"onglet":
					return bag.tabs.get_node_or_null("Choix_" + parts[2]) as Control
				"objet":
					return bag.rows.get(parts[2]) as Control
				"jeter":
					return bag.detail.discard_button
	return null


static func current_screen(boot: Boot) -> Control:
	if boot.menu_layer != null and boot.menu_layer.menu != null and not boot.menu_layer.menu.busy:
		return boot.menu_layer.menu.screen
	return null


## Fait défiler les Réglages jusqu'à [param control] (comme le pouce le ferait).
static func reveal(control: Control) -> void:
	var node := control.get_parent()
	while node != null:
		if node is ScrollContainer:
			(node as ScrollContainer).ensure_control_visible(control)
			return
		node = node.get_parent()


static func settings_screen(boot: Boot) -> SettingsScreen:
	return current_screen(boot) as SettingsScreen


static func reached(boot: Boot, state: String) -> bool:
	var menu: KingdomMenu = boot.menu_layer.menu if boot.menu_layer != null else null
	match state:
		"titre":
			return boot.title != null and boot.title.is_inside_tree() and boot.title.is_shown()
		"cinematique":
			return boot.cinematic != null and boot.cinematic.is_inside_tree()
		"cinematique_passer":
			return boot.cinematic != null and boot.cinematic.skip_button.visible
		"lieu":
			return boot.place != null and boot.place.is_inside_tree() and boot.title == null \
				and menu == null and not boot.get_tree().paused
		"menu":
			return menu != null and menu.shown and not menu.busy and menu.screen == null
		"ecran":
			return menu != null and not menu.busy and menu.screen != null
	return true


## Problème trouvé par le contrôle [param rule], ou "" si tout va bien.
static func check(boot: Boot, rule: String) -> String:
	var parts := rule.split(":")
	match parts[0]:
		"titre":
			var has := boot.title != null and boot.title.cards.has("continuer")
			if has != (parts[1] == "avec_continuer"):
				return "écran titre : Continuer %s" % ("absent" if not has else "présent")
		"monde_fige":
			if not boot.get_tree().paused:
				return "le monde n'est pas figé sous le menu"
		"monde_relance":
			if boot.get_tree().paused:
				return "le monde reste figé après le menu"
		"aucun_ecran":
			if boot.menu_layer.menu == null or boot.menu_layer.menu.screen != null:
				return "une entrée fermée a ouvert un écran"
		"graphismes":
			if Graphics.tier != parts[1] or Settings.values.graphics_tier != parts[1]:
				return "graphismes %s / gardé %s ≠ %s" % [Graphics.tier, Settings.values.graphics_tier, parts[1]]
		"choix":
			var current := Settings.values.text_speed if parts[1] == "vitesse_texte" else Settings.values.text_size
			if current != parts[2]:
				return "%s = %s ≠ %s" % [parts[1], current, parts[2]]
		"interrupteur":
			if Settings.values.switch(parts[1]) != (parts[2] == "oui"):
				return "%s n'a pas changé" % parts[1]
		"partie_sauvee":
			if not Saves.has_game():
				return "aucune partie sauvegardée avant l'écran titre"
		"equipe_refus":
			var team := current_screen(boot) as TeamScreen
			if team == null or team.hint.text != TeamModel.text("chef") or not Saves.state.party.active.has("kame"):
				return "Équipe : le refus de mettre Kamé en réserve n'est pas montré"
		"sac":
			var on_disk := GameState.from_dict(Saves.system.read()).party.count(parts[1])
			if Saves.state.party.count(parts[1]) != int(parts[2]) or on_disk != int(parts[2]):
				return "sac : %s = %d (disque %d) ≠ %s" % [parts[1], Saves.state.party.count(parts[1]), on_disk, parts[2]]
		"reglages_gardes":
			var reread := PlayerSettings.from_dict(SaveSystem.new(Settings._file.path).read())
			if reread.graphics_tier != "bas" or not reread.switch("mouvements_reduits"):
				return "réglages relus du disque : %s" % reread.to_dict()
	return ""
