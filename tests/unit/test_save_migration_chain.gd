extends GutTest
## Chaîne de migrations : chaque sauvegarde témoin d'une ancienne version monte jusqu'à la version
## courante, se réécrit, se relit à l'identique et ne casse pas sur un contenu abîmé.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")
const DIR := "res://tests/fixtures/save/"
const PATH := "user://test_chaine.json"

var fs: MemoryFs


func before_each() -> void:
	fs = MemoryFs.new()


func _raw(version: int) -> String:
	return FileAccess.get_file_as_string(DIR + "v%d.json" % version)


func test_each_fixture_declares_the_version_of_its_name() -> void:
	for version in range(1, SaveMigrations.CURRENT + 1):
		var opened := SaveEnvelope.unwrap(_raw(version))
		assert_true(opened.ok, "v%d : %s" % [version, opened.error])
		assert_eq(opened.version, version, "v%d.json porte sa version" % version)


func test_each_fixture_rewrites_and_rereads_identically() -> void:
	for version in range(1, SaveMigrations.CURRENT + 1):
		fs.files[PATH] = _raw(version)
		var system := SaveSystem.new(PATH, fs)
		var state := GameState.from_dict(system.read())
		assert_eq(system.last_status, OK, "v%d lue" % version)
		assert_eq(system.read_version, version)
		assert_eq(system.write(state.to_dict()), OK, "v%d réécrite" % version)
		var again := SaveSystem.new(PATH, fs)
		var reread := again.read()
		assert_eq(again.read_version, SaveMigrations.CURRENT, "v%d réécrite en version courante" % version)
		assert_eq(SaveCheck.differences(state.to_dict(), reread), [] as Array[String], "v%d relue" % version)
		assert_eq(SaveCheck.differences(state.to_dict(), GameState.from_dict(reread).to_dict()),
			[] as Array[String], "v%d : une seconde génération ne change rien" % version)


func test_migration_never_changes_its_input() -> void:
	for version in range(1, SaveMigrations.CURRENT):
		var payload: Dictionary = SaveEnvelope.unwrap(_raw(version)).payload
		var before := payload.duplicate(true)
		SaveMigrations.new().upgrade(payload, version)
		assert_eq(payload, before, "v%d : le contenu d'origine reste intact" % version)


func test_step_by_step_equals_the_whole_chain() -> void:
	var migrations := SaveMigrations.new()
	for version in range(1, SaveMigrations.CURRENT):
		var payload: Dictionary = SaveEnvelope.unwrap(_raw(version)).payload
		var stepped := payload.duplicate(true)
		for from in range(version, SaveMigrations.CURRENT):
			stepped = migrations.step(from, stepped)
		assert_eq(stepped, migrations.upgrade(payload, version), "v%d" % version)


func test_unknown_extra_keys_do_not_break_an_old_game() -> void:
	for version in range(1, SaveMigrations.CURRENT + 1):
		var payload: Dictionary = SaveEnvelope.unwrap(_raw(version)).payload.duplicate(true)
		payload["champ_d_un_futur_lointain"] = {"a": [1, 2, 3]}
		fs.files[PATH] = SaveEnvelope.wrap(payload, version)
		var system := SaveSystem.new(PATH, fs)
		var state := GameState.from_dict(system.read())
		assert_eq(system.last_status, OK, "v%d" % version)
		assert_eq(state.place, "salle_du_trone", "v%d" % version)


func test_a_wrongly_typed_old_game_still_opens() -> void:
	var hostile := {"place": 7, "position": "x", "flags": [1], "party": "oups", "moment": 3,
		"recolte": "x", "equipes": 9, "bestiaire": [], "play_time": "z", "yaw": null}
	for version in range(1, SaveMigrations.CURRENT + 1):
		fs.files[PATH] = SaveEnvelope.wrap(hostile, version)
		var system := SaveSystem.new(PATH, fs)
		var payload := system.read()
		assert_eq(system.last_status, OK, "v%d : %s" % [version, system.last_error])
		var state := GameState.from_dict(payload)
		assert_eq(state.place, GameState.DEFAULT_PLACE, "v%d : valeurs par défaut" % version)
		assert_eq(state.position, Vector3.ZERO)
		assert_true(state.flags.is_empty())


func test_a_tampered_fixture_is_set_aside_and_the_backup_is_used() -> void:
	for version in range(1, SaveMigrations.CURRENT + 1):
		fs.files.clear()
		var good := SaveSystem.new(PATH, fs)
		var state := GameState.from_dict(SaveSystem.new(DIR + "v%d.json" % version).read())
		good.write(state.to_dict())
		good.write(state.to_dict())  # la première devient la copie de secours
		fs.files[PATH] = _raw(version).replace("salle_du_trone", "salle_du_tr0ne")
		var system := SaveSystem.new(PATH, fs)
		var payload := system.read()
		assert_true(system.restored_from_backup, "v%d : copie de secours reprise" % version)
		assert_eq(GameState.from_dict(payload).place, "salle_du_trone")
		assert_true(fs.files.has(PATH + ".corrupt"), "v%d : l'abîmé est gardé à part" % version)


func test_a_tampered_fixture_without_backup_is_a_clear_error() -> void:
	fs.files[PATH] = _raw(1).replace("salle_du_trone", "salle_du_tr0ne")
	var system := SaveSystem.new(PATH, fs)
	assert_eq(system.read(), {})
	assert_eq(system.last_status, ERR_FILE_CORRUPT)
	assert_ne(system.last_error, "", "un message, pas un silence")
