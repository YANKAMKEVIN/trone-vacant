extends GutTest
## Personnages peints ([Figure2D]) : taille à l'écran, planches, directions.


func test_painted_child_keeps_its_own_height() -> void:
	assert_almost_eq(Figure2D.height_m("kame"), 1.35, 0.001)
	assert_true(Figure2D.has_art("kame"))
	assert_true(Figure2D.has_art("alma"))


func test_figure_without_sheet_takes_its_3d_height() -> void:
	assert_almost_eq(Figure2D.height_m("mariam"), 1.6, 0.001)  # peinte : sa taille propre
	assert_almost_eq(Figure2D.height_m("essomba"), 1.85, 0.001)


func test_unknown_figure_gets_default_height() -> void:
	assert_almost_eq(Figure2D.height_m("inconnu_2d"), Figure2D.DEFAULT_HEIGHT_M, 0.001)


func test_screen_height_follows_map_scale() -> void:
	var figure := Figure2D.create("alma", 100.0)
	assert_almost_eq(figure.height_px, 132.0, 0.01)
	figure.free()


func test_direction_names() -> void:
	assert_eq(Figure2D.direction_name(Vector2(0, 1)), "bas")
	assert_eq(Figure2D.direction_name(Vector2(0, -1)), "haut")
	assert_eq(Figure2D.direction_name(Vector2(-1, 0)), "gauche")
	assert_eq(Figure2D.direction_name(Vector2(1, 0)), "droite")


func test_steps_follow_the_ground_walked_not_the_clock() -> void:
	# Kevin : « on dirait qu'il glisse ». Les images suivent le sol parcouru : un cycle de marche
	# pour deux pas, quel que soit son nombre d'images.
	var figure := Figure2D.create("kame", 100.0)
	add_child_autofree(figure)
	var cycle := Figure2D.walk_columns("kame")
	var n := cycle.size()
	figure.set_motion(Vector2.RIGHT, true)
	assert_eq(figure.column(), cycle[0])
	figure.advance(figure.stride() * 2.0 / n)
	assert_eq(figure.column(), cycle[1], "une image de cycle parcourue : image suivante")
	figure.advance(figure.stride() * (2.0 - 2.0 / n))
	assert_eq(figure.column(), cycle[0], "deux pas : le cycle est bouclé")
	var held := figure.column()
	figure._process(1.0)
	assert_eq(figure.column(), held, "menée par le sol, la planche n'avance pas avec le temps seul")
	figure.advance(figure.stride(true) * 2.0 / n, true)
	assert_eq(figure.column(), cycle[1], "en courant, le pas est plus long")


func test_standing_pose_is_out_of_the_walk_cycle() -> void:
	# Contrôle du Mac : Kamé restait sur une jambe à l'arrêt (genou levé du cycle). La pose
	# debout a sa colonne, que la marche ne montre jamais.
	var cycle := Figure2D.walk_columns("kame")
	for row: String in ["bas", "gauche", "droite", "haut"]:
		assert_false(Figure2D.rest_column("kame", row) in cycle, "repos hors du cycle (%s)" % row)
	assert_eq(Figure2D.walk_columns("alma"), [0, 1, 2, 3] as Array[int], "sans « marche » : toutes")


func test_stride_matches_the_painted_step() -> void:
	# Un pas trop long pour le dessin fait glisser les pieds : le pas suit la planche (« pas_m »),
	# sinon une part de la taille, et reste celui d'un enfant pour Kamé.
	var figure := Figure2D.create("kame", 100.0)
	add_child_autofree(figure)
	assert_almost_eq(figure.stride(), Figure2D.step_m("kame"), 0.001)
	assert_between(figure.stride(), 0.3, 0.6)
	assert_between(figure.stride(true), 0.4, 0.8)
	assert_almost_eq(Figure2D.step_m("inconnu_2d"), Figure2D.DEFAULT_HEIGHT_M * Figure2D.STEP_OF_HEIGHT, 0.001)


func test_profile_walk_alternates_legs() -> void:
	# Kevin : « le déplacement ça ne va pas du tout ». Le profil de Kamé a un vrai cycle : les
	# images d'un pas ne se répètent pas d'une moitié du cycle à l'autre (l'autre jambe devant), et
	# un pas passe par une pose différente de son grand pas.
	var cols := Figure2D.columns("kame")
	var cycle := Figure2D.walk_columns("kame")
	var half := cycle.size() / 2
	var img := (load(str(Figure2D.entry("kame").planche)) as Texture2D).get_image()
	assert_eq(img.get_width() % cols, 0)
	var fw := img.get_width() / cols
	var fh := img.get_height() / 4
	var row := int(Figure2D.ROWS["droite"])
	var frames: Array[Image] = []
	for c in cols:
		frames.append(img.get_region(Rect2i(c * fw, row * fh, fw, fh)))
	for i in half:
		var c := cycle[i]
		var d := cycle[i + half]
		assert_gt(_difference(frames[c], frames[d]), 0.01, "images %d et %d : jambes inversées" % [c, d])
	assert_gt(_difference(frames[cycle[0]], frames[cycle[1]]), 0.01, "le grand pas et la pose suivante diffèrent")


func test_map_size_grows_body_and_stride_together() -> void:
	# Kevin : « les personnages paraissent un peu petits ». La taille du lieu agrandit le corps, et
	# son pas d'autant, pour que les pieds suivent toujours le sol.
	var base := Figure2D.create("kame", 100.0)
	var big := Figure2D.create("kame", 100.0, 1.4)
	add_child_autofree(base)
	add_child_autofree(big)
	assert_almost_eq(big.height_px, base.height_px * 1.4, 0.01)
	assert_almost_eq(big.stride(), base.stride() * 1.4, 0.001)


func test_body_bobs_mid_step_and_rests_when_stopped() -> void:
	var figure := Figure2D.create("kame", 100.0)
	add_child_autofree(figure)
	figure.set_motion(Vector2.RIGHT, true)
	figure.advance(figure.stride() * 0.5)
	assert_gt(figure.bob(), 0.0, "le corps monte au milieu du pas")
	figure.set_motion(Vector2.RIGHT, false)
	assert_eq(figure.bob(), 0.0)
	assert_eq(figure.column(), Figure2D.rest_column("kame", "droite"), "à l'arrêt : pose debout")


func test_kame_body_has_no_see_through_patches() -> void:
	# Le détourage perçait les motifs pâles de la tunique (fond visible à travers le corps) :
	# le milieu du tronc est plein dans toutes les images de face et de dos (de profil, le bras
	# qui balance laisse un vrai jour contre le corps).
	var cols := Figure2D.columns("kame")
	var img := (load(str(Figure2D.entry("kame").planche)) as Texture2D).get_image()
	var fw := img.get_width() / cols
	var fh := img.get_height() / 4
	for row: int in [int(Figure2D.ROWS["bas"]), int(Figure2D.ROWS["haut"])]:
		for c in cols:
			var cell := img.get_region(Rect2i(c * fw, row * fh, fw, fh))
			var used := cell.get_used_rect()
			var holes := 0
			for y in range(used.position.y + used.size.y * 35 / 100, used.position.y + used.size.y * 55 / 100, 3):
				for x in range(used.get_center().x - used.size.x / 12, used.get_center().x + used.size.x / 12, 3):
					if cell.get_pixel(x, y).a < 0.5:
						holes += 1
			assert_eq(holes, 0, "rangée %d, image %d : tronc plein" % [row, c])


func test_kame_facing_left_is_painted_not_mirrored() -> void:
	# Contrôle du Mac : vers la gauche, la rangée était le miroir de la droite, cape derrière le
	# dos. Elle est peinte à part (cape sur l'épaule visible) : elle diffère du miroir.
	var cols := Figure2D.columns("kame")
	var img := (load(str(Figure2D.entry("kame").planche)) as Texture2D).get_image()
	var fw := img.get_width() / cols
	var fh := img.get_height() / 4
	var left := img.get_region(Rect2i(0, int(Figure2D.ROWS["gauche"]) * fh, fw, fh))
	var right := img.get_region(Rect2i(0, int(Figure2D.ROWS["droite"]) * fh, fw, fh))
	right.flip_x()
	assert_gt(_difference(left, right), 0.12, "la pose debout vers la gauche n'est pas un miroir")


func test_kame_walk_never_glides() -> void:
	# Contrôle du Mac : vers la gauche, deux images de marche étaient la même (il glissait) et la
	# tête grossissait d'une image à l'autre. Dans chaque direction, les images du cycle diffèrent
	# deux à deux, et la largeur de la tête reste à 5 % près la même.
	_assert_walk_never_glides("kame")


## Contrôle du Mac (12/12) : Tidiane était un bloc bleu à côté de Kamé. Il a sa planche peinte,
## marche de profil repeinte sur les pas de Kamé, avec les mêmes garanties.
func test_tidiane_is_painted_and_never_glides() -> void:
	assert_true(Figure2D.has_art("tidiane"), "Tidiane a sa planche")
	assert_false(CombatPoses2D.sheet("tidiane", "lance_courte").is_empty(), "Tidiane se bat lance courte en main")
	_assert_walk_never_glides("tidiane")


func _assert_walk_never_glides(who: String) -> void:
	var cols := Figure2D.columns(who)
	var walk: Array = Figure2D.walk_columns(who)
	var img := (load(str(Figure2D.entry(who).planche)) as Texture2D).get_image()
	var fw := img.get_width() / cols
	var fh := img.get_height() / 4
	for row_name: String in Figure2D.ROWS:
		var row := int(Figure2D.ROWS[row_name])
		var cells: Array[Image] = []
		for c in cols:
			cells.append(img.get_region(Rect2i(c * fw, row * fh, fw, fh)))
		var heads: Array[float] = []
		for c in cols:
			heads.append(_head_width(cells[c]))
		var ref := heads[0]
		for c in cols:
			# Contrôle du 12/12 : le pied avant de Tidiane était coupé en bas de case.
			assert_lt(cells[c].get_used_rect().end.y, fh, "%s, image %d : pieds entiers" % [row_name, c])
			assert_almost_eq(heads[c], ref, ref * 0.05, "%s, image %d : même taille de tête" % [row_name, c])
		for i in walk.size():
			for j in range(i + 1, walk.size()):
				assert_gt(_difference(cells[walk[i]], cells[walk[j]]), 0.12,
					"%s : images %d et %d de marche différentes" % [row_name, walk[i], walk[j]])


## Largeur du haut de la tête : bande des 12 % supérieurs de la silhouette.
func _head_width(cell: Image) -> float:
	var used := cell.get_used_rect()
	var band := int(used.size.y * 0.12)
	var x0 := cell.get_width()
	var x1 := -1
	for y in range(used.position.y, used.position.y + band):
		for x in range(used.position.x, used.end.x):
			if cell.get_pixel(x, y).a > 0.5:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
	return float(x1 - x0)


func _difference(a: Image, b: Image) -> float:
	var total := 0.0
	var n := 0
	for y in range(0, a.get_height(), 4):
		for x in range(0, a.get_width(), 4):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			total += absf(ca.a - cb.a) + absf(ca.r - cb.r) + absf(ca.g - cb.g)
			n += 1
	return total / maxf(n, 1)
