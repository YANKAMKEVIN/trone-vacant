class_name ForgeScreen
extends Control
## Écran de la forge (dossier des systèmes v0 : cinq rangs par arme, chaque province en forge un) :
## une fiche par arme de l'équipe ouverte par l'histoire, son rang, le bonus de ses techniques,
## le coût du rang suivant (minerai et Cauris) et FORGER. Une forge ne va pas au-delà de son rang
## ([member forge_rank]). Logique : [ForgeRules].

signal closed(result: String)

var state: GameState
var place_name: String = ""
var forge_rank: int = 1
var rules := ForgeRules.new()
var catalog := CraftCatalog.shared()
## Commandes, pour les tests et le bot : "membre:arme" → bouton FORGER.
var forge_buttons: Dictionary = {}
var leave_button: Button
var message: Label
var _list: VBoxContainer
var _cauris: Label


static func create(game_state: GameState, name_: String, rank: int) -> ForgeScreen:
	var s := ForgeScreen.new()
	s.name = "Forge"
	s.state = game_state
	s.place_name = name_
	s.forge_rank = clampi(rank, 1, CraftCatalog.shared().max_rank())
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
	var subtitle := place_name + " · " + catalog.text("rang", {"rang": forge_rank, "max": catalog.max_rank()})
	var head := CampWidgets.header("forge", catalog.text("forge_titre"), subtitle)
	column.add_child(head[0])
	_cauris = head[1]
	column.add_child(CampWidgets.rule())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.name = "Armes"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.6))
	scroll.add_child(_list)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 2.0))
	message = CampWidgets.message()
	message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(message)
	leave_button = CampWidgets.action(catalog.text("fermer"), "Partir", leave)
	foot.add_child(leave_button)
	column.add_child(foot)
	refresh()


func refresh() -> void:
	_cauris.text = catalog.text("cauris", {"n": CampWidgets.thousands(state.party.cauris)})
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	forge_buttons.clear()
	for entry in ForgeRules.weapons(state.party, state.flags):
		_list.add_child(_weapon_card(str(entry.membre), str(entry.arme)))


func _weapon_card(member: String, weapon: String) -> Control:
	var parts := CampWidgets.card("Arme_%s_%s" % [member, weapon])
	var row: HBoxContainer = parts[1]
	row.add_child(CampWidgets.engraved("combat", 64.0))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	var rank := rules.rank(state.party, member, weapon)
	var title := "%s · %s" % [TeamModel.weapon_name(weapon), TeamModel.name_of(member)]
	info.add_child(UiStyle.label(title, "bouton"))
	var status := catalog.text("rang", {"rang": rank, "max": catalog.max_rank()})
	if rank > 0:
		status += " · " + catalog.text("bonus", {"pct": roundi((catalog.power_mult(rank) - 1.0) * 100.0)})
	var line := UiStyle.label(status, "legende")
	line.add_theme_color_override("font_color", UiTokens.color("TURQUOISE") if rank > 0 else UiTokens.color("IVOIRE_DOUX"))
	info.add_child(line)
	var why := rules.reason(state.party, member, weapon, forge_rank)
	if why == "fini" or why == "forge":
		info.add_child(UiStyle.label(catalog.text("rang_fini" if why == "fini" else "rang_max"), "legende"))
	else:
		var cost := rules.next_cost(state.party, member, weapon)
		info.add_child(CampWidgets.cost_line(cost.demande, state.party, int(cost.cauris)))
	row.add_child(info)
	var b := CampWidgets.action(catalog.text("forger"), "Forger", forge.bind(member, weapon))
	CampWidgets.set_enabled(b, why.is_empty())
	row.add_child(b)
	forge_buttons["%s:%s" % [member, weapon]] = b
	return parts[0]


## FORGER le rang suivant de [param weapon] pour [param member].
func forge(member: String, weapon: String) -> void:
	var rank := rules.upgrade(state.party, member, weapon, forge_rank)
	if rank == 0:
		Audio.play_sound("ui_erreur")
		return
	Saves.save_now()
	Settings.vibrate("toucher")
	Audio.play_sound("ui_valider")
	message.text = catalog.text("forge", {"arme": TeamModel.weapon_name(weapon),
		"nom": TeamModel.name_of(member), "rang": rank})
	refresh()


func leave() -> void:
	Audio.play_sound("ui_annuler")
	closed.emit("")
