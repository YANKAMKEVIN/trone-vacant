class_name MenuTransition
extends RefCounted
## Animation d'ouverture validée par Kevin (bible UI/UX) : le médaillon touché s'allume, puis
## tourne sur lui-même en grandissant et vient prendre la place au centre, en un seul mouvement ;
## au même moment les autres partent vers les bords, la plaque de Kamé glisse à gauche et le
## bandeau descend. Le disque s'ouvre ensuite sur l'écran choisi. Environ 1,2 s [D] en tout ;
## la fermeture joue le même mouvement à l'envers. Mouvements réduits : simple fondu.

## Part du mouvement du disque dans la durée totale (le reste : l'écran qui s'ouvre).
const FLY_SHARE: float = 0.72
## Taille du disque au centre, en multiple de sa taille dans la grille.
const CENTER_SCALE: float = 2.3

var menu: KingdomMenu
var disc: Medallion
var _from: Medallion
var _home_positions: Dictionary = {}


func _init(owner_menu: KingdomMenu) -> void:
	menu = owner_menu


func reduced() -> bool:
	return Settings.values.switch("mouvements_reduits")


## Refus doux : médaillon fermé ou pas encore construit (petit tremblement, pas de fenêtre).
func refuse(m: Medallion) -> void:
	Audio.play_sound("ui_erreur")
	var t := m.create_tween()
	var x := m.position.x
	for dx in [10.0, -8.0, 5.0, 0.0]:
		t.tween_property(m, "position:x", x + dx, 0.05)


func open(from: Medallion, screen: Control) -> void:
	_from = from
	var total := UiTokens.duration("menu_ouverture")
	from.light(true)
	await menu.get_tree().create_timer(UiTokens.duration("lueur"), true, false, true).timeout
	disc = Medallion.create({"id": from.id, "icone": from.icon, "nom": "", "etat": "", "ouverte": true})
	disc.lit = 1.0
	menu.add_child(disc)
	disc.size = from.size
	disc.global_position = from.global_position
	disc.pivot_offset = disc.disc_center()
	disc.set_labels_alpha(0.0)
	from.modulate.a = 0.0
	var view := menu.size
	var target := view / 2.0 - disc.disc_center()
	var fly := 0.0 if reduced() else total * FLY_SHARE
	var t := menu.create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	if fly > 0.0:
		t.tween_property(disc, "position", target, fly)
		t.tween_property(disc, "scale", Vector2.ONE * CENTER_SCALE, fly)
		t.tween_property(disc, "spin", TAU, fly)
		_scatter(t, from, fly, true)
	else:
		disc.position = target
	for node in menu.home_nodes():
		t.tween_property(node, "modulate:a", 0.0, maxf(fly, 0.15))
	t.tween_property(menu.plaque, "position:x", menu.plaque.position.x - 120.0, maxf(fly, 0.01))
	t.tween_property(menu.banner, "position:y", menu.banner.position.y + 160.0, maxf(fly, 0.01))
	t.tween_property(menu.back, "modulate:a", 1.0, 0.01)
	await t.finished
	screen.modulate.a = 0.0
	menu.add_child(screen)
	menu.move_child(menu.back, -1)
	var opening := maxf(total - fly - UiTokens.duration("lueur"), 0.2)
	var o := menu.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	o.tween_property(disc, "scale", Vector2.ONE * CENTER_SCALE * 3.5, opening)
	o.tween_property(disc, "modulate:a", 0.0, opening)
	o.tween_property(screen, "modulate:a", 1.0, opening)
	await o.finished
	disc.visible = false


func close(screen: Control) -> void:
	var total := UiTokens.duration("menu_ouverture")
	var opening := 0.25
	disc.visible = true
	var c := menu.create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	c.tween_property(screen, "modulate:a", 0.0, opening)
	c.tween_property(disc, "scale", Vector2.ONE * CENTER_SCALE, opening)
	c.tween_property(disc, "modulate:a", 1.0, opening)
	await c.finished
	screen.queue_free()
	var fly := 0.0 if reduced() else total * FLY_SHARE * 0.8
	var home := _from.global_position - menu.global_position
	var t := menu.create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	var d := maxf(fly, 0.01)
	t.tween_property(disc, "position", home, d)
	t.tween_property(disc, "scale", Vector2.ONE, d)
	t.tween_property(disc, "spin", 0.0, d)
	_scatter(t, _from, d, false)
	for node in menu.home_nodes():
		t.tween_property(node, "modulate:a", 1.0, d)
	t.tween_property(menu.plaque, "position:x", menu.plaque.position.x + 120.0, d)
	t.tween_property(menu.banner, "position:y", menu.banner.position.y - 160.0, d)
	await t.finished
	_from.modulate.a = 1.0
	_from.lit = 0.0
	disc.queue_free()
	disc = null


## Les autres médaillons s'écartent du médaillon choisi vers les bords (ou reviennent).
func _scatter(t: Tween, from: Medallion, duration: float, away: bool) -> void:
	var origin := from.position + from.disc_center()
	for node in menu.grid().get_children():
		var m := node as Medallion
		if m == null or m == from:
			continue
		if away:
			_home_positions[m] = m.position
			var push := (m.position + m.disc_center() - origin).normalized() * 420.0
			t.tween_property(m, "position", m.position + push, duration)
			t.tween_property(m, "modulate:a", 0.0, duration * 0.8)
		else:
			t.tween_property(m, "position", _home_positions.get(m, m.position), duration)
			t.tween_property(m, "modulate:a", 1.0, duration)
