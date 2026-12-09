extends GutTest
## Formule des dégâts : puissance × attaque ÷ (attaque + défense) × multiplicateurs plafonnés.

const F := preload("res://tests/helpers/battle_fixture.gd")

var rng := RandomNumberGenerator.new()


func _expected(b: Battle, tech: Dictionary, attacker: String = "heros",
		target: String = "ennemi") -> int:
	return int(BattleFormula.damage(b.catalog, b.find(attacker), b.find(target), tech, rng,
		true)["amount"])


func test_physical_hit_uses_force_against_defense() -> void:
	var b := F.duel()
	assert_eq(_expected(b, {"puissance": 100, "stat": "force"}), 60, "100 × 30 ÷ (30 + 20)")


func test_spirit_hit_uses_spirit_against_will() -> void:
	var b := F.duel({}, {"stats": {"volonte": 10, "defense": 90}})
	assert_eq(_expected(b, {"puissance": 100, "stat": "esprit"}), 75, "100 × 30 ÷ (30 + 10)")


func test_ignore_defense() -> void:
	var b := F.duel({}, {"stats": {"defense": 30}})
	assert_eq(_expected(b, {"puissance": 100, "ignore_defense": 0.5}), 67, "défense 30 → 15")


func test_weakness_resistance_and_cap() -> void:
	var b := F.duel({}, {"faiblesses": ["foudre"], "resistances": ["feu"]})
	assert_eq(_expected(b, {"puissance": 100, "element": "foudre"}), 90, "× 1,5")
	assert_eq(_expected(b, {"puissance": 100, "element": "feu"}), 30, "× 0,5")
	b.find("heros").posture = "assaut"
	b.find("heros").effects["voile"] = {"turns": 0}
	assert_eq(_expected(b, {"puissance": 100, "element": "foudre"}), 169,
		"Assaut, faiblesse et Voilé se multiplient : 60 × 1,25 × 1,5 × 1,5")
	b.catalog.rules["mult_max"] = 2.0
	assert_eq(_expected(b, {"puissance": 100, "element": "foudre"}), 120, "plafond × 2")


func test_posture_defend_and_broken_armour() -> void:
	var b := F.duel()
	var foe := b.find("ennemi")
	foe.defending = true
	assert_eq(_expected(b, {"puissance": 100}), 30, "DÉFENDRE : −50 %")
	foe.defending = false
	foe.effects["armure_brisee"] = {"turns": 3}
	assert_eq(_expected(b, {"puissance": 100}), 71, "défense 20 → 12 : 100 × 30 ÷ 42")
	foe.effects.clear()
	foe.posture = "garde"
	assert_eq(_expected(b, {"puissance": 100}), 54, "Garde : défense × 1,3")


func test_kings_breath_is_every_ordinary_enemys_weakness() -> void:
	var b := F.duel({"armes": ["lance"]}, {"ordinaire": true})
	var hero := b.find("heros")
	hero.imprint = "souffle_du_roi"
	var tech := b.catalog.technique("frapper_lance")
	assert_eq(_expected(b, tech), roundi(60 * 1.2 * 1.5), "+20 % et faiblesse")
	b.find("ennemi").ordinary = false
	assert_eq(_expected(b, tech), 72, "un ennemi de l'histoire : +20 % seulement")


func test_variation_and_critical_rate() -> void:
	var b := F.duel()
	var crits := 0
	var tech := {"puissance": 100}
	for i in 4000:
		var hit := BattleFormula.damage(b.catalog, b.find("heros"), b.find("ennemi"), tech, rng)
		if hit["crit"]:
			crits += 1
			assert_between(int(hit["amount"]), 85, 95)
		else:
			assert_between(int(hit["amount"]), 57, 63, "± 5 %")
	assert_between(crits, 140, 260, "≈ 5 % de critiques")


func test_minimum_one_damage() -> void:
	var b := F.duel({"stats": {"force": 1}}, {"stats": {"defense": 999}})
	assert_eq(_expected(b, {"puissance": 1}), 1)


func test_heal_and_shield_scale_with_spirit() -> void:
	var b := F.duel()
	var hero := b.find("heros")
	assert_eq(BattleFormula.restore(b.catalog, hero, hero, 90.0), 45, "90 × 30 ÷ (30 + 30)")
	hero.imprint = "eau"
	assert_eq(BattleFormula.restore(b.catalog, hero, hero, 90.0), 54, "Eau : soins reçus +20 %")
	assert_eq(BattleFormula.restore(b.catalog, hero, hero, 90.0, false), 45, "Bouclier : sans")


func test_will_shortens_effects_from_a_weaker_mind() -> void:
	var b := F.duel({"stats": {"esprit": 10}}, {"stats": {"volonte": 40}})
	var turns := BattleFormula.effect_turns(b.catalog, b.find("heros"), b.find("ennemi"), "ralenti")
	assert_eq(turns, 2, "Volonté 40 > Esprit 10 × 1,25")
	b.find("heros").stats["esprit"] = 40
	assert_eq(BattleFormula.effect_turns(b.catalog, b.find("heros"), b.find("ennemi"), "ralenti"), 3)
