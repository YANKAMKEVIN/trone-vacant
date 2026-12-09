extends GutTest
## Effets : Brûlure, Paralysie, Ralenti, Armure brisée, Bouclier, Voilé, Lié, Protégé, Purifié,
## Riposte. Trois tours au plus, une icône et un mot chacun.

const F := preload("res://tests/helpers/battle_fixture.gd")

var events: Array[Dictionary] = []


func before_each() -> void:
	events = []


## Joue les tours jusqu'à celui de [param uid] (les autres défendent).
func _until_turn_of(b: Battle, uid: String) -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for i in 20:
		all.append_array(b.next_turn())
		if b.current == null or b.current.uid == uid:
			return all
		all.append_array(b.perform(BattleAction.make("defendre", b.current.uid)))
	return all


func test_burn_eats_six_percent_for_three_turns() -> void:
	var b := F.duel()
	var foe := b.find("ennemi")
	b.status.apply(b.find("heros"), foe, "brulure", 1.0, events)
	var hp: Array[int] = []
	for i in 4:
		_until_turn_of(b, "ennemi")
		hp.append(foe.hp)
		b.perform(BattleAction.make("defendre", "ennemi"))
	assert_eq(hp, [188, 176, 164, 164] as Array[int], "12 PV par tour, trois tours")
	assert_false(foe.has_effect("brulure"))


func test_paralysis_skips_a_turn_then_grants_immunity() -> void:
	var b := F.duel()
	var foe := b.find("ennemi")
	assert_true(b.status.apply(b.find("heros"), foe, "paralysie", 1.0, events))
	var played := _until_turn_of(b, "ennemi")
	assert_eq(F.of_type(played, "paralyse").size(), 1, "son tour est perdu")
	assert_false(foe.has_effect("paralysie"))
	assert_false(b.status.apply(b.find("heros"), foe, "paralysie", 1.0, events), "immunité")
	foe.turns_since_paralysis = 2
	assert_true(b.status.apply(b.find("heros"), foe, "paralysie", 1.0, events),
		"de nouveau possible après deux tours joués")


func test_broken_armour_lasts_three_of_its_turns() -> void:
	var b := F.duel()
	var foe := b.find("ennemi")
	b.status.apply(b.find("heros"), foe, "armure_brisee", 1.0, events)
	assert_almost_eq(foe.defense(b.catalog), 12.0, 1e-6)
	for i in 3:
		_until_turn_of(b, "ennemi")
		assert_true(foe.has_effect("armure_brisee"))
		b.perform(BattleAction.make("defendre", "ennemi"))
	assert_false(foe.has_effect("armure_brisee"))


func test_shield_absorbs_and_lightning_pierces() -> void:
	var b := F.duel({"armes": ["lance"]})
	var foe := b.find("ennemi")
	b.status.apply(null, foe, "bouclier", 1.0, events, {"amount": 50})
	var hit := F.act(b, "technique", "heros", "frapper_lance", ["ennemi"])
	var dmg: Dictionary = F.of_type(hit, "degats")[0]
	assert_eq(int(dmg["absorbe"]), 50)
	assert_eq(foe.hp, 200 - int(dmg["montant"]))
	assert_false(foe.has_effect("bouclier"), "Bouclier épuisé")
	b.status.apply(null, foe, "bouclier", 1.0, events, {"amount": 500})
	b.find("heros").imprint = "foudre"
	b.catalog.imprints["foudre"]["chance"] = 0.0
	var pierced := F.act(b, "technique", "heros", "frapper_lance", ["ennemi"])
	assert_eq(int(F.of_type(pierced, "degats")[0]["absorbe"]), 0, "la Foudre traverse")


func test_veiled_cannot_be_targeted_and_hits_harder_once() -> void:
	var c := F.catalog({"heros": F.profile({"armes": ["lance"]}), "ami": F.profile(),
		"ennemi": F.profile()}, [{"id": "heros"}, {"id": "ami"}], [{"id": "ennemi"}])
	var b := Battle.create(c, "test", 3)
	b.start()
	var hero := b.find("heros")
	b.status.apply(hero, hero, "voile", 1.0, events)
	var refused := F.act(b, "technique", "ennemi", "frapper_garde", ["heros"])
	assert_eq(refused[0]["raison"], "Cible hors d'atteinte.")
	var tech := b.catalog.technique("frapper_lance")
	var boosted := BattleFormula.damage(c, hero, b.find("ennemi"), tech, b.rng, true)
	assert_eq(int(boosted["amount"]), 90, "+50 %")
	F.act(b, "technique", "heros", "frapper_lance", ["ennemi"])
	assert_false(hero.has_effect("voile"), "jusqu'à sa prochaine action")


func test_linked_enemies_share_the_blow() -> void:
	var c := F.catalog({"heros": F.profile({"techniques": ["lien"], "armes": ["lance"]}),
		"ennemi": F.profile()}, [{"id": "heros"}], [{"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	F.act(b, "technique", "heros", "lien", ["ennemi#1", "ennemi#2"])
	assert_eq(b.find("ennemi#1").effects["lie"]["partner"], "ennemi#2")
	b.catalog.rules["critique"]["chance"] = 0.0
	b.catalog.rules["variation"] = 0.0
	F.act(b, "technique", "heros", "frapper_lance", ["ennemi#1"])
	assert_eq(b.find("ennemi#1").hp, 140)
	assert_eq(b.find("ennemi#2").hp, 170, "la moitié du coup")


func test_guard_protects_the_weakest_ally() -> void:
	var c := F.catalog({"kame": F.profile({"postures": ["garde", "assaut"]}), "ami": F.profile(),
		"ennemi": F.profile()}, [{"id": "kame", "posture": "garde"}, {"id": "ami"}],
		[{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	b.catalog.rules["critique"]["chance"] = 0.0
	b.catalog.rules["variation"] = 0.0
	assert_true(b.find("ami").has_effect("protege"))
	var hit := F.act(b, "technique", "ennemi", "frapper_garde", ["ami"])
	assert_eq(F.of_type(hit, "protection").size(), 1)
	assert_eq(b.find("ami").hp, 200, "Kamé prend le coup")
	assert_eq(b.find("kame").hp, 200 - 37, "défense 26 et −30 % : 100 × 30 ÷ 56 × 0,7")
	F.act(b, "posture", "kame", "assaut")
	assert_false(b.find("ami").has_effect("protege"), "plus de Garde, plus de protection")


func test_purify_removes_only_negative_effects() -> void:
	var b := F.duel({"techniques": []})
	var hero := b.find("heros")
	b.status.apply(null, hero, "brulure", 1.0, events)
	b.status.apply(null, hero, "ralenti", 1.0, events)
	b.status.apply(null, hero, "bouclier", 1.0, events, {"amount": 10})
	b.items["remede"] = 1
	F.act(b, "objet", "heros", "remede", ["heros"])
	assert_eq(hero.effects.keys(), ["bouclier"])


func test_riposte_answers_the_next_blow_once() -> void:
	var b := F.duel({"armes": ["sabre"], "techniques": ["riposte"]})
	F.act(b, "technique", "heros", "riposte")
	assert_true(b.find("heros").has_effect("riposte"))
	var hit := F.act(b, "technique", "ennemi", "frapper_garde", ["heros"])
	assert_eq(F.of_type(hit, "riposte").size(), 1)
	assert_lt(b.find("ennemi").hp, 200)
	var again := F.act(b, "technique", "ennemi", "frapper_garde", ["heros"])
	assert_eq(F.of_type(again, "riposte").size(), 0, "une seule fois")
