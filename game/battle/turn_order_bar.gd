class_name TurnOrderBar
extends BoxContainer
## Ordre des tours, en haut au centre (bible UI/UX) : les médaillons des prochains à agir, de
## gauche à droite ; celui qui agit est plus grand et cerclé de TURQUOISE ; les ennemis sont des
## médaillons BRAISE, les alliés LAITON. Le joueur voit tout de suite qui le Ralenti a repoussé.
## Chaque médaillon porte le portrait du combattant (`portrait` dans combattants.json), rogné en
## disque dans le creux du médaillon, teinté de braise pour un ennemi ; sans portrait, l'initiale.

const MASK: Shader = preload("res://game/ui/menu/disc_mask.gdshader")
## Teinte des portraits ennemis : braise, éclaircie (les portraits ennemis sont peints sombres).
const ENEMY_TINT: Color = Color(1.25, 1.06, 1.0)
## Assombrissement du bord du disque, plus léger que dans les menus : le médaillon est petit.
const VIGNETTE: float = 0.15
## Diamètre du portrait (part du côté) quand la piste n'en donne pas : médaillon plat de la bible.
const DEFAULT_DISC: float = 0.86

static var _mask_material: ShaderMaterial

## Opacité au repos : [BattleHudPhase] la baisse pendant une action, et un nouvel ordre des tours la respecte.
var rest_alpha: float = 1.0
var airy: bool = false
var _shown: Array[String] = []
var _current: String = "-"


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", int(UiTokens.size("espacement")))
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Montre [param order] (identifiants) ; [param current] est en tête et agrandi.
func show_order(battle: Battle, order: Array[String], current: String) -> void:
	if order == _shown and current == _current:
		return
	_shown = order.duplicate()
	_current = current
	for child in get_children():
		child.queue_free()
	for i in order.size():
		var c := battle.find(order[i])
		add_child(_medallion(c, i == 0 and order[i] == current))
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", rest_alpha, UiTokens.duration("micro_max"))
	queue_redraw()


## Palais : un rail de laiton à veines turquoise relie les médaillons (dessiné sous eux).
func _draw() -> void:
	if airy or not UiStyle.palace() or get_child_count() == 0:
		return
	var h := 40.0
	draw_style_box(UiPalace.box("rail"), Rect2(-48, (size.y - h) / 2.0, size.x + 96, h))


## Initiales d'un combattant (« Kamé » → « K », « Garde d'Essomba B » → « GB »).
static func initials(c: Combatant) -> String:
	var words := c.display_name.split(" ", false)
	var out := words[0].left(1)
	if words.size() > 1 and words[-1].length() == 1:
		out += words[-1]
	return out.to_upper()


## Portrait de [param c], ou null s'il n'en a pas (ou si l'image manque).
static func portrait_texture(c: Combatant, age_3d: bool = false) -> Texture2D:
	if age_3d and c.is_ally() and c.base_id == "kame" and CharacterAge.is_adult("kame"):
		return load("res://data/ui/portraits/kame_adulte.tres") as Texture2D
	if c.portrait.is_empty() or not ResourceLoader.exists(c.portrait):
		return null
	return load(c.portrait) as Texture2D


## Diamètre du portrait dans un médaillon de côté [param side], selon la piste en jeu.
static func disc_diameter(side: float) -> float:
	return side * float(UiSkin.spec(UiStyle.skin).get("portrait_disque", DEFAULT_DISC))


func _portrait(tex: Texture2D, side: float, ally: bool) -> TextureRect:
	if _mask_material == null:
		_mask_material = ShaderMaterial.new()
		_mask_material.shader = MASK
		_mask_material.set_shader_parameter("vignette", VIGNETTE)
	var r := TextureRect.new()
	r.name = "Portrait"
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.custom_minimum_size = Vector2.ONE * disc_diameter(side)
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = _mask_material
	if not ally:
		r.modulate = ENEMY_TINT
	return r


func _medallion(c: Combatant, acting: bool) -> Control:
	var side := UiTokens.size("combat_medaillon_actif" if acting else "combat_medaillon")
	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(side, side)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", UiStyle.medallion(side,
		"choisi" if acting else ("normal" if c.is_ally() else "ennemi")))
	var tex := portrait_texture(c, airy)
	if tex != null:
		box.add_child(_portrait(tex, side, c.is_ally()))
	else:
		var l := UiStyle.label(initials(c), "titre", "titre_ecran" if acting else "locuteur")
		l.name = "Initiale"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if not c.is_ally():
			l.add_theme_color_override("font_color", UiTokens.color("IVOIRE"))
		box.add_child(l)
	if airy:
		box.add_theme_stylebox_override("panel", CombatUi.airy_panel(acting))
		var portrait := box.get_node_or_null("Portrait") as TextureRect
		if portrait != null:
			portrait.material = CombatUi.portrait_material(portrait.texture)
			portrait.custom_minimum_size = Vector2.ONE * (side - UiTokens.size("espacement"))
	box.tooltip_text = c.display_name
	box.set_meta("uid", c.uid)
	if acting and UiStyle.palace() and not airy:
		_breathe(box, side)
	return box


## L'anneau turquoise de celui qui agit respire doucement (palais).
func _breathe(box: Control, side: float) -> void:
	box.pivot_offset = Vector2(side, side) / 2.0
	var half := UiTokens.duration("pulsation") / 2.0
	var t := box.create_tween().set_loops()
	t.tween_property(box, "scale", Vector2.ONE * 1.06, half).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(box, "self_modulate", Color(1.25, 1.25, 1.25), half)
	t.tween_property(box, "scale", Vector2.ONE, half).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(box, "self_modulate", Color.WHITE, half)
