class_name TeamCard
extends PanelContainer
## Carte d'équipe, dans le bandeau en bas à gauche (lot A1, combat vu de près) : nom, posture
## en cours, barre de vie avec ses chiffres, barre d'Énergie, sur 128 px de haut. Celui qui agit est allumé en TURQUOISE ; sous 20 % de vie, la carte
## pulse doucement en BRAISE ; un tombé s'éteint.

var uid: String = ""
var _name: Label
var _detail: Label
var _hp: GaugeBar
var _hp_text: Label
var _energy: GaugeBar
var _energy_text: Label
var _effects: HBoxContainer
var _pulse: Tween


func _init(c: Combatant) -> void:
	uid = c.uid
	custom_minimum_size = Vector2(UiTokens.size("combat_carte_largeur"),
		UiTokens.size("combat_carte_hauteur"))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	_name = UiStyle.label(c.display_name.to_upper(), "bouton")
	_name.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	top.add_child(_name)
	_detail = UiStyle.label("", "legende")
	_detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_detail.custom_minimum_size.x = 40
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_detail)
	var hp_row := HBoxContainer.new()
	col.add_child(hp_row)
	_hp = GaugeBar.new("vie")
	_hp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hp_row.add_child(_hp)
	_hp_text = UiStyle.label("", "legende")
	_hp_text.custom_minimum_size.x = 104
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_row.add_child(_hp_text)
	var en_row := HBoxContainer.new()
	col.add_child(en_row)
	_energy = GaugeBar.new("ENERGIE")
	_energy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_energy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	en_row.add_child(_energy)
	_energy_text = UiStyle.label("", "legende")
	_energy_text.custom_minimum_size.x = 104
	_energy_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	en_row.add_child(_energy_text)
	_effects = EffectRow.new()
	col.add_child(_effects)
	refresh(c, false, false)


func refresh(c: Combatant, acting: bool, animate: bool = true) -> void:
	var catalog := BattleCatalog.shared()
	var posture := String((catalog.postures.get(c.posture, {}) as Dictionary).get("nom", ""))
	var weapon := TeamModel.weapon_name(c.weapon) if c.weapons.size() > 1 else ""
	_detail.text = " · ".join([posture, weapon].filter(func(s: String) -> bool: return s != ""))
	_hp.set_ratio(c.hp_ratio(), animate)
	_hp_text.text = "%d / %d" % [c.hp, c.max_hp]
	_energy.set_ratio(c.energy / 100.0, animate)
	_energy_text.text = I18n.t("%d ÉN.") % c.energy
	(_effects as EffectRow).show_effects(c)
	add_theme_stylebox_override("panel", UiStyle.card(acting))
	modulate = Color(1, 1, 1, 0.45) if not c.is_up() else Color.WHITE
	_set_pulse(c.is_up() and c.hp_ratio() < 0.2)


func _set_pulse(on: bool) -> void:
	if on == (_pulse != null):
		return
	if not on:
		_pulse.kill()
		_pulse = null
		self_modulate = Color.WHITE
		return
	_pulse = create_tween().set_loops()
	var half := UiTokens.duration("pulsation") / 2.0
	_pulse.tween_property(self, "self_modulate", UiTokens.color("BRAISE").lightened(0.4), half)
	_pulse.tween_property(self, "self_modulate", Color.WHITE, half)
