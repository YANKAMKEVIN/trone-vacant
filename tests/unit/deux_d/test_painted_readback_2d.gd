extends GutTest
## Une texture peut avoir ses dimensions sans fournir d'image CPU (rendu headless/chargement).

func test_missing_cpu_image_keeps_a_logical_height_without_caching_a_fake_alpha_top() -> void:
	var texture := PlaceholderTexture2D.new()
	texture.size = Vector2(128, 64)
	assert_null(texture.get_image(), "le cas représente bien une lecture CPU indisponible")
	var sprite := Sprite3D.new()
	autofree(sprite)
	sprite.texture = texture
	sprite.hframes = 2
	sprite.vframes = 2
	sprite.offset.y = 5.0
	sprite.pixel_size = 0.02
	var key := "%d:%d" % [texture.get_rid().get_id(), Painted2D.rest_frame(sprite)]
	Painted2D._tops.erase(key)
	assert_almost_eq(Painted2D.top_height(sprite), 0.42, 0.0001)
	assert_false(Painted2D._tops.has(key), "une lecture temporairement absente ne fige pas le repère")


func test_available_alpha_still_places_the_label_at_the_painted_top() -> void:
	var image := Image.create(64, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	image.fill_rect(Rect2i(0, 4, 32, 12), Color.WHITE)
	var sprite := Sprite3D.new()
	autofree(sprite)
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.hframes = 2
	sprite.vframes = 1
	sprite.pixel_size = 0.02
	assert_almost_eq(Painted2D.top_height(sprite), 0.24, 0.0001,
		"le haut peint à quatre pixels reste utilisé quand l'image est lisible")
