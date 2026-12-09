extends GutTest
## File des tours : le médaillon porte le portrait du combattant (rogné en disque, teinté de braise
## pour un ennemi) ; sans portrait, ou si l'image manque, l'initiale revient.

const KAME := "res://assets/ui/portraits/kame.webp"

var _skin: String


func before_each() -> void:
	_skin = UiStyle.skin


func after_each() -> void:
	UiStyle.skin = _skin


func _fighter(nom: String, side: int, portrait: String = "") -> Combatant:
	var profile := {"nom": nom, "stats": {"pv": 100, "vitesse": 20}}
	if not portrait.is_empty():
		profile["portrait"] = portrait
	return Combatant.from_profile("test", profile, side, 0)


func _medallion(c: Combatant, acting := false) -> Control:
	var bar: TurnOrderBar = autofree(TurnOrderBar.new())
	var m: Control = autofree(bar._medallion(c, acting))
	return m


func test_profile_portrait_reaches_the_combatant() -> void:
	assert_eq(_fighter("Kamé", Combatant.ALLY, KAME).portrait, KAME)
	assert_eq(_fighter("Garde", Combatant.ENEMY).portrait, "")


func test_medallion_shows_the_portrait_when_there_is_one() -> void:
	var m := _medallion(_fighter("Kamé", Combatant.ALLY, KAME), true)
	var p := m.get_node_or_null("Portrait") as TextureRect
	assert_not_null(p, "portrait posé")
	assert_null(m.get_node_or_null("Initiale"), "plus d'initiale")
	assert_eq(p.texture.resource_path, KAME)
	assert_true(p.material is ShaderMaterial, "rogné en disque")
	assert_eq(p.modulate, Color.WHITE, "allié : pas de teinte")


func test_portrait_sits_inside_the_medallion_hollow() -> void:
	UiStyle.skin = "palais"
	var side := UiTokens.size("combat_medaillon")
	var p := _medallion(_fighter("Kamé", Combatant.ALLY, KAME)).get_node("Portrait") as TextureRect
	assert_lt(p.custom_minimum_size.x, side * 0.7, "dans le creux, sous l'anneau peint")
	assert_gt(p.custom_minimum_size.x, side * 0.5, "assez grand pour se lire")


func test_enemy_portrait_is_tinted_ember() -> void:
	var p := _medallion(_fighter("Garde", Combatant.ENEMY, KAME)).get_node("Portrait") as TextureRect
	assert_eq(p.modulate, TurnOrderBar.ENEMY_TINT)


func test_initial_comes_back_without_portrait() -> void:
	var m := _medallion(_fighter("Garde d'Essomba B", Combatant.ENEMY))
	assert_null(m.get_node_or_null("Portrait"))
	var l := m.get_node_or_null("Initiale") as Label
	assert_not_null(l)
	assert_eq(l.text, "GB")


func test_initial_comes_back_when_the_image_is_missing() -> void:
	var m := _medallion(_fighter("Alma", Combatant.ALLY, "res://assets/ui/portraits/absent.webp"))
	assert_null(m.get_node_or_null("Portrait"))
	assert_eq((m.get_node("Initiale") as Label).text, "A")


func test_every_profile_portrait_exists() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/battle/combattants.json"))
	var with_portrait := 0
	for id: String in raw:
		if id.begins_with("_") or not (raw[id] as Dictionary).has("portrait"):
			continue
		with_portrait += 1
		assert_true(ResourceLoader.exists(String(raw[id]["portrait"])), id)
	assert_gte(with_portrait, 2, "Kamé et Alma au moins")
