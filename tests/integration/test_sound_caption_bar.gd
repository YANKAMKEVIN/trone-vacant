extends GutTest
## Une information répétée renouvelle sa ligne sans empiler deux textes identiques.
var _sink: Callable
var _reduced: bool


func before_each() -> void:
	_sink = SoundCaptions.sink
	_reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = true


func after_each() -> void:
	SoundCaptions.sink = _sink
	Settings.values.switches["mouvements_reduits"] = _reduced


func test_repeated_information_reuses_its_row_but_keeps_distinct_information() -> void:
	var bar := SoundCaptionBar.new()
	add_child_autofree(bar)
	var first := bar.show_caption("Des pas de garde se rapprochent", 1.0)
	var repeated := bar.show_caption("Des pas de garde se rapprochent", 1.0)
	assert_eq(repeated, first)
	assert_eq(bar.stack.get_child_count(), 1)
	bar.show_caption("Une porte s'ouvre", 1.0)
	assert_eq(bar.stack.get_child_count(), 2)
	assert_eq(bar.show_caption("Des pas de garde se rapprochent", 1.0), first)
	assert_eq(bar.stack.get_child_count(), 2)


func test_repetition_renews_visibility_until_the_new_expiry() -> void:
	var bar := SoundCaptionBar.new()
	add_child_autofree(bar)
	var panel := bar.show_caption("Même indication", 0.1)
	var row := panel.get_parent()
	var first: Tween = row.get_meta("caption_tween")
	first.pause()
	first.custom_step(0.05)
	assert_eq(bar.show_caption("Même indication", 0.4), panel)
	var renewed: Tween = row.get_meta("caption_tween")
	renewed.pause()
	renewed.custom_step(0.2)
	await wait_process_frames(1)
	assert_true(is_instance_valid(panel), "le premier délai ne détruit pas la ligne renouvelée")
	renewed.custom_step(0.3)
	await wait_process_frames(2)
	assert_eq(bar.stack.get_child_count(), 0)


func test_evicting_an_old_row_does_not_leave_its_animation_alive() -> void:
	var bar := SoundCaptionBar.new()
	add_child_autofree(bar)
	var first := bar.show_caption("Première indication", 2.0)
	var tween: Tween = first.get_parent().get_meta("caption_tween")
	bar.show_caption("Deuxième indication", 2.0)
	bar.show_caption("Troisième indication", 2.0)
	await wait_process_frames(2)
	assert_eq(bar.stack.get_child_count(), 2)
	assert_false(is_instance_valid(first))
	assert_false(tween.is_valid(), "le Tween est lié à la ligne supprimée")
