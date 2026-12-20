class_name SettingsScreen
extends Control
## Écran Réglages (bible UI/UX : son, texte, niveau graphique, vibrations, confort) ; chaque
## réglage s'applique tout de suite, sans bouton « Appliquer ». Ouvert depuis le menu du royaume
## (avec la section « Partie » : état de la sauvegarde, retour à l'écran titre) ou depuis
## l'écran titre (sans elle). Les textes viennent de `data/ui/reglages.json`.

signal back_requested
## Retour à l'écran titre demandé (la partie vient d'être sauvegardée).
signal title_requested

var in_game: bool = true
## Commandes par réglage (id → contrôle), pour les tests et le bot.
var controls: Dictionary = {}
var _rows: VBoxContainer
var tabs: Dictionary = {}
var pages: Dictionary = {}
var current_tab: String = "jeu"
var practice: PracticeScreen


static func create(from_game: bool = true) -> SettingsScreen:
	var s := SettingsScreen.new()
	s.name = "Reglages"
	s.in_game = from_game
	return s


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	var view := get_viewport_rect().size
	size = view
	var margin := UiTokens.size("marge_ecran")
	var width := minf(UiTokens.size("reglages_largeur"), view.x - margin * 4.0 - UiTokens.size("menu_bouton"))
	var frame := StonePanel.new()
	frame.name = "Cadre"
	var place := StonePanel.screen_rect(view, width)
	frame.position = place.position
	frame.size = place.size
	add_child(frame)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pad := UiTokens.size("marge_interne")
	column.offset_left = pad * 2.0
	column.offset_right = -pad * 2.0
	column.offset_top = pad
	column.offset_bottom = -pad
	column.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	frame.add_child(column)
	column.add_child(_header())
	var bar := HBoxContainer.new()
	column.add_child(bar)
	for id: String in PlayerSettings.data().get("onglets", {}):
		var button := UiStyle.button(str(PlayerSettings.data().onglets[id]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(select_tab.bind(id))
		bar.add_child(button)
		tabs[id] = button
	var scroll := ScrollContainer.new()
	scroll.name = "Defilement"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	column.add_child(scroll)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(root)
	for id: String in tabs:
		var page := VBoxContainer.new()
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.add_theme_constant_override("separation", int(UiTokens.size("espacement")))
		root.add_child(page)
		pages[id] = page
	_use_tab("affichage")
	_build()
	select_tab(current_tab)


func _header() -> Control:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(UiTokens.size("marge_interne")))
	var title := UiStyle.label(KingdomMenuModel.entry_name("reglages").to_upper(), "titre", "titre_ecran")
	title.add_theme_font_override("font", UiStyle.spaced_title_font(6))
	head.add_child(title)
	return head


func _build() -> void:
	var d := PlayerSettings.data()
	var sections: Dictionary = d.get("sections", {})
	var texts: Dictionary = d.get("textes", {})
	var values := Settings.values
	_rows.add_child(SettingsWidgets.section(sections.get("graphismes", "")))
	var tiers: Array = []
	var recommended := Graphics.recommended()
	# Libellés relus dans la langue en cours (Graphics garde les niveaux lus au démarrage).
	var labels: Dictionary = DataFile.load_dict(QualityTiers.TIERS_PATH).get("tiers", {})
	for id: String in Graphics.tiers.order:
		tiers.append({"id": id, "nom": str(labels.get(id, {}).get("label", id))})
	var help := "%s · %s" % [texts.get("graphismes_aide", ""), I18n.t("%s : %s") % [str(texts.get("recommande", "")),
		str(labels.get(recommended, {}).get("label", recommended))]]
	var graphics := SettingsWidgets.segments(tiers, Graphics.tier, func(id: String) -> void: Graphics.choose(id))
	controls["graphismes"] = graphics
	_rows.add_child(SettingsWidgets.row(str(texts.get("niveau", "")), help, graphics))
	_use_tab("son")
	_rows.add_child(SettingsWidgets.section(sections.get("son", "")))
	for v: Dictionary in d.get("volumes", []):
		var id: String = v.id
		var slider := SettingsWidgets.volume(float(values.volumes.get(id, 1.0)),
			func(x: float) -> void: Settings.set_volume(id, x))
		controls["volume:" + id] = slider
		_rows.add_child(SettingsWidgets.row(str(v.get("nom", id)), "", slider))
	_use_tab("jeu")
	_rows.add_child(SettingsWidgets.section(sections.get("texte", "")))
	var languages: Array = []
	for lang in I18n.languages():
		languages.append({"id": lang, "nom": I18n.language_name(lang)})
	var lang_spec: Dictionary = d.get("langue", {})
	var lang_choice := SettingsWidgets.segments(languages, I18n.language(),
		func(id: String) -> void: Settings.set_language.call_deferred(id))
	controls["langue"] = lang_choice
	_rows.add_child(SettingsWidgets.row(str(lang_spec.get("nom", "")), str(lang_spec.get("aide", "")), lang_choice))
	for group in ["vitesse_texte", "taille_texte"]:
		_use_tab("accessibilite" if group == "taille_texte" else "jeu")
		var spec: Dictionary = d.get(group, {})
		var current := values.text_speed if group == "vitesse_texte" else values.text_size
		var choice := SettingsWidgets.segments(spec.get("options", []), current,
			func(id: String) -> void: Settings.set_choice(group, id))
		controls[group] = choice
		_rows.add_child(SettingsWidgets.row(str(spec.get("nom", group)), "", choice))
	_use_tab("jeu")
	_rows.add_child(SettingsWidgets.section(sections.get("combat", "")))
	var level: Dictionary = d.get("difficulte", {})
	var level_choice := SettingsWidgets.segments(level.get("options", []), values.difficulty,
		func(id: String) -> void: Settings.set_choice("difficulte", id))
	controls["difficulte"] = level_choice
	_rows.add_child(SettingsWidgets.row(str(level.get("nom", "")), str(level.get("aide", "")), level_choice))
	var parry: Dictionary = d.get("defense", {})
	var parry_choice := SettingsWidgets.segments(parry.get("options", []), values.defense,
		func(id: String) -> void: Settings.set_choice("defense", id))
	controls["defense"] = parry_choice
	_rows.add_child(SettingsWidgets.row(str(parry.get("nom", "")), str(parry.get("aide", "")), parry_choice))
	_use_tab("accessibilite")
	_rows.add_child(SettingsWidgets.section(sections.get("confort", "")))
	var colors: Dictionary = d.get("daltonisme", {})
	var colors_choice := SettingsWidgets.segments(colors.get("options", []), values.colorblind,
		func(id: String) -> void: Settings.set_choice("daltonisme", id))
	controls["daltonisme"] = colors_choice
	_rows.add_child(SettingsWidgets.row(str(colors.get("nom", "")), str(colors.get("aide", "")), colors_choice))
	for sw: Dictionary in d.get("interrupteurs", []):
		var id: String = sw.id
		var toggle := SettingsWidgets.segments([{"id": "non", "nom": I18n.t("Non")}, {"id": "oui", "nom": I18n.t("Oui")}],
			"oui" if values.switch(id) else "non", func(pick: String) -> void: Settings.set_switch(id, pick == "oui"))
		controls[id] = toggle
		_rows.add_child(SettingsWidgets.row(str(sw.get("nom", id)), str(sw.get("aide", "")), toggle))
	_use_tab("jeu")
	var training := UiStyle.button(str(d.entrainement.bouton))
	training.pressed.connect(_practice)
	controls["entrainement"] = training
	_rows.add_child(SettingsWidgets.row(str(d.entrainement.nom), str(d.entrainement.aide), training))
	if in_game:
		_rows.add_child(SettingsWidgets.section(sections.get("partie", "")))
		var to_title := UiStyle.button(str(texts.get("retour_titre", "")), Vector2(0, UiTokens.size("cible_min")))
		to_title.name = "EcranTitre"
		to_title.pressed.connect(_to_title)
		controls["ecran_titre"] = to_title
		_rows.add_child(SettingsWidgets.row(str(texts.get("emplacement", "")),
			str(texts.get("retour_titre_aide", "")), to_title))


func _use_tab(id: String) -> void:
	_rows = pages[id]


func select_tab(id: String) -> void:
	if not pages.has(id):
		return
	current_tab = id
	for key: String in pages:
		(pages[key] as Control).visible = key == id
		(tabs[key] as Button).add_theme_stylebox_override("normal",
			UiStyle.selected() if key == id else UiStyle.panel())


func reveal(control: Control) -> void:
	for id: String in pages:
		if (pages[id] as Node).is_ancestor_of(control):
			select_tab(id)
			return


func _practice() -> void:
	if practice != null:
		return
	practice = PracticeScreen.new()
	practice.closed.connect(func() -> void: practice = null)
	add_child(practice)


func _to_title() -> void:
	Settings.vibrate("toucher")
	Saves.save_now()
	title_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if practice == null and not in_game and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and practice == null and not in_game:
		back_requested.emit()
