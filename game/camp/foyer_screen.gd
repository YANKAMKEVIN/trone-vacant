class_name FoyerScreen
extends Control
## Écran du foyer (dossier 01, « Climats et milieux » v1) : SE REPOSER (toute l'équipe soignée,
## la récolte revient, partie gardée), ATTENDRE (le moment suivant, en plein air comme dedans)
## FABRIQUER (recettes de `data/artisanat/artisanat.json`) et, une fois la Maîtrise ouverte,
## RÉPARTIR (les points de maîtrise de l'équipe reviennent, [Mastery]). PARTIR ferme ; [signal closed]
## dit s'il faut attendre (« attendre ») ou rien ("").
## Logique : [Hearth], [Crafting].

signal closed(result: String)

var state: GameState
var place_name: String = ""
## Moment affiché du lieu ("" = sans climat : pas d'ATTENDRE).
var moment: String = ""
var crafting := Crafting.new()
var catalog := CraftCatalog.shared()
## Commandes, pour les tests et le bot.
var rest_button: Button
var wait_button: Button
var reset_button: Button
var leave_button: Button
var recipe_buttons: Dictionary = {}
var message: Label
var _recipes: VBoxContainer
var _cauris: Label


static func create(game_state: GameState, name_: String, moment_: String) -> FoyerScreen:
	var s := FoyerScreen.new()
	s.name = "Foyer"
	s.state = game_state
	s.place_name = name_
	s.moment = moment_
	return s


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var view := get_viewport_rect().size
	size = view
	var veil := ColorRect.new()
	veil.color = UiTokens.color("VOILE_MENU")
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var panel := CampWidgets.frame(view)
	add_child(panel)
	var column := CampWidgets.body(panel)
	var head := CampWidgets.header("feu", catalog.text("foyer_titre"), place_name)
	column.add_child(head[0])
	_cauris = head[1]
	column.add_child(CampWidgets.rule())
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 3.0))
	column.add_child(body)
	body.add_child(_fire_column())
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.6
	right.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	right.add_child(SettingsWidgets.section(catalog.text("fabriquer")))
	_recipes = VBoxContainer.new()
	_recipes.name = "Recettes"
	_recipes.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.6))
	right.add_child(_recipes)
	body.add_child(right)
	refresh()


func _fire_column() -> Control:
	var left := VBoxContainer.new()
	left.name = "Feu"
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	rest_button = CampWidgets.action(catalog.text("reposer"), "SeReposer", rest)
	rest_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_child(rest_button)
	left.add_child(_help(catalog.text("reposer_aide")))
	var next := Hearth.next_moment(moment)
	if not next.is_empty():
		wait_button = CampWidgets.action(catalog.text("attendre"), "Attendre", wait)
		wait_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left.add_child(wait_button)
		left.add_child(_help(catalog.text("attendre_aide", {"moment": catalog.moment_text(next)})))
	if bool(state.flags.get(TeamScreen.MASTERY_FLAG, false)):
		reset_button = CampWidgets.action(catalog.text("repartir"), "Repartir", reset_mastery)
		reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left.add_child(reset_button)
		left.add_child(_help(catalog.text("repartir_aide")))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(spacer)
	message = CampWidgets.message()
	left.add_child(message)
	leave_button = CampWidgets.action(catalog.text("fermer"), "Partir", leave)
	leave_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_child(leave_button)
	return left


func _help(text: String) -> Label:
	var l := UiStyle.label(text, "legende")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## Remplit la liste des recettes (ce qu'on a, ce qu'il faut) et les Cauris.
func refresh() -> void:
	_cauris.text = catalog.text("cauris", {"n": CampWidgets.thousands(state.party.cauris)})
	for child in _recipes.get_children():
		_recipes.remove_child(child)
		child.queue_free()
	recipe_buttons.clear()
	if crafting.recipe_ids().is_empty():
		_recipes.add_child(_help(catalog.text("rien")))
	for id in crafting.recipe_ids():
		var gives: Dictionary = catalog.recipes[id].donne
		var made: String = gives.keys()[0]
		var parts := CampWidgets.card("Recette_" + id)
		var row: HBoxContainer = parts[1]
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		var title := UiStyle.label("%s  ×%d" % [BagModel.item(made).nom, state.party.count(made)], "bouton")
		info.add_child(title)
		info.add_child(CampWidgets.cost_line(catalog.recipes[id].demande, state.party))
		row.add_child(CampWidgets.engraved(str(BagModel.item(made).get("sorte", "soins")), 64.0))
		row.add_child(info)
		var b := CampWidgets.action(catalog.text("fabriquer"), "Fabriquer", make.bind(id))
		CampWidgets.set_enabled(b, crafting.reason(state.party, id).is_empty())
		row.add_child(b)
		recipe_buttons[id] = b
		_recipes.add_child(parts[0])


## SE REPOSER : PV pleins, récolte revenue, partie gardée.
func rest() -> void:
	Hearth.rest(state)
	Saves.save_now()
	Settings.vibrate("toucher")
	Audio.play_sound("ui_valider")
	message.text = catalog.text("repose")
	refresh()


## FABRIQUER [param recipe] (une fois).
func make(recipe: String) -> void:
	var why := crafting.reason(state.party, recipe)
	if not why.is_empty():
		Audio.play_sound("ui_erreur")
		message.text = _refusal(recipe, why)
		return
	crafting.make(state.party, recipe)
	Saves.save_now()
	Settings.vibrate("toucher")
	Audio.play_sound("ui_valider")
	var made: String = (catalog.recipes[recipe].donne as Dictionary).keys()[0]
	message.text = catalog.text("fabrique", {"nom": BagModel.item(made).nom})
	refresh()


func _refusal(recipe: String, why: String) -> String:
	if why == "sac_plein":
		return catalog.text("sac_plein")
	var names: Array[String] = []
	var lack := crafting.missing(state.party, recipe)
	for item: String in lack:
		names.append("%d %s" % [int(lack[item]), BagModel.item(item).nom])
	return catalog.text("manque", {"liste": ", ".join(names)})


## RÉPARTIR : les crans de maîtrise de toute l'équipe s'effacent, les points reviennent.
func reset_mastery() -> void:
	var back := Mastery.shared().reset(state.party)
	Saves.save_now()
	Audio.play_sound("ui_valider")
	message.text = catalog.text("reparti", {"n": back})


## ATTENDRE : le moment suivant (le lieu se refait sous la nouvelle lumière, [CampLayer]).
func wait() -> void:
	var next := Hearth.wait(state, moment)
	if next.is_empty():
		return
	Audio.play_sound("ui_valider")
	message.text = catalog.text("attendu", {"moment": catalog.moment_text(next)})
	closed.emit("attendre")


func leave() -> void:
	Audio.play_sound("ui_annuler")
	closed.emit("")
