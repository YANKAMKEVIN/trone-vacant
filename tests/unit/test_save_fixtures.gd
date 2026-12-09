extends GutTest
## Sauvegardes témoins : chaque version du format, écrite par une build d'alors, doit rester
## lisible par la build courante (règle de [SaveMigrations]).

const DIR := "res://tests/fixtures/save/"


func _fixtures() -> Array[String]:
	var names: Array[String] = []
	for file in DirAccess.get_files_at(DIR):
		if file.begins_with("v") and file.ends_with(".json"):
			names.append(file)
	return names


func test_every_version_has_a_fixture() -> void:
	var names := _fixtures()
	for version in range(1, SaveMigrations.CURRENT + 1):
		assert_has(names, "v%d.json" % version, "témoin de la v%d" % version)


func test_every_older_version_has_a_migration_step() -> void:
	var migrations := SaveMigrations.new()
	if SaveMigrations.CURRENT == 1:
		pass_test("v1 : aucune migration encore")
	for version in range(1, SaveMigrations.CURRENT):
		assert_true(migrations.has_step(version), "étape v%d → v%d" % [version, version + 1])


func test_every_fixture_loads_with_this_build() -> void:
	for name in _fixtures():
		var system := SaveSystem.new(DIR + name)
		var payload := system.read()
		assert_eq(system.last_status, OK, "%s : %s" % [name, system.last_error])
		var state := GameState.from_dict(payload)
		assert_eq(state.place, "salle_du_trone", name)
		assert_true(state.play_time > 0.0, name)
