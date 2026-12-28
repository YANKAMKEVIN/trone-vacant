extends GutTest
## Sauvegarde : atomicité, copie de secours, fichiers corrompus, versions, stockage plein.

const MemoryFs := preload("res://tests/helpers/memory_file_system.gd")
const PATH := "user://test.json"


class FutureMigrations extends SaveMigrations:
	## Build fictive en v3 : v1 → v2 renomme « old » en « new », v2 → v3 ajoute « added ».
	func current() -> int:
		return 3

	func _known_step(from_version: int) -> bool:
		return from_version == 1 or from_version == 2

	func step(from_version: int, payload: Dictionary) -> Dictionary:
		var data := payload.duplicate(true)
		if from_version == 1:
			data["new"] = data.get("old", 0)
			data.erase("old")
		elif from_version == 2:
			data["added"] = true
		return data


class GappyMigrations extends FutureMigrations:
	func _known_step(from_version: int) -> bool:
		return from_version == 2


var fs: MemoryFs
var system: SaveSystem


func before_each() -> void:
	fs = MemoryFs.new()
	system = SaveSystem.new(PATH, fs)


func test_no_save_is_a_new_game() -> void:
	assert_false(system.has_save())
	assert_eq(system.read(), {})
	assert_eq(system.last_status, ERR_FILE_NOT_FOUND)


func test_write_then_read() -> void:
	assert_eq(system.write({"play_time": 3}), OK)
	assert_eq(system.read().play_time, 3.0)
	assert_eq(system.read_version, SaveMigrations.CURRENT)
	assert_false(fs.files.has(PATH + ".tmp"), "temporaire effacé")


func test_write_is_atomic_and_keeps_backup() -> void:
	system.write({"n": 1})
	fs.journal.clear()
	system.write({"n": 2})
	assert_eq(fs.journal, ["write %s.tmp" % PATH, "rename %s -> %s.bak" % [PATH, PATH],
		"rename %s.tmp -> %s" % [PATH, PATH]])
	assert_eq(SaveEnvelope.unwrap(fs.files[PATH + ".bak"]).payload.n, 1.0)


func test_failed_write_leaves_previous_game() -> void:
	system.write({"n": 1})
	fs.fail_writes = true
	assert_ne(system.write({"n": 2}), OK)
	fs.fail_writes = false
	assert_eq(system.read().n, 1.0)


func test_truncated_write_is_detected() -> void:
	system.write({"n": 1})
	fs.truncate_writes = true
	assert_ne(system.write({"n": 2}), OK)
	fs.truncate_writes = false
	assert_eq(system.read().n, 1.0)
	assert_false(fs.files.has(PATH + ".tmp"))


func test_power_cut_between_renames_restores_backup() -> void:
	system.write({"n": 1})
	system.write({"n": 2})
	fs.fail_rename_to = PATH
	assert_ne(system.write({"n": 3}), OK)
	fs.fail_rename_to = ""
	assert_false(fs.files.has(PATH), "le principal a été déplacé en copie")
	assert_eq(system.read().n, 2.0)
	assert_true(system.restored_from_backup)


func test_corrupt_main_is_kept_aside_and_backup_used() -> void:
	system.write({"n": 1})
	system.write({"n": 2})
	fs.files[PATH] = "{abîmé"
	assert_eq(system.read().n, 1.0)
	assert_true(system.restored_from_backup)
	assert_eq(fs.files[PATH + ".corrupt"], "{abîmé", "jamais détruit")


func test_corrupt_without_backup_is_an_error() -> void:
	fs.files[PATH] = "{abîmé"
	assert_eq(system.read(), {})
	assert_eq(system.last_status, ERR_FILE_CORRUPT)


func test_newer_version_is_refused_and_never_overwritten() -> void:
	var newer := SaveEnvelope.wrap({"n": 9}, SaveMigrations.CURRENT + 1)
	fs.files[PATH] = newer
	assert_eq(system.read(), {})
	assert_eq(system.last_status, ERR_INVALID_DATA)
	assert_eq(system.write({"n": 1}), ERR_INVALID_DATA)
	assert_eq(fs.files[PATH], newer)


func test_storage_full_touches_nothing() -> void:
	system.write({"n": 1})
	fs.journal.clear()
	fs.space_left_bytes = 100
	assert_eq(system.write({"n": 2}), SaveSystem.STORAGE_FULL)
	assert_eq(fs.journal, [])


func test_migrations_run_in_order() -> void:
	fs.files[PATH] = SaveEnvelope.wrap({"old": 5}, 1)
	var future := SaveSystem.new(PATH, fs, FutureMigrations.new())
	var payload := future.read()
	assert_eq(payload, {"new": 5.0, "added": true})
	assert_eq(future.read_version, 1)


func test_missing_migration_step_refuses_without_touching() -> void:
	var original := SaveEnvelope.wrap({"old": 5}, 1)
	fs.files[PATH] = original
	var gappy := SaveSystem.new(PATH, fs, GappyMigrations.new())
	assert_eq(gappy.read(), {})
	assert_eq(gappy.last_status, ERR_INVALID_DATA)
	assert_eq(fs.files[PATH], original)


func test_settings_mode_keeps_no_backup() -> void:
	system.keep_backup = false
	system.write({"n": 1})
	system.write({"n": 2})
	assert_false(fs.files.has(PATH + ".bak"))


func test_erase_removes_game_and_backup() -> void:
	system.write({"n": 1})
	system.write({"n": 2})
	system.erase()
	assert_false(system.has_save())


func test_real_disk_round_trip() -> void:
	var disk := SaveSystem.new("user://tests/disque.json")
	disk.erase()
	assert_eq(disk.write({"n": 4}), OK)
	assert_eq(disk.read().n, 4.0)
	disk.erase()

class InvalidWriterVersion extends SaveMigrations:
	func current() -> int:return 0

func test_an_invalid_serialized_envelope_is_not_promoted_to_a_save() -> void:
	var invalid := SaveSystem.new(PATH,fs,InvalidWriterVersion.new())
	assert_ne(invalid.write({"position":[0,15,-67]}),OK)
	assert_false(fs.exists(PATH),"aucun fichier illisible présenté comme une sauvegarde")
