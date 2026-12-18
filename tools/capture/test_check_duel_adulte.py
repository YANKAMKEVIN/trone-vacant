import json
from pathlib import Path
import unittest
from check_duel_adulte import check

class AdultProofTests(unittest.TestCase):
    def setUp(self):
        self.data=json.loads((Path(__file__).resolve().parents[2]/"tests/fixtures/capture/duel_adulte.json").read_text())
    def test_complete_engine_receipt_passes(self): check(self.data)
    def test_child_cannot_replace_the_adult(self):
        self.data["modele"]="res://assets/personnages/kame/kame.glb"
        with self.assertRaises(AssertionError):check(self.data)
    def test_missing_contact_is_rejected(self):
        self.data["actions"][0]["contacts_s"]=[]
        with self.assertRaises(AssertionError):check(self.data)
    def test_missing_recovery_picture_is_rejected(self):
        self.data["images"].pop()
        with self.assertRaises(AssertionError):check(self.data)
    def test_refused_action_cannot_validate_the_duel(self):
        self.data["actions"][2]["events"].append({"type":"refus"})
        with self.assertRaises(AssertionError):check(self.data)

    def complete(self):
        return json.loads((Path(__file__).resolve().parents[2]/"tests/fixtures/capture/duel_adulte_complet.json").read_text())
    def test_real_complete_duel_passes(self): check(self.complete())
    def test_complete_duel_requires_a_judged_dodge(self):
        data=self.complete();data["actions"][3]["defenses"]=[]
        with self.assertRaises(AssertionError):check(data)
    def test_successful_dodge_cannot_hide_hit_point_loss(self):
        data=self.complete();data["actions"][3]["pv_apres"]-=1
        with self.assertRaises(AssertionError):check(data)
    def test_complete_duel_requires_real_victory(self):
        data=self.complete();data["issue"]=""
        with self.assertRaises(AssertionError):check(data)

    def test_native_defense_rejects_a_rear_foot_cut_by_the_screen(self):
        data=self.complete();data["rendu"]=True
        shot=next(s for s in data["images"] if s["nom"]=="esquive_defense")
        shot["poses"]["kame"]["cadre_pieds"]=[[.14,1.03,False],[.35,.8,False]]
        with self.assertRaises(AssertionError):check(data)

    def test_native_defense_rejects_a_circle_left_behind_by_the_camera(self):
        data=self.complete();data["rendu"]=True
        shot=next(s for s in data["images"] if s["nom"]=="esquive_defense")
        shot["poses"]["kame"]["cadre_pieds"]=[[.14,.8,False],[.35,.8,False]]
        shot["cercles_defense"]=[[.5,.1]];shot["cible_defense"]=[.3,.3]
        with self.assertRaises(AssertionError):check(data)

    def test_native_circle_cannot_use_the_nominal_height_above_a_crouched_head(self):
        data=self.complete();data["rendu"]=True
        shot=next(s for s in data["images"] if s["nom"]=="esquive_defense")
        shot["poses"]["kame"]["cadre_pieds"]=[[.14,.8,False],[.35,.8,False]]
        shot["cercles_defense"]=[[.3,.25]];shot["cible_defense"]=[.3,.25]
        shot["ancrage_defense"]="os_tete";shot["tete_defense"]=[.3,.43]
        with self.assertRaises(AssertionError):check(data)

    def test_defense_camera_cannot_return_while_the_recovery_is_still_active(self):
        data=self.complete();data["actions"][3]["images_defense"][-1]["plan"]="large"
        with self.assertRaises(AssertionError):check(data)
    def test_late_defense_frame_cannot_hide_a_foot_below_the_hud(self):
        data=self.complete();data["actions"][3]["images_defense"][-1]["pieds"][0][1]=1.01
        with self.assertRaises(AssertionError):check(data)

    def sword(self):
        data = self.data.copy()
        data.update(arme="sabre", complet=False, sans_effets=False, sans_particules=True, duree_s=5.8, rendu=False)
        data["actions"] = [dict(acteur="kame", technique="frapper_sabre", contacts_s=[1.2, 1.8],
            distances_lame_m=[.19, .23], offense=[{"resultat":"parfait"}]*2,
            derive_m=0, energie=100, trajets=["bond_approche", "bond_retrait"],
            events=[{"type":"action"}, {"type":"degats"}, {"type":"degats"}])]
        names = ["menu", "garde_debut", "garde_fin", "sabre_approche", "sabre_retour"]
        names += ["sabre_%d_%s" % (b, p) for b in [0,1] for p in ["contact", "recul"]]
        data["images"] = [dict(nom=n, poses={"kame":{"cadre_pieds":[[.4,.8,False],[.5,.8,False]]}}) for n in names]
        return data

    def test_sabre_requires_two_real_contacts_judgements_and_damage_events(self):
        check(self.sword())
        for field in ["contacts_s", "distances_lame_m", "offense", "events"]:
            data = self.sword()
            data["actions"][0][field].pop()
            with self.subTest(field=field), self.assertRaises(AssertionError): check(data)

    def test_sabre_cannot_hide_a_missed_blade_cut_foot_or_walking_approach(self):
        for defect in ["blade", "foot", "walk", "picture", "cost", "drift"]:
            data = self.sword()
            action = data["actions"][0]
            if defect == "blade": action["distances_lame_m"][1] = .3
            if defect == "foot": data["images"][3]["poses"]["kame"]["cadre_pieds"][0][1] = 1.1
            if defect == "walk": action["trajets"] = ["pas"]
            if defect == "picture": data["images"].pop()
            if defect == "cost": action["energie"] = 60
            if defect == "drift": action["derive_m"] = .1
            with self.subTest(defect=defect), self.assertRaises(AssertionError): check(data)

    def test_sabre_particles_cannot_be_labelled_an_animation_only_proof(self):
        data = self.sword()
        data["sans_particules"] = False
        with self.assertRaises(AssertionError): check(data)

    def test_sabre_contact_cannot_keep_the_guard_hidden_behind_the_attacker(self):
        data = self.sword()
        data["camera_sabre_version"] = 2
        for shot in data["images"]:
            shot["poses"]["kame"]["torse_ecran"] = [.4,.4,False]
            shot["poses"]["garde_essomba#1"] = {"torse_ecran":[.52,.4,False],"cadre_pieds":[[.5,.8,False],[.6,.8,False]]}
        check(data)
        shot = next(s for s in data["images"] if s["nom"] == "sabre_0_contact")
        shot["poses"]["garde_essomba#1"]["torse_ecran"][0] = .42
        with self.assertRaises(AssertionError): check(data)
