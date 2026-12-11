extends GutTest
## Partitions des coups ennemis (voie A, lot A3, `data/battle/partitions.json`) : un coup en
## plusieurs temps, chacun défendu à part, ses dégâts partagés ; le coup au sol ne se passe qu'en
## sautant ; la contre-attaque demande une défense parfaite de bout en bout.

const F := preload("res://tests/helpers/battle_fixture.gd")
const FOE := {"techniques": ["taillade", "vague_de_vase", "art_du_palais", "brise_garde"]}


func _foe(defense: String, id: String, seed_: int = 1) -> Dictionary:
	var b := F.duel({"pv": 5000}, FOE, seed_)
	F.give_turn(b, "ennemi")
	var hp := b.find("heros").hp
	var events := b.perform(BattleAction.make("technique", "ennemi", id, ["heros"]), defense)
	return {"battle": b, "events": events, "lost": hp - b.find("heros").hp}


func test_partitions_name_real_techniques_and_known_beats() -> void:
	var all: Dictionary = BattleDefense.partitions()["techniques"]
	assert_gt(all.size(), 10)
	for id: String in all:
		assert_true(F.catalog({}, [], []).techniques.has(id), id)
		for beat: Dictionary in all[id]:
			assert_true(String(beat["geste"]) in ["coup", "feinte", "sol"], "%s : %s" % [id, beat])
		assert_false(BattleDefense.strikes(id).is_empty(), "%s frappe au moins une fois" % id)
	assert_eq(BattleDefense.strikes("taillade"), ["coup", "coup"] as Array[String])
	assert_eq(BattleDefense.strikes("brise_garde"), ["coup"] as Array[String], "la feinte ne frappe pas")
	assert_eq(BattleDefense.strikes("frapper_garde"), ["coup"] as Array[String], "hors partition : un coup")


func test_each_beat_lands_its_share_without_defense() -> void:
	var one := _foe("", "taillade")
	assert_eq(F.of_type(one["events"], "degats").size(), 2, "deux temps, deux coups")
	# Même total qu'un coup unique, à la variance près : la moyenne sur 20 graines.
	var split := 0.0
	var whole := 0.0
	for seed_ in 20:
		split += float(_foe("", "taillade", seed_)["lost"])
		var b := F.duel({"pv": 5000}, FOE, seed_)
		F.give_turn(b, "ennemi")
		b.defense._kinds = ["coup"] as Array[String]
		var hp := b.find("heros").hp
		var tech := b.resolver.technique_for(b.find("ennemi"), "taillade")
		b.resolver._strike(b.find("ennemi"), b.find("heros"), tech, [] as Array[Dictionary])
		whole += float(hp - b.find("heros").hp)
	assert_almost_eq(split / whole, 1.0, 0.12, "partager le coup ne change pas l'équilibre")


func test_each_beat_is_defended_on_its_own() -> void:
	var r := _foe("parade,rate", "taillade")
	assert_eq(F.of_type(r["events"], "parade").size(), 1)
	assert_eq(F.of_type(r["events"], "degats").size(), 1, "le second temps porte")
	assert_eq(F.of_type(r["events"], "contre").size(), 0)


func test_ground_beat_only_yields_to_a_jump() -> void:
	assert_gt(int(_foe("esquive", "vague_de_vase")["lost"]), -1)
	var dodged := _foe("esquive,", "vague_de_vase")
	assert_eq(F.of_type(dodged["events"], "esquive").size(), 0, "on n'esquive pas une onde au sol")
	assert_gt(int(dodged["lost"]), 0)
	var jumped := _foe("saut", "vague_de_vase")
	assert_eq(int(jumped["lost"]), 0, "le saut passe l'onde")
	assert_eq(F.of_type(jumped["events"], "saut").size(), 1)
	var legacy := _foe("parade", "art_du_palais")
	assert_eq(int(legacy["lost"]), 0, "un seul résultat vaut pour tous les temps (saut au sol)")
	var wrong := _foe("saut,saut,rate", "art_du_palais")
	assert_eq(F.of_type(wrong["events"], "saut").size(), 0, "sauter un coup d'arme ne sert à rien")


func test_counter_needs_a_perfect_defense_of_every_beat() -> void:
	var full := _foe("parade_parfaite,parade_parfaite", "taillade")
	assert_eq(F.of_type(full["events"], "contre").size(), 1)
	var half := _foe("parade_parfaite,parade", "taillade")
	assert_eq(F.of_type(half["events"], "contre").size(), 0)
	var mixed := _foe("parade_parfaite,parade_parfaite,saut", "art_du_palais")
	assert_eq(F.of_type(mixed["events"], "contre").size(), 1, "le saut parfait d'une onde compte")


func test_the_journal_replays_beat_by_beat() -> void:
	var r := _foe("parade,rate", "taillade")
	var b: Battle = r["battle"]
	assert_eq(String(b.log[-1].get("defense", "")), "parade,rate")
