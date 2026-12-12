extends GutTest
## Les boutons doivent rester accessibles aux ratios mobiles, même en anglais.


func after_each() -> void:
	I18n.set_language("fr")


func test_settings_controls_fit_phone_widths_in_both_languages() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		for width in [1920, 2340]:
			var viewport := SubViewport.new()
			viewport.size = Vector2i(width, 1080)
			add_child_autofree(viewport)
			var screen := SettingsScreen.create()
			viewport.add_child(screen)
			await wait_process_frames(4)
			var frame := screen.get_node("Cadre") as Control
			for tab: Button in screen.tabs.values():
				assert_gte(tab.get_global_rect().position.x, frame.position.x)
				assert_lte(tab.get_global_rect().end.x, frame.get_global_rect().end.x)
			for id: String in screen.controls:
				var control: Control = screen.controls[id]
				screen.reveal(control)
				await wait_process_frames(2)
				var rect := control.get_global_rect()
				assert_gte(rect.position.x, frame.position.x, "%s/%s/%s : gauche" % [lang, width, id])
				assert_lte(rect.end.x, frame.position.x + frame.size.x,
					"%s/%s/%s : droite" % [lang, width, id])
			viewport.queue_free()
			await wait_process_frames(1)
