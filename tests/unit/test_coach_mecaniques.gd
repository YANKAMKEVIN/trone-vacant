extends GutTest
## Aides des mécaniques d'après le prologue (`data/tutoriel/aides.json`, docs/tech/premieres_minutes.md) :
## chacune paraît une seule fois, à la première occasion, est gardée dans les drapeaux de la partie
## (`aide.<id>`, aucun champ de sauvegarde neuf : les anciennes parties n'ont simplement pas l'acquis)
## et ne revient plus, même dans une partie relancée.

const FREE := {"occupe": false}


## Un coach sur les données réelles, toutes les autres aides déjà acquises : seule [param id] peut paraître.
func _alone(id: String, flags: Dictionary) -> TutorialCoach:
	var coach := TutorialCoach.load_default(flags)
	for h in coach.hints:
		if str(h.id) != id:
			flags["aide." + str(h.id)] = true
	return coach


## Avance jusqu'à ce que l'aide paraisse (au plus [param seconds]) ; vrai si elle est venue.
func _until_shown(coach: TutorialCoach, id: String, context: Dictionary, seconds: float = 90.0) -> bool:
	var t := 0.0
	while t < seconds:
		coach.step(0.5, context)
		if coach.current == id:
			return true
		t += 0.5
	return false


func _check_screen(id: String, trigger: Dictionary, screen: String) -> void:
	var flags := trigger.duplicate()
	var coach := _alone(id, flags)
	assert_false(_until_shown(TutorialCoach.load_default({}), id, FREE, 120.0), "%s : rien sans son moment" % id)
	assert_true(_until_shown(coach, id, FREE), "%s paraît" % id)
	coach.observe(screen)
	assert_eq(coach.step(0.5, FREE), {"acquis": id}, "%s acquise en ouvrant l'écran" % id)
	assert_true(flags.get("aide." + id, false), "%s gardée dans la partie" % id)
	assert_false(_until_shown(TutorialCoach.load_default(flags), id, FREE, 120.0), "%s ne revient pas" % id)


func _check_seen(id: String, trigger: Dictionary) -> void:
	var flags := trigger.duplicate()
	var coach := _alone(id, flags)
	assert_false(_until_shown(TutorialCoach.load_default({}), id, FREE, 120.0), "%s : rien sans son moment" % id)
	assert_true(_until_shown(coach, id, FREE), "%s paraît" % id)
	# Lue jusqu'au bout : acquise sans rien toucher.
	var learned := false
	for i in 40:
		if coach.step(0.5, FREE).get("acquis", "") == id:
			learned = true
			break
	assert_true(learned, "%s est lue puis acquise" % id)
	assert_true(flags.get("aide." + id, false))
	assert_false(_until_shown(TutorialCoach.load_default(flags), id, FREE, 120.0), "%s ne revient pas" % id)


func _check_button(id: String, trigger: Dictionary, verb: String, offered: String = "") -> void:
	var flags := trigger.duplicate()
	var coach := _alone(id, flags)
	var other := {"occupe": false, "bouton": true, "verbe": "EXAMINER", "offert": "autre"}
	var here := {"occupe": false, "bouton": true, "verbe": verb, "offert": offered}
	assert_false(_until_shown(coach, id, other, 30.0), "%s : pas sur un autre bouton" % id)
	assert_true(_until_shown(coach, id, here, 30.0), "%s paraît sur le bouton %s" % [id, verb])
	coach.observe("action", 1.0, {"verbe": "EXAMINER", "offert": "autre"})
	assert_eq(coach.current, id, "%s : un autre bouton ne l'apprend pas" % id)
	coach.observe("action", 1.0, here)
	assert_eq(coach.step(0.5, here), {"acquis": id})
	assert_true(flags.get("aide." + id, false))
	assert_false(_until_shown(TutorialCoach.load_default(flags), id, here, 60.0), "%s ne revient pas" % id)


func test_every_new_hint_is_in_the_real_data_and_valid() -> void:
	var coach := TutorialCoach.load_default({})
	assert_eq(coach.validate(), [] as Array[String])
	for id in ["carte", "partir", "bannieres", "voile", "conseil", "bataille", "bestiaire", "chroniques", "photo"]:
		assert_false(coach.hint(id).is_empty(), "aide %s" % id)


func test_every_menu_screen_hint_matches_a_known_screen() -> void:
	for h in TutorialCoach.load_default({}).hints:
		if TutorialCoach.SCREENS.has(str(h.acquis)):
			assert_eq(str(h.ancre), "menu", "%s : l'écran s'ouvre par le menu" % h.id)


func test_map_hint_is_learned_by_opening_the_map() -> void:
	_check_screen("carte", {"voyage.carte": true}, "carte")


func test_leave_hint_on_the_map_table_button() -> void:
	_check_button("partir", {"voyage.carte": true}, "PARTIR", "table_carte")


func test_banners_hint_in_the_dawn_camp() -> void:
	_check_seen("bannieres", {"ch12.etape": "rallier"})


func test_veil_hint_on_the_veil_button() -> void:
	_check_button("voile", {"deblocage.voie.voile": true}, "VOILE", "voile")


func test_council_hint_on_the_council_button() -> void:
	_check_button("conseil", {"chapitre13.fini": true}, "OUVRIR", "conseil")


func test_battle_hint_on_the_plain() -> void:
	_check_seen("bataille", {"ch14.etape": "plaine"})


func test_bestiary_hint_learned_by_opening_it() -> void:
	_check_screen("bestiaire", {"chapitre1.fini": true}, "bestiaire")


func test_chronicles_hint_learned_by_opening_them() -> void:
	_check_screen("chroniques", {"prologue.fini": true}, "chroniques")


func test_photo_hint_learned_by_opening_it() -> void:
	_check_screen("photo", {"chapitre3.fini": true}, "photo")


func test_old_save_without_the_flags_just_sees_the_hints_once() -> void:
	# Une partie d'avant : aucun drapeau `aide.*` de ces aides. Rien ne casse, l'aide vient une fois.
	var flags := {"voyage.carte": true, "prologue.fini": true}
	var coach := _alone("carte", flags)
	flags.erase("aide.carte")
	assert_true(_until_shown(coach, "carte", FREE), "l'aide de la carte vient")


func test_a_conseil_after_the_chapter_started_stays_quiet() -> void:
	var flags := {"chapitre13.fini": true, "ch14.etape": "plaine"}
	var coach := _alone("conseil", flags)
	assert_false(_until_shown(coach, "conseil", {"occupe": false, "bouton": true, "verbe": "OUVRIR"}, 60.0))
