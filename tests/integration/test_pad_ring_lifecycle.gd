extends GutTest
## Captures de combat : le cadre turquoise ne survit pas à une cible remplacée ou masquée.

func test_ring_is_hidden_when_the_focused_button_is_replaced_then_touch_resumes() -> void:
	var ring := PadFocusRing.new()
	add_child_autofree(ring)
	var button := Button.new()
	button.size = Vector2(180, 128)
	add_child(button)
	ring.track(button)
	assert_true(ring.visible)
	button.free()  # show_commands remplace les boutons lors d'un changement de langue
	ring.track(null)
	assert_false(ring.visible, "aucun ancien tracé à conserver au toucher")
	var next := Button.new()
	next.size = Vector2(180, 128)
	add_child_autofree(next)
	ring.track(next)
	assert_true(ring.visible, "la navigation peut reprendre sur une nouvelle cible")


func test_ring_does_not_draw_over_a_hidden_attack_menu() -> void:
	var menu := Control.new()
	add_child_autofree(menu)
	var button := Button.new()
	menu.add_child(button)
	var ring := PadFocusRing.new()
	add_child_autofree(ring)
	ring.track(button)
	menu.hide()
	ring.track(button)
	assert_false(ring.visible, "une cible cachée ne laisse pas un cadre dans l'arène")
