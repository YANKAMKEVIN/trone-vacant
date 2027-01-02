extends GutTest
func test_final_save_roundtrip():
 var path:="/Users/kevinyankam/Documents/Codex/2026-12-11/tu/work/trone-kelenga/build/qa-campagne/reprise18/continuite-19274e21-ch9/chapitre9_region-save.json"
 var loaded:=SaveEnvelope.unwrap(FileAccess.get_file_as_string(path));assert_true(loaded.ok)
 if not loaded.ok:return
 var state:=GameState.from_dict(loaded.payload)
 assert_true(state.flags.get("chapitre9.fini",false));assert_eq(state.flags.get("heros"),"sika")
 assert_true(state.flags.get("combat.silure_fleuve",false));assert_gt(float(state.flags.get("acte.grand_fleuve.ekwalla_rejoint",0)),0.)
 FileAccess.open("/private/tmp/etonde-save-reconstruction-diff.json",FileAccess.WRITE).store_string(JSON.stringify({"before":loaded.payload,"after":state.to_dict()},"  "))
 assert_eq(JSON.stringify(JSON.parse_string(JSON.stringify(state.to_dict()))),JSON.stringify(loaded.payload),"tous les champs conservés dans le format JSON de sauvegarde")
 var rebuilt:=GameState.from_dict(state.to_dict());assert_eq(rebuilt.to_dict(),state.to_dict())
