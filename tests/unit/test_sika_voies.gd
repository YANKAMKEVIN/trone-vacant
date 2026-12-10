extends GutTest
## Les voies de Sika (dossier 02, sections 2 et 7) : aucune n'existe avant son fragment de
## mémoire, la Foudre reste fermée jusqu'au chapitre 11, le Recueillement baisse le coût de 10.

const AFTER_PROLOGUE: Dictionary = {"prologue.fini": true}


func _battle(flags: Dictionary) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), "essai_source", 3)
	b.locked = Unlocks.locked(flags)
	b.start()
	return b


func _sika(b: Battle) -> Combatant:
	for c in b.fighters:
		if c.base_id == "sika":
			return c
	return null


func test_no_voie_before_its_fragment() -> void:
	var b := _battle(AFTER_PROLOGUE)
	var sika := _sika(b)
	for id in ["soin", "vision", "rempart", "voile", "lien", "foudre"]:
		assert_eq(b.rules.technique_reason(sika, id), "Pas encore appris.", id)
	assert_eq(BattleMenu.new(b).entries(sika, "techniques"), [] as Array[Dictionary],
		"le menu des voies est vide")


func test_a_fragment_opens_its_voie_only() -> void:
	var flags := AFTER_PROLOGUE.duplicate()
	flags["deblocage.voie.soin"] = true
	var b := _battle(flags)
	var sika := _sika(b)
	sika.energy = 100
	assert_eq(b.rules.technique_reason(sika, "soin"), "")
	assert_eq(b.rules.technique_reason(sika, "vision"), "Pas encore appris.")
	var ids := BattleMenu.new(b).entries(sika, "techniques").map(func(e: Dictionary) -> String: return e["id"])
	assert_eq(ids, ["soin"])


func test_foudre_stays_locked_until_chapter_11() -> void:
	var flags := AFTER_PROLOGUE.duplicate()
	for v in ["soin", "vision", "rempart"]:
		flags["deblocage.voie." + v] = true
	flags["chapitre3.fini"] = true
	flags["chapitre4.fini"] = true
	assert_has(Unlocks.locked(flags), "voie.foudre")
	assert_does_not_have(Unlocks.locked(flags), "voie.soin")


func test_the_prologue_keeps_its_combat() -> void:
	assert_does_not_have(Unlocks.locked({}), "voie.soin", "rien n'est fermé avant la fin du prologue")


func test_recueillement_lowers_the_cost_by_10() -> void:
	var flags := AFTER_PROLOGUE.duplicate()
	flags["deblocage.voie.soin"] = true
	var b := _battle(flags)
	b.next_turn()
	while b.current != null and b.current.base_id != "sika":
		b.perform(BattleAI.new(b, 1).choose())
		b.next_turn()
	var sika := _sika(b)
	assert_eq(b.current, sika)
	if not b.focused:
		pending("Sika a déjà été touchée avant son premier tour avec cette graine")
		return
	var full := int(BattleCatalog.shared().technique("soin")["cout"])
	assert_eq(b.rules.cost_of(sika, "soin"), full - 10, "aucun coup subi depuis son dernier tour")
