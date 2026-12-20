extends GutTest
## Sous-titres des sons importants ([SoundCaptions], `data/audio/legendes.json`) : une mention par
## son qui compte, seulement si le réglage « Sous-titres » est tenu, avec un délai de grâce pour ne
## pas se répéter. Aucun son ni écran : le récepteur est un enregistreur.

var shown: Array[String] = []
var durations: Array[float] = []
var now: float = 0.0
var on: bool = true


func before_each() -> void:
	shown.clear()
	durations.clear()
	now = 0.0
	on = true
	SoundCaptions.reset()
	SoundCaptions.sink = func(text: String, seconds: float) -> void:
		shown.append(text)
		durations.append(seconds)
	SoundCaptions.clock = func() -> float: return now
	SoundCaptions.enabled = func() -> bool: return on
	SoundCues.sink = func(_id: String) -> void: pass


func after_each() -> void:
	SoundCaptions.sink = Callable()
	SoundCaptions.clock = Callable()
	SoundCaptions.enabled = Callable()
	SoundCues.sink = Callable()
	SoundCaptions.reset()


func test_every_captioned_sound_exists_and_has_a_text() -> void:
	var catalog := AudioCatalog.load_default()
	for id: String in SoundCaptions.data().sons:
		assert_false(catalog.sound(id).is_empty(), "son inconnu : %s" % id)
		var legend := SoundCaptions.legend_of(id)
		assert_ne(SoundCaptions.text_of(legend), "", "légende sans texte : %s" % legend)


func test_the_important_sounds_are_captioned() -> void:
	for id in ["cloche_alerte", "porte_bois_ouvrir", "porte_pierre_grande", "scelle_ouvre", "pont_levis"]:
		assert_ne(SoundCaptions.legend_of(id), "", id)
	assert_ne(SoundCaptions.text_of("pas_garde"), "", "les pas d'un garde proche")
	assert_eq(SoundCaptions.legend_of("pas_terre"), "", "les pas de Kamé ne sont pas sous-titrés")


func test_a_cue_shows_its_caption_with_its_duration() -> void:
	assert_true(SoundCues.play("cloche_alerte"))
	assert_eq(shown, ["La cloche d'alerte sonne"] as Array[String])
	assert_gt(durations[0], 1.0)


func test_a_door_heard_between_two_places_is_captioned() -> void:
	assert_true(SoundCues.play_door("jardins_fleuve", "maison_soins", "ouvrir"))
	assert_eq(shown, ["Une porte s'ouvre"] as Array[String])


func test_nothing_when_the_setting_is_off() -> void:
	on = false
	assert_false(SoundCaptions.announce("alerte"))
	assert_true(SoundCues.play("cloche_alerte"), "le son joue quand même")
	assert_eq(shown, [] as Array[String])


func test_the_same_caption_waits_for_its_grace_delay() -> void:
	assert_true(SoundCaptions.announce("alerte"))
	now = 1.0
	assert_false(SoundCaptions.announce("alerte"), "trop tôt")
	assert_true(SoundCaptions.announce("porte_ouvre"), "une autre légende passe")
	now = 3.5
	assert_true(SoundCaptions.announce("alerte"))
	assert_eq(shown.size(), 3)


func test_unknown_legend_or_sound_shows_nothing() -> void:
	assert_false(SoundCaptions.announce("inconnue"))
	assert_false(SoundCaptions.announce_sound("pas_terre"))
	assert_eq(shown, [] as Array[String])


func test_no_receiver_no_error() -> void:
	SoundCaptions.sink = Callable()
	assert_false(SoundCaptions.announce("alerte"))
	assert_true(SoundCues.play("cloche_alerte"))
