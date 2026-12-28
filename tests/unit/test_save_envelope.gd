extends GutTest
## Enveloppe de sauvegarde : somme FNV-1a, aller-retour, détection des altérations.


func test_fnv1a_known_vectors() -> void:
	assert_eq(SaveEnvelope.fnv1a(""), "811c9dc5")
	assert_eq(SaveEnvelope.fnv1a("a"), "e40c292c")
	assert_eq(SaveEnvelope.fnv1a("foobar"), "bf9cf968")


func test_round_trip_keeps_payload() -> void:
	var payload := {"place": "salle_du_trone", "position": [0.1, 2, -7.296656608581543],
		"flags": {"a": true, "b": 3, "c": "texte é"}, "play_time": 12.5}
	var opened := SaveEnvelope.unwrap(SaveEnvelope.wrap(payload, 1))
	assert_true(opened.ok, opened.error)
	assert_eq(opened.version, 1)
	assert_eq(opened.payload.place, "salle_du_trone")
	assert_eq(opened.payload.position[2], -7.296656608581543, "pleine précision des flottants")
	assert_eq(opened.payload.flags.c, "texte é")


func test_round_trip_is_stable_after_rewrite() -> void:
	var text := SaveEnvelope.wrap({"x": 1, "y": [0.30000000000000004]}, 1)
	var again := SaveEnvelope.wrap(SaveEnvelope.unwrap(text).payload, 1)
	assert_eq(again, text, "relire puis réécrire donne le même fichier")


func test_tampered_payload_is_rejected() -> void:
	var text := SaveEnvelope.wrap({"play_time": 10}, 1)
	var opened := SaveEnvelope.unwrap(text.replace("10", "99"))
	assert_false(opened.ok)
	assert_eq(opened.error, "somme de contrôle fausse")


func test_bad_files_are_rejected_with_reason() -> void:
	assert_eq(SaveEnvelope.unwrap("").error, "fichier vide")
	assert_eq(SaveEnvelope.unwrap("{pas du json").error, "JSON illisible")
	assert_eq(SaveEnvelope.unwrap('{"format":"autre"}').error, "format inconnu")
	assert_eq(SaveEnvelope.unwrap('{"format":"trone-vacant","version":0}').error, "version invalide")
	assert_eq(SaveEnvelope.unwrap('{"format":"trone-vacant","version":1.5}').error, "version invalide")
	assert_eq(SaveEnvelope.unwrap('{"format":"trone-vacant","version":1}').error, "contenu absent")

func test_a_real_near_zero_world_coordinate_survives_write_and_read() -> void:
	var point := Vector3(5.0526703135078635e-17, 15, -65.93421173095703)
	var opened := SaveEnvelope.unwrap(SaveEnvelope.wrap({"position":[point.x,point.y,point.z],"xp":97750},8))
	assert_true(opened.ok, "coordonnée issue du parcours QA : " + str(opened.error))
	if not opened.ok:return
	assert_eq(GameState.from_dict(opened.payload).position,point,"aucun arrondi manuel de la position")
	assert_eq(int(opened.payload.xp),97750)

func test_sealing_the_root_does_not_change_a_nested_checksum_or_text() -> void:
	var payload := {"checksum":"00000000","text":'"checksum": "00000000"',"nested":{"checksum":"00000000"}}
	var opened := SaveEnvelope.unwrap(SaveEnvelope.wrap(payload,8))
	assert_true(opened.ok)
	assert_eq(opened.payload,payload)
