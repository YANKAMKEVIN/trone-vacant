extends GutTest
## Voix de la faune ambiante (lot F3, [FaunaCalls]) : cris de loin en loin, gestes entendus,
## portée, voix simultanées et silences, sans hasard ; et les données réelles bien formées.

const SOURCE := {
	"portee_m": 40.0,
	"simultanees": 2,
	"ecart_s": 1.0,
	"attente_s": [1.0, 1.0],
	"evenements": {"bete": ["cri", "fuite", "plonge", "remonte"], "vol": ["cri"],
		"volee": ["cri", "envol"], "poissons": ["saut"]},
	"sons": {
		"rapace": {"fichier": "res://a.ogg", "volume_db": -6.0, "duree_s": 5.0},
		"ailes": {"fichier": "res://b.ogg", "volume_db": -10.0, "duree_s": 0.4},
	},
	"especes": {
		"aigle": {"cri": {"son": "rapace", "intervalle_s": [10.0, 10.0], "portee_m": 60.0}},
		"choucas": {"envol": {"son": "ailes", "hauteur": 2.0}},
		"singe": {"fuite": {"son": "ailes"}},
	},
}


func _calls() -> FaunaCalls:
	return FaunaCalls.create(7, SOURCE)


## Fait tourner [param calls] pendant [param seconds] s ; rend les voix jouées.
func _run(calls: FaunaCalls, seconds: float, seen: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var t := 0.0
	while t < seconds:
		out.append_array(calls.step(0.1, seen))
		t += 0.1
	return out


func test_mute_species_are_not_kept() -> void:
	var calls := _calls()
	calls.add(0, "aigle", "vol")
	calls.add(1, "belier", "bete")
	calls.add(2, "choucas", "volee")
	assert_true(calls.bodies.has(0))
	assert_false(calls.bodies.has(1), "le bélier n'a pas de voix")
	assert_true(calls.bodies.has(2))
	assert_true(is_inf(float(calls.bodies[2].cri)), "un choucas n'a pas de cri, seulement l'envol")


func test_a_cry_comes_back_at_its_interval_within_reach() -> void:
	var calls := _calls()
	calls.add(0, "aigle", "vol")
	var heard := _run(calls, 40.0, {0: {"distance": 50.0}})
	assert_between(heard.size(), 3, 4, "un cri toutes les 10 s, le premier décalé")
	assert_eq(String(heard[0].son), "rapace")
	assert_eq(String(heard[0].evenement), "cri")
	assert_almost_eq(float(heard[0].duree_s), 5.0, 0.001)


func test_no_cry_out_of_reach_or_when_muted() -> void:
	var calls := _calls()
	calls.add(0, "aigle", "vol")
	assert_eq(_run(calls, 40.0, {0: {"distance": 61.0}}).size(), 0, "trop loin")
	assert_eq(_run(calls, 40.0, {0: {"distance": 5.0, "muet": true}}).size(), 0, "muet")
	assert_eq(_run(calls, 40.0, {}).size(), 0, "corps absent")


func test_events_play_once_with_their_pitch() -> void:
	var calls := _calls()
	calls.add(0, "choucas", "volee")
	var heard := calls.step(0.1, {0: {"distance": 10.0, "evenements": ["envol"]}})
	assert_eq(heard.size(), 1)
	assert_eq(String(heard[0].evenement), "envol")
	assert_almost_eq(float(heard[0].hauteur), 2.0, 0.001)
	assert_almost_eq(float(heard[0].duree_s), 0.2, 0.001, "plus aigu, plus court")
	assert_eq(calls.step(0.1, {0: {"distance": 10.0}}).size(), 0, "pas de répétition")
	assert_eq(calls.step(0.1, {0: {"distance": 10.0, "evenements": ["fuite"]}}).size(), 0,
		"un choucas ne détale pas")


func test_voices_are_capped_and_spaced() -> void:
	var calls := _calls()
	for i in 4:
		calls.add(i, "choucas", "volee")
	var all := {}
	for i in 4:
		all[i] = {"distance": 5.0, "evenements": ["envol"]}
	assert_eq(calls.step(0.1, all).size(), 1, "un silence entre deux voix")
	calls.step(1.1, {})
	assert_eq(calls.step(0.1, all).size(), 1)
	# Deux longues voix en cours : la troisième attend qu'une se termine.
	var slow := FaunaCalls.create(1, SOURCE)
	slow.gap = 0.0
	for i in 3:
		slow.add(i, "aigle", "vol")
		slow.bodies[i].cri = 0.0
	var near := {0: {"distance": 1.0}, 1: {"distance": 1.0}, 2: {"distance": 1.0}}
	assert_eq(slow.step(0.01, near).size(), 2, "au plus deux voix à la fois")
	assert_eq(slow.step(0.01, near).size(), 0)
	assert_eq(_run(slow, 7.0, near).size(), 1, "la troisième passe quand une voix finit")


func test_same_seed_same_calls() -> void:
	var a := FaunaCalls.create(42, SOURCE)
	var b := FaunaCalls.create(42, SOURCE)
	a.add(0, "aigle", "vol")
	b.add(0, "aigle", "vol")
	assert_eq(float(a.bodies[0].cri), float(b.bodies[0].cri))


func test_events_from_state_changes() -> void:
	var S := FaunaMind.State
	assert_eq(FaunaCalls.event_between("bete", S.GRAZE, S.FLEE), "fuite")
	assert_eq(FaunaCalls.event_between("bete", S.CALM, S.DIVE), "plonge")
	assert_eq(FaunaCalls.event_between("bete", S.DIVE, S.GRAZE), "remonte")
	assert_eq(FaunaCalls.event_between("bete", S.FLEE, S.CALM), "")
	assert_eq(FaunaCalls.event_between("volee", FlockMind.State.PERCHED, FlockMind.State.FLYING), "envol")
	assert_eq(FaunaCalls.event_between("volee", FlockMind.State.FLYING, FlockMind.State.LANDING), "")
	assert_eq(FaunaCalls.event_between("poissons", 2, 3), "saut")
	assert_eq(FaunaCalls.event_between("poissons", 3, 3), "")


func test_ambience_shots_carried_by_a_visible_beast_are_dropped() -> void:
	var source := {"ponctuels": {"rapace": {"fichier": "res://a.ogg"}, "tonnerre": {"fichier": "res://t.ogg"}}}
	var calls := _calls()
	var files := calls.files(["aigle", "belier"])
	assert_eq(files, ["res://a.ogg"] as Array[String])
	assert_eq(AmbienceMix.without_files(["rapace", "tonnerre"], files, source),
		["tonnerre"] as Array[String])


func test_real_voices_use_sounds_already_in_the_game() -> void:
	var data := FaunaCalls.data()
	var species: Dictionary = FaunaCatalog.shared().species
	var events: Dictionary = data.evenements
	for id: String in data.sons:
		var path := String(data.sons[id].fichier)
		assert_true(ResourceLoader.exists(path), "%s : %s" % [id, path])
	for sid: String in data.especes:
		assert_true(species.has(sid), "espèce connue : " + sid)
		var kind := String((species.get(sid, {}) as Dictionary).get("genre", ""))
		for event: String in data.especes[sid]:
			assert_has(events.get(kind, []), event, "%s (%s) : %s" % [sid, kind, event])
			assert_true(data.sons.has(String(data.especes[sid][event].son)), sid)
	var calls := FaunaCalls.create(1)
	assert_false(calls.voice("aigle", "cri").is_empty(), "l'aigle crie")
	assert_true(calls.voice("belier", "cri").is_empty(), "le bélier reste muet")
