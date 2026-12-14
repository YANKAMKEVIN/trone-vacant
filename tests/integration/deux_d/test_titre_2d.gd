extends GutTest
## Contrôle du Mac (12/12) : l'appli 2D n'avait pas d'écran titre, impossible de recommencer ou
## de revoir les jardins. Lancement normal = écran titre ; le menu du royaume y ramène.

const SLOT := "test_titre_2d"


func _boot() -> Boot2D:
	var boot: Boot2D = load("res://game/deux_d/boot_2d.tscn").instantiate()
	boot.slot_override = SLOT
	add_child_autofree(boot)
	return boot


func after_each() -> void:
	Saves.capture = Callable()
	get_tree().paused = false


func test_normal_launch_shows_the_title_over_a_painting() -> void:
	var boot := _boot()
	assert_not_null(boot.title, "écran titre au lancement")
	assert_null(boot.place, "pas de lieu derrière le titre")
	assert_not_null(boot.backdrop, "fond peint")
	assert_not_null(boot.backdrop.image.texture, "la peinture est chargée")
	for id in ["nouvelle_partie", "reglages"]:
		assert_true(boot.title.cards.has(id), "carte %s" % id)


func test_continue_enters_the_saved_place_with_the_kingdom_menu() -> void:
	var boot := _boot()
	Saves.reset(Boot.debug_state("chapitre1"))
	Saves.save_now()
	boot.show_title()
	assert_false((boot.title.cards["continuer"] as TitleCard).disabled, "la partie peut reprendre")
	boot.start_place()
	assert_not_null(boot.place, "le lieu de la partie")
	assert_null(boot.title, "le titre est parti")
	assert_not_null(boot.menu_layer, "bouton du menu du royaume")
	assert_eq(boot.menu_layer.place, boot.place)
	assert_ne(boot.menu_layer.place_name(), "", "le menu nomme le lieu 2D")


func test_kingdom_menu_returns_to_the_title() -> void:
	var boot := _boot()
	Saves.reset(Boot.debug_state("chapitre1"))
	boot.start_place()
	boot.menu_layer.open()
	assert_not_null(boot.menu_layer.menu, "le menu s'ouvre sur un lieu 2D")
	boot.menu_layer.title_requested.emit()
	await wait_physics_frames(2)
	assert_not_null(boot.title, "retour à l'écran titre")
	assert_null(boot.place, "le lieu est retiré")
	assert_false(get_tree().paused, "le jeu n'est plus figé")


func test_new_game_plays_the_intro_then_the_prologue() -> void:
	var boot := _boot()
	Saves.reset(Boot.new_game_state())
	boot.play_intro()
	assert_not_null(boot.cinematic, "l'intro peinte joue aussi en 2D")
	boot.cinematic.skip()
	await wait_until(func() -> bool: return boot.place != null, 10.0)
	assert_not_null(boot.place, "le prologue suit l'intro")
	assert_eq(boot.place.layout.id, "appartements_aube")


func test_painting_fills_the_screen() -> void:
	# Contrôle du 12/12 : le fond restait à 0×0 (bandes grises).
	var boot := _boot()
	await wait_process_frames(2)
	var screen := boot.get_viewport().get_visible_rect().size
	assert_eq(boot.backdrop.size, screen, "le fond couvre l'écran")
	assert_eq(boot.backdrop.image.size, screen, "la peinture couvre l'écran")


func test_title_and_menu_name_the_place_in_words() -> void:
	# Contrôle du 12/12 : « foret_brumes » s'affichait au titre et dans le menu.
	var boot := _boot()
	var state := Boot.debug_state("chapitre1")
	state.place = "foret_brumes"
	Saves.reset(state)
	Saves.save_now()
	boot.show_title()
	assert_eq(boot.title.model.summary.get_slice(" · ", 0), "La Forêt des brumes")
	boot.start_place()
	assert_eq(boot.menu_layer.place_name(), "La Forêt des brumes")


func test_erase_warning_is_read_whole() -> void:
	# Contrôle du 12/12 : « … la partie en cour… », on ne lisait pas qu'elle serait effacée.
	var boot := _boot()
	Saves.reset(Boot.debug_state("chapitre1"))
	Saves.save_now()
	boot.show_title()
	await wait_process_frames(2)
	var card: TitleCard = boot.title.cards["nouvelle_partie"]
	card.set_help(TitleModel.text("confirmer_effacement"))
	var font := card.help.get_theme_font("font")
	var width := font.get_string_size(card.help.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		card.help.get_theme_font_size("font_size")).x
	assert_lte(width, card.text_width(), "l'avertissement tient sur la carte")
