extends GutTest
## Rythme du texte des dialogues : pause après une fin de phrase ou une virgule, rien dans un
## nombre ni sans texte connu, et jamais plus lent que la vitesse de base entre deux ponctuations.


func test_a_full_stop_leaves_a_pause_before_the_next_sentence() -> void:
	var text := "Non. Oui"
	var times := Typewriter.reveal_times(text, 10.0)
	assert_eq(times.size(), text.length())
	assert_almost_eq(times[2], 0.3, 0.0001, "« Non » à la vitesse de base")
	assert_almost_eq(times[3], 0.4, 0.0001, "le point s'écrit")
	assert_almost_eq(times[4], 0.5 + Typewriter.PAUSE_STOP, 0.0001, "l'espace attend la pause")


func test_a_comma_pauses_less_than_a_full_stop() -> void:
	var times := Typewriter.reveal_times("Alma, vite", 10.0)
	assert_almost_eq(times[5] - times[4], 0.1 + Typewriter.PAUSE_COMMA, 0.0001)
	assert_lt(Typewriter.PAUSE_COMMA, Typewriter.PAUSE_STOP)


func test_a_decimal_point_and_the_end_of_the_line_do_not_pause_in_the_middle() -> void:
	var times := Typewriter.reveal_times("a 3.5 b", 10.0)
	for i in range(1, times.size()):
		assert_almost_eq(times[i] - times[i - 1], 0.1, 0.0001, "pas de pause dans 3.5")


func test_ellipsis_pauses_once_at_its_end() -> void:
	var times := Typewriter.reveal_times("Attends... Non", 10.0)
	assert_almost_eq(times[8] - times[7], 0.1, 0.0001, "pas entre les trois points")
	assert_almost_eq(times[9] - times[8], 0.1, 0.0001)
	assert_almost_eq(times[10] - times[9], 0.1 + Typewriter.PAUSE_STOP, 0.0001, "après le dernier")


func test_writer_with_text_follows_the_pauses_and_still_finishes() -> void:
	var writer := Typewriter.new(10.0)
	var text := "Non. Oui"
	writer.restart(text.length(), text)
	writer.step(0.45)
	assert_eq(writer.visible(), 4, "« Non. » écrit, la pause commence")
	writer.step(0.2)
	assert_eq(writer.visible(), 4, "pendant la pause rien de plus")
	writer.step(0.1)
	assert_eq(writer.visible(), 5, "la pause finie, le texte reprend")
	writer.step(2.0)
	assert_true(writer.is_done())
	assert_eq(writer.visible(), text.length())


func test_tap_still_completes_the_line_during_a_pause() -> void:
	var writer := Typewriter.new(10.0)
	var text := "Non. Oui"
	writer.restart(text.length(), text)
	writer.step(0.45)
	assert_false(writer.tap(), "le toucher achève la ligne")
	assert_eq(writer.visible(), text.length())
	assert_true(writer.tap())


func test_without_text_the_speed_stays_fixed() -> void:
	var writer := Typewriter.new(45.0)
	writer.restart(90)
	writer.step(1.0)
	assert_eq(writer.visible(), 45)


func test_the_pauses_stay_short_for_a_real_dialogue_line() -> void:
	var text := "Fouillez chaque chambre ! La maison du Fleuve est tombée, l'Aube sera la suivante !"
	var times := Typewriter.reveal_times(text, 45.0)
	var base := text.length() / 45.0
	assert_lt(times[-1] - base, 0.6, "la ligne n'est pas ralentie de plus d'une demi-seconde")
