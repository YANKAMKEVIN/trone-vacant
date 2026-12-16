extends Node
## Capture des dialogues 2D : un fond peint, le panneau et le portrait, pour relire la mise en scène.
## godot --path . --rendering-driver opengl3 --resolution 2340x1080 tools/capture/capture_dialogue_2d.tscn --
##   --dit=kame [--avant=alma] --humeur=joie --texte="..." --nom=KAMÉ [--fond=res://...webp] --sortie=/tmp/x.png

func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var parts := a.trim_prefix("--").split("=", true, 1)
		args[parts[0]] = parts[1] if parts.size() > 1 else ""
	var layer := CanvasLayer.new()
	add_child(layer)
	var back := TextureRect.new()
	back.texture = load(str(args.get("fond", "res://assets/deux_d/lieux/jardins_fleuve/fond.webp")))
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(back)
	var panel := DialoguePanel.new()
	layer.add_child(panel)
	var portrait := DialoguePortrait.new(panel)
	layer.add_child(portrait)
	layer.move_child(portrait, panel.get_index())
	await get_tree().process_frame
	await get_tree().process_frame
	panel.width_share = float(PortraitData2D.data()["bustes"]["largeur_boite"])
	panel.scene_look = true
	var step := {"dit": str(args.get("dit", "kame")), "texte": str(args.get("texte", "Alma, attends-moi !")), "humeur": str(args.get("humeur", "neutre"))}
	if args.has("avant"):  # la voix d'avant : c'est elle qui écoute
		portrait.present({"dit": str(args.avant), "texte": "…"})
	panel.show_line(str(args.get("nom", "Kamé")), step.texte)
	portrait.present(step)
	await get_tree().create_timer(1.6).timeout
	panel.tap()  # achève la page
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png(str(args.get("sortie", "/tmp/dialogue.png")))
	get_tree().quit()
