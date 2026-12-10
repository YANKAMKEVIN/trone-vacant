extends GutTest
## Climat d'un lieu : son bloc `climat`, remplacé au lancement par `--climat=<région>:<moment>`.

var cat: ClimateCatalog
const BLOCK: Dictionary = {"region": "capitale", "lieu": "", "moment": "jour", "chapitre": 1}


func before_all() -> void:
	cat = ClimateCatalog.shared()


func test_place_without_climate_keeps_its_lighting() -> void:
	assert_eq(PlaceClimate.conditions(cat, {}), {})


func test_block_gives_the_conditions() -> void:
	var c := PlaceClimate.conditions(cat, BLOCK)
	assert_eq(c.region, "capitale")
	assert_eq(c.moment, "jour")


func test_override_changes_region_and_moment() -> void:
	var c := PlaceClimate.conditions(cat, BLOCK, {"region": "lacs_de_brume", "moment": "matin"})
	assert_eq(c.region, "lacs_de_brume")
	assert_eq(c.moment, "matin")
	assert_eq(c.meteo, ["brume"] as Array[String])


func test_bad_override_is_reported_and_ignored() -> void:
	var problems: Array[String] = []
	var c := PlaceClimate.conditions(cat, BLOCK, {"region": "atlantide", "moment": "minuit"}, {},
		problems)
	assert_eq(c.region, "capitale")
	assert_eq(c.moment, "jour")
	assert_eq(problems.size(), 2)


func test_unknown_region_in_place_data_gives_no_climate() -> void:
	var problems: Array[String] = []
	assert_eq(PlaceClimate.conditions(cat, {"region": "nulle_part"}, {}, {}, problems), {})
	assert_eq(problems.size(), 1)


func test_parse_override() -> void:
	assert_eq(PlaceClimate.parse_override("lacs_de_brume:matin"),
		{"region": "lacs_de_brume", "moment": "matin"})
	assert_eq(PlaceClimate.parse_override("hautes_terres"), {"region": "hautes_terres"})
	assert_eq(PlaceClimate.parse_override(""), {})


func test_climate_option_alone_starts_on_the_bench() -> void:
	var o := LaunchOptions.parse(PackedStringArray(["--climat=hautes_terres:nuit"]))
	assert_eq(o.climate, {"region": "hautes_terres", "moment": "nuit"})
	assert_eq(o.debug_start, LaunchOptions.CLIMATE_BENCH)
	assert_true(LaunchOptions.is_ours("--climat=x"))
	var elsewhere := LaunchOptions.parse(PackedStringArray(["--climat=source:soir", "--depart=prologue"]))
	assert_eq(elsewhere.debug_start, "prologue", "un départ demandé reste le départ")
	assert_eq(LaunchOptions.parse(PackedStringArray(["--climat="])).unknown, ["--climat="] as Array[String])


func test_saved_moment_fills_the_override() -> void:
	assert_eq(PlaceClimate.with_saved_moment({}, ""), {})
	assert_eq(PlaceClimate.with_saved_moment({}, "soir"), {"moment": "soir"})
	assert_eq(PlaceClimate.with_saved_moment({"region": "source"}, "nuit"),
		{"region": "source", "moment": "nuit"})
	assert_eq(PlaceClimate.with_saved_moment({"moment": "matin"}, "nuit"), {"moment": "matin"},
		"l'option de lancement l'emporte")


func test_saved_moment_changes_the_place_conditions() -> void:
	var c := PlaceClimate.conditions(cat, BLOCK, PlaceClimate.with_saved_moment({}, "nuit"))
	assert_eq(c.moment, "nuit")
