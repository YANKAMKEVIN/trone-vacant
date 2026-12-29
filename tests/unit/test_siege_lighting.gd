extends GutTest
## Étalonnage du siège seulement ; aucun drapeau, moment ou effet climatique modifié.
func test_the_siege_evening_has_readable_skin_without_changing_weather_or_rules() -> void:
 var block: Dictionary=DataFile.load_dict("res://data/lieux/capitale_region.json").climat
 var untouched:=block.duplicate(true)
 var flags:={"ch14.etape":"jonction"}
 var before:=flags.duplicate(true)
 var cat:=ClimateCatalog.shared()
 var base:=PlaceClimate.conditions(cat,block,{"moment":"soir"})
 var tuned:=PlaceClimate.conditions(cat,block,{"moment":"soir"},flags)
 assert_eq(tuned.lumiere.soleil,"#FFE0C0")
 assert_almost_eq(float(tuned.lumiere.energie),1.25,.001)
 assert_eq(tuned.lumiere.ambiance,"#9A9AA8")
 assert_eq(tuned.lumiere.brouillard,base.lumiere.brouillard)
 var a:=tuned.duplicate(true)
 var b:=base.duplicate(true)
 a.erase("lumiere")
 b.erase("lumiere")
 assert_eq(a,b,"seule la présentation lumineuse change")
 assert_eq(flags,before)
 assert_eq(block,untouched)
func test_other_chapters_and_the_coronation_keep_their_own_light() -> void:
 var map:=DataFile.load_dict("res://data/lieux/capitale_region.json")
 var cat:=ClimateCatalog.shared()
 var old:=PlaceClimate.conditions(cat,map.climat,{"moment":"soir"},{"chapitre12.fini":true})
 assert_eq(old.lumiere.soleil,"#FF9A58")
 var coronation:=RoomLayout.load_place("capitale_region","couronnement")
 var tuned:=PlaceClimate.conditions(cat,coronation.data.climat,{"moment":"soir"},{"ch14.etape":"palais"})
 assert_eq(tuned.lumiere.soleil,"#FFE0C4")
 var day:=PlaceClimate.conditions(cat,map.climat,{"moment":"jour"},{"ch14.etape":"plaine"})
 assert_eq(day.lumiere.soleil,map.climat.etalonnage.jour.soleil)
func test_the_same_save_reloads_the_same_siege_light() -> void:
 var state:=GameState.new()
 state.flags={"ch14.etape":"palais","ch14.siege":"fini"}
 state.moment="soir"
 var reopened:=SaveEnvelope.unwrap(SaveEnvelope.wrap(state.to_dict(),8))
 assert_true(reopened.ok)
 var saved:=GameState.from_dict(reopened.payload)
 var block: Dictionary=DataFile.load_dict("res://data/lieux/capitale_region.json").climat
 var light:=PlaceClimate.conditions(ClimateCatalog.shared(),block,{"moment":saved.moment},saved.flags)
 assert_eq(light.lumiere.soleil,"#FFE0C0","pas de retour à l’orange après reprise")
