extends GutTest


func test_duo_meets_on_the_clip_markers_and_keeps_effects_at_their_cues() -> void:
	var source: Array = [
		{"a": 0.0, "qui": "partenaire", "geste": "incantation", "fx": ["runes"]},
		{"a": 0.35, "qui": "acteur", "geste": "estoc", "son": "foudre"},
		{"a": 0.7, "qui": "cibles", "impact": true},
		{"a": 1.3, "qui": "centre", "camera": "large"}]
	var before := source.duplicate(true)
	var beats := BattleChoreography.align(source, {0: 0.93, 1: 0.6}, 2.0)
	var hit: Dictionary = beats.filter(func(b: Dictionary) -> bool: return b.get("impact", false))[0]
	assert_almost_eq(hit.a, 0.95, 0.001)
	for b in beats:
		if b.get("geste", "") == "incantation":
			assert_almost_eq(float(b.a) + 0.93, hit.a, 0.001)
		if b.get("geste", "") == "estoc":
			assert_almost_eq(float(b.a) + 0.6, hit.a, 0.001)
		if b.has("fx"):
			assert_eq(b.a, 0.0, "les runes de préparation ne deviennent pas un effet d'impact")
	assert_eq(source, before, "données d'origine intactes, réutilisables par l'action suivante")


func test_only_the_post_contact_recovery_is_compressed_to_fit_the_limit() -> void:
	var beats := BattleChoreography.align([
		{"a": 0.6, "qui": "acteur", "geste": "estoc"},
		{"a": 0.9, "qui": "cibles", "impact": true},
		{"a": 1.2, "qui": "cibles", "fx": ["trainee"]},
		{"a": 1.7, "qui": "centre", "camera": "large"}], {0: 0.7}, 2.0)
	assert_almost_eq(beats[0].a, 0.6, 0.001)
	assert_almost_eq(beats[1].a, 1.3, 0.001)
	assert_almost_eq(beats[-1].a, 2.0, 0.001)
	assert_gt(beats[2].a, beats[1].a)
	assert_lt(beats[2].a, beats[3].a)


func test_no_impact_or_no_contact_keeps_the_authored_timeline() -> void:
	var source: Array = [{"a": 0.0, "qui": "acteur", "geste": "cri"},
		{"a": 0.7, "qui": "cibles", "impact": true}]
	assert_eq(BattleChoreography.align(source, {}, 2.0), source)
	assert_eq(BattleChoreography.align(source.slice(0, 1), {0: 0.12}, 2.0), source.slice(0, 1))


func test_all_authored_linked_scenes_can_align_contacts_without_exceeding_the_limit() -> void:
	var staging := BattleStaging.shared()
	var durations := {"incantation": 0.93, "estoc": 0.7, "bond": 0.7,
		"charge_longue": 0.7, "fantome": 0.2}
	for id: String in staging.data.liees:
		var scene := staging.linked(id)
		if not scene.has("temps"):
			continue
		var source: Array = scene.temps
		var hit := INF
		for beat: Dictionary in source:
			if beat.get("impact", false):
				hit = minf(hit, float(beat.a))
		var last := {}
		for i in source.size():
			var b: Dictionary = source[i]
			if float(b.a) <= hit and durations.has(b.get("geste", "")):
				last[String(b.qui)] = i
		var contacts := {}
		for i: int in last.values():
			contacts[i] = durations[source[i].geste]
		var aligned := BattleChoreography.align(source, contacts, 2.0)
		assert_lte(BattleStaging.scene_length({"temps": aligned}), 2.0, id)
		var impacts := aligned.filter(func(b: Dictionary) -> bool: return b.get("impact", false))
		assert_eq(impacts.size(), 1, id)
		for who: String in last:
			var original: Dictionary = source[last[who]]
			var gestures := aligned.filter(func(b: Dictionary) -> bool:
				return b.get("qui", "") == who and b.get("geste", "") == original.geste)
			assert_false(gestures.is_empty(), id)
			assert_almost_eq(float(gestures[-1].a) + float(durations[original.geste]),
				float(impacts[0].a), 0.001, id + " : " + who)
