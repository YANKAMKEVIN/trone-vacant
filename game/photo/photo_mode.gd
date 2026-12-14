class_name PhotoMode
extends CanvasLayer
## Mode photo (`data/ui/photo.json`, logique [PhotoRules]) ouvert depuis le menu du royaume en
## exploration 3D. Le monde reste figé (l'arbre est en pause, ce calque tourne quand même),
## toute l'interface du jeu se cache, une [PhotoCamera] tourne autour de Kamé : un doigt tourne,
## deux doigts déplacent le point visé et pincent pour zoomer (molette au bureau). À droite, la
## plaque des réglages ([PhotoPanel]) ; ‹ ou le retour Android referment et rendent la main.

signal closed
## Une photo vient d'être enregistrée : {path, gallery, ok}.
signal photo_saved(result: Dictionary)

const FILTER: Shader = preload("res://game/photo/photo_filter.gdshader")

var place: Place
var rules: PhotoRules
var camera: PhotoCamera
var panel: PhotoPanel
var back: RoundButton
## Cache ou montre la plaque des réglages (pour juger le cadre en entier).
var panel_toggle: RoundButton
var hint: Label
var toast: Label
var filter_layer: CanvasLayer
var filter_rect: ColorRect
var busy: bool = false
var _hidden: Array[CanvasLayer] = []
var _touches: Dictionary = {}
var _flash: ColorRect


static func create(target: Place) -> PhotoMode:
	var m := PhotoMode.new()
	m.name = "ModePhoto"
	m.layer = 20
	m.place = target
	return m


func _ready() -> void:
	# Parcourable à la manette ([PadNavigator]).
	PadNavigator.screen_root(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	rules = PhotoRules.load_default()
	rules.reset(place.camera_rig.yaw)
	rules.pitch = clampf(place.camera_rig.pitch, deg_to_rad(float(rules.settings.inclinaison_deg.min)),
		deg_to_rad(float(rules.settings.inclinaison_deg.max)))
	_hide_game_ui()
	_build_camera()
	_build_filter()
	_build_ui()
	_apply()
	get_viewport().size_changed.connect(_layout)
	_layout()


func _hide_game_ui() -> void:
	for node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		var layer_ := node as CanvasLayer
		# Le cadre de la manette ([PadNavigator]) reste : il parcourt la plaque des réglages.
		if layer_ != self and layer_.visible and not layer_.is_in_group(PadNavigator.FOCUS_LAYER):
			layer_.visible = false
			_hidden.append(layer_)


func _build_camera() -> void:
	camera = PhotoCamera.create(rules, place.player, str(Graphics.tier))
	place.add_child(camera)
	# La lumière douce des personnages suit aussi la caméra photo (Kamé lisible de dos).
	var fill := place.camera_rig.camera.get_node_or_null("LumierePersonnage")
	if fill != null:
		camera.add_child(fill.duplicate())
	camera.make_current()


func _build_filter() -> void:
	filter_layer = CanvasLayer.new()
	filter_layer.name = "FiltrePhoto"
	filter_layer.layer = 19
	filter_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	filter_rect = ColorRect.new()
	filter_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = FILTER
	filter_rect.material = mat
	filter_layer.add_child(filter_rect)
	add_sibling.call_deferred(filter_layer)


func _build_ui() -> void:
	panel = PhotoPanel.create(rules, rules.blur_allowed(str(Graphics.tier)))
	panel.changed.connect(_apply)
	panel.shoot_requested.connect(shoot)
	add_child(panel)
	back = RoundButton.create("retour")
	back.name = "Fermer"
	back.pressed.connect(close)
	add_child(back)
	panel_toggle = RoundButton.create("reglages", 0.8)
	panel_toggle.name = "Plaque"
	panel_toggle.pressed.connect(func() -> void: panel.visible = not panel.visible)
	add_child(panel_toggle)
	hint = UiStyle.label(rules.text("gestes"), "legende")
	Manette.device_changed.connect(_on_device_changed)
	_on_device_changed(Manette.device.kind)
	hint.name = "Gestes"
	add_child(hint)
	toast = UiStyle.label("", "texte")
	toast.name = "Annonce"
	toast.modulate.a = 0.0
	add_child(toast)
	_flash = ColorRect.new()
	_flash.name = "Eclair"
	_flash.color = Color(UiTokens.color("IVOIRE"), 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)


func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var margin := UiTokens.size("marge_ecran")
	filter_rect.position = Vector2.ZERO
	filter_rect.size = view
	_flash.size = view
	back.position = Vector2(margin * 0.5, margin * 0.5)
	panel.size = Vector2(PhotoPanel.WIDTH, view.y - margin)
	panel.position = Vector2(view.x - margin * 0.5 - PhotoPanel.WIDTH, margin * 0.5)
	panel_toggle.position = Vector2(back.position.x + back.size.x + UiTokens.size("espacement"), back.position.y)
	hint.position = Vector2(margin * 0.5, view.y - margin * 0.5 - hint.get_combined_minimum_size().y)
	toast.position = Vector2(margin * 0.5, back.position.y + back.size.y + UiTokens.size("espacement"))


func _on_device_changed(_kind: String) -> void:
	hint.text = Manette.fill(rules.text("gestes_manette")) if Manette.is_pad() else rules.text("gestes")


## Applique les réglages : caméra, filtre, compagnons.
func _apply() -> void:
	camera.update_now()
	var f := rules.filter()
	var mat := filter_rect.material as ShaderMaterial
	mat.set_shader_parameter("tint", f.teinte)
	mat.set_shader_parameter("strength", float(f.get("force", 0.0)))
	mat.set_shader_parameter("saturation", float(f.get("saturation", 1.0)))
	mat.set_shader_parameter("contrast", float(f.get("contraste", 1.0)))
	mat.set_shader_parameter("vignette", float(f.get("vignette", 0.0)))
	# Naturel : aucune passe plein écran.
	filter_rect.visible = rules.filter_id != "naturel"
	if place.followers != null:
		place.followers.visible = rules.companions


## Prend la photo : l'interface s'efface le temps d'une image (le filtre reste), puis l'image
## part dans la galerie (ou le repli) ; un éclair et une annonce le disent.
func shoot() -> Dictionary:
	if busy:
		return {}
	busy = true
	visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	visible = true
	var result := PhotoSaver.save(image, rules)
	Settings.vibrate("toucher")
	Audio.play_sound("ui_valider" if result.ok else "ui_erreur")
	var key := "echec" if not result.ok else ("galerie" if result.gallery else "jeu")
	toast.text = rules.text(key)
	var t := create_tween()
	_flash.color.a = 0.55 if result.ok else 0.0
	t.tween_property(_flash, "color:a", 0.0, UiTokens.duration("panneau_max"))
	t.parallel().tween_property(toast, "modulate:a", 1.0, UiTokens.duration("panneau_min"))
	t.tween_interval(2.0)
	t.tween_property(toast, "modulate:a", 0.0, UiTokens.duration("panneau_max"))
	busy = false
	photo_saved.emit(result)
	return result


func close() -> void:
	if busy or not is_inside_tree():
		return
	for layer_ in _hidden:
		if is_instance_valid(layer_):
			layer_.visible = true
	_hidden.clear()
	if place.followers != null:
		place.followers.visible = true
	if place.camera_rig != null and place.camera_rig.camera != null:
		place.camera_rig.camera.make_current()
	camera.queue_free()
	filter_layer.queue_free()
	closed.emit()
	queue_free()


## Manette : le stick droit tourne autour de Kamé, les gâchettes zooment ; la croix parcourt la
## plaque ([PadNavigator]), Y la cache ou la montre, B referme.
func _process(delta: float) -> void:
	if busy or not Manette.is_pad():
		return
	var look := Manette.look_stick()
	var zoom := Input.get_action_raw_strength("zoom_avant") - Input.get_action_raw_strength("zoom_arriere")
	if look.length() < float(Manette.layout.camera.zone_morte) and absf(zoom) < 0.1:
		return
	if look.length() >= float(Manette.layout.camera.zone_morte):
		rules.orbit(look * float(Manette.layout.photo.tourner_px_s) * delta)
	if absf(zoom) >= 0.1:
		rules.pinch(zoom * float(Manette.layout.photo.zoom_px_s) * delta)
		panel.refresh()
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		close()
		return
	if event.is_action_pressed("photo_reglages") and not event.is_echo():
		get_viewport().set_input_as_handled()
		panel_toggle.pressed.emit()
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_touches[touch.index] = touch.position
		else:
			_touches.erase(touch.index)
	elif event is InputEventScreenDrag:
		_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var wheel := (event as InputEventMouseButton).button_index
		if wheel in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			rules.pinch(60.0 if wheel == MOUSE_BUTTON_WHEEL_UP else -60.0)
			panel.refresh()
			_apply()


## Un doigt : tourner ; deux doigts : déplacer (moitié du glissé commun) et pincer.
func _drag(drag: InputEventScreenDrag) -> void:
	if not _touches.has(drag.index):
		_touches[drag.index] = drag.position - drag.relative
	var before: Vector2 = _touches[drag.index]
	_touches[drag.index] = drag.position
	if _touches.size() == 1:
		rules.orbit(drag.relative)
	elif _touches.size() >= 2:
		var other: Vector2 = Vector2.ZERO
		for id: int in _touches:
			if id != drag.index:
				other = _touches[id]
				break
		rules.pinch(drag.position.distance_to(other) - before.distance_to(other))
		rules.move(drag.relative * 0.5)
		panel.refresh()
	get_viewport().set_input_as_handled()
	camera.update_now()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()
