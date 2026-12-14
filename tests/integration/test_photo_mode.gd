extends GutTest
## Mode photo dans l'arbre : ouvert par le médaillon du menu du royaume, monde figé, interface
## cachée, caméra libre qui ne traverse pas les murs, compagnons cachés, image enregistrée dans le
## repli du jeu, tout rendu à la fermeture. Absent du menu 2D.

var host: Node
var place: Place
var layer: MenuLayer


func before_each() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone.json"))
	state.party.add_member("alma")  # une compagne qui suit
	host = Node.new()
	add_child_autofree(host)
	place = Place.create(state)
	host.add_child(place)
	layer = MenuLayer.create(place)
	host.add_child(layer)
	await wait_physics_frames(3)


func after_each() -> void:
	get_tree().paused = false
	Settings.values.switches["mouvements_reduits"] = false


## Attente image par image : sous la pause de l'arbre, seules les images de rendu avancent.
func _until(done: Callable, frames: int = 240) -> void:
	for i in frames:
		if done.call():
			return
		await wait_process_frames(1)


func _open_photo() -> PhotoMode:
	layer.open()
	await _until(func() -> bool: return layer.menu != null and layer.menu.shown)
	assert_true(layer.menu.medallions.has("photo"), "médaillon Photo en 3D")
	layer.menu.open_entry("photo")
	await _until(func() -> bool: return layer.photo != null)
	await wait_process_frames(2)
	return layer.photo


func test_photo_entry_freezes_the_world_and_hides_the_game_ui() -> void:
	var photo := await _open_photo()
	assert_not_null(photo)
	assert_null(layer.menu, "le menu s'est fermé sur le mode photo")
	assert_true(get_tree().paused, "le monde reste figé")
	assert_false(place.get_node("Commandes").visible, "commandes cachées")
	assert_false(layer.visible, "bouton du menu caché")
	assert_true(photo.camera.current, "la caméra photo est celle qui rend")
	photo.close()
	await wait_process_frames(2)
	assert_null(layer.photo)
	assert_false(get_tree().paused)
	assert_true(place.get_node("Commandes").visible)
	assert_true(layer.visible)
	assert_true(place.camera_rig.camera.current, "retour à la caméra d'exploration")


func test_camera_turns_while_the_world_is_frozen() -> void:
	var photo := await _open_photo()
	var before := photo.camera.global_position
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = Vector2(900, 500)
	drag.relative = Vector2(200, 0)
	photo._unhandled_input(drag)
	await wait_process_frames(2)
	assert_ne(photo.camera.global_position, before)
	var aim := photo.rules.target(place.player.global_position)
	assert_lte(photo.camera.global_position.distance_to(aim), float(photo.rules.settings.distance) + 0.01)
	photo.close()


func test_wall_keeps_the_camera_in_front() -> void:
	# Mur posé derrière le point visé avant de figer le monde (il existe déjà dans un vrai lieu).
	var r := PhotoRules.load_default()
	r.reset(place.camera_rig.yaw)
	var aim := r.target(place.player.global_position)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8, 8, 0.2)
	shape.shape = box
	wall.add_child(shape)
	place.add_child(wall)
	wall.global_transform = Transform3D(Basis.IDENTITY, aim + r.back() * 1.5).looking_at(aim, Vector3.UP)
	await wait_physics_frames(3)
	var photo := await _open_photo()
	photo.rules.pitch = r.pitch
	photo.rules.yaw = r.yaw
	photo.camera.update_now()
	var distance := photo.camera.global_position.distance_to(photo.rules.target(place.player.global_position))
	assert_lt(distance, 1.5, "la caméra reste devant le mur (%.2f m)" % distance)
	assert_gte(distance, photo.rules.min_distance() - 0.01)
	photo.close()


func test_companions_can_be_hidden_and_come_back() -> void:
	var photo := await _open_photo()
	assert_not_null(place.followers, "Alma suit Kamé")
	photo.rules.companions = false
	photo._apply()
	assert_false(place.followers.visible)
	photo.close()
	await wait_process_frames(1)
	assert_true(place.followers.visible)


func test_blur_slider_only_on_high_tier() -> void:
	Graphics.apply("moyen")
	var photo := await _open_photo()
	assert_null(photo.panel.blur_slider, "pas de flou au niveau moyen (S21)")
	assert_not_null(photo.panel.find_child("FlouFerme", true, false))
	photo.close()
	await wait_process_frames(2)
	Graphics.apply("haut")
	photo = await _open_photo()
	assert_not_null(photo.panel.blur_slider)
	photo.panel.blur_slider.value = 1.0
	assert_gt(photo.rules.blur_amount("haut"), 0.0)
	photo.close()
	Graphics.apply(Graphics.recommended())


func test_saver_falls_back_to_the_game_folder() -> void:
	var img := Image.create(64, 32, false, Image.FORMAT_RGB8)
	img.fill(Color(0.8, 0.6, 0.3))
	var result := PhotoSaver.save(img, PhotoRules.load_default(), "Linux")
	assert_true(result.ok)
	assert_false(result.gallery)
	assert_true(str(result.path).begins_with("user://photos/trone_vacant_"))
	assert_true(FileAccess.file_exists(result.path))
	var again := PhotoSaver.save(img, PhotoRules.load_default(), "Linux")
	assert_ne(again.path, result.path, "deux photos de la même seconde ne s'écrasent pas")
	DirAccess.remove_absolute(result.path)
	DirAccess.remove_absolute(again.path)


func test_empty_image_is_refused() -> void:
	var result := PhotoSaver.save(Image.new(), PhotoRules.load_default(), "Linux")
	assert_false(result.ok)


func test_no_photo_entry_in_the_2d_menu() -> void:
	var model := KingdomMenuModel.build(GameState.new(), "x",
		{"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true}, {}, ["photo"])
	assert_true(model.entry("photo").is_empty())
	assert_eq(model.entries.size(), 7)
