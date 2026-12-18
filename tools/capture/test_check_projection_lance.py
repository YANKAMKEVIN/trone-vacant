import copy
import unittest
from check_projection_lance import check


def witness():
    names = ["menu", "preparation", "projection", "impact", "recuperation", "garde_fin"]
    shots = [{"nom": n, "temps_s": i / 2} for i, n in enumerate(names)]
    shots[0]["alpha_menu"] = shots[-1]["alpha_menu"] = 1.0
    for index in [0, -1]:
        shots[index]["posture"] = dict(ecart_pieds_m=0.55, bassin_y_m=0.68,
                                       tete_y_m=1.41, taille_m=1.6, prise_main_m=0.001)
    shots[2].update(progression=0.5, points_ecran=[[0.4, 0.5, False], [0.7, 0.4, False]])
    return dict(technique="trait_du_pere", graphismes="haut", modele="kame_adulte.glb",
                duree_s=3.8, derive_max_m=0, energie=65, contacts_s=[2.2], rendu=False,
                events=[{"type": "action"}, {"type": "degats"}], images=shots)


def circle_witness():
    data = witness()
    targets = ["garde_essomba#%d" % i for i in range(1, 5)]
    data.update(technique="cercle_de_lance", energie=60, cibles=targets,
                reactions_m={uid: .1077 for uid in targets},
                retours_cibles_m={uid: 0.0 for uid in targets},
                events=[{"type": "action"}] + [{"type": "degats"} for _ in targets])
    data["images"][2]["projectiles"] = [dict(cible=uid, progression=.5,
        points_ecran=[[.4, .5, False], [.7, .4, False]]) for uid in targets]
    return data


class ProjectionProof(unittest.TestCase):
    def test_complete_headless_witness_is_only_a_technical_proof(self):
        check(witness())

    def test_wrong_contact_count_cost_or_root_travel_is_rejected(self):
        for key, value in [("contacts_s", []), ("contacts_s", [2, 3]),
                           ("energie", 100), ("derive_max_m", 0.1),
                           ("events", [{"type": "refus"}])]:
            data = witness()
            data[key] = value
            with self.subTest(key=key, value=value), self.assertRaises(AssertionError):
                check(data)

    def test_invisible_or_already_finished_projectile_is_rejected(self):
        for field, value in [("progression", 1), ("points_ecran", []),
                             ("points_ecran", [[0.5, 0.5, True], [0.7, 0.4, False]]),
                             ("points_ecran", [[1.1, 0.5, False], [0.7, 0.4, False]])]:
            data = copy.deepcopy(witness())
            data["images"][2][field] = value
            with self.subTest(field=field), self.assertRaises(AssertionError):
                check(data)

    def test_missing_recovery_cannot_be_accepted(self):
        data = witness()
        data["images"] = [s for s in data["images"] if s["nom"] != "recuperation"]
        with self.assertRaises(AssertionError):
            check(data)

    def test_menu_captured_during_its_fade_is_rejected(self):
        for index in [0, -1]:
            data = witness()
            data["images"][index]["alpha_menu"] = 0.2
            with self.subTest(index=index), self.assertRaises(AssertionError):
                check(data)

    def test_return_to_an_extreme_lunge_or_a_detached_grip_is_rejected(self):
        for field, value in [("ecart_pieds_m", 0.98), ("bassin_y_m", 0.49),
                             ("tete_y_m", 1.19), ("prise_main_m", 0.08)]:
            data = witness()
            data["images"][-1]["posture"][field] = value
            with self.subTest(field=field), self.assertRaises(AssertionError):
                check(data)

    def test_circle_requires_four_actual_targets_visible_arcs_and_recovered_supports(self):
        check(circle_witness())
        for field in ["missing", "duplicate", "offscreen", "no_recoil", "drift"]:
            data = circle_witness()
            if field == "missing": data["images"][2]["projectiles"].pop()
            if field == "duplicate": data["images"][2]["projectiles"][1]["cible"] = data["cibles"][0]
            if field == "offscreen": data["images"][2]["projectiles"][3]["points_ecran"][1][0] = 1.1
            if field == "no_recoil": data["reactions_m"][data["cibles"][0]] = 0
            if field == "drift": data["retours_cibles_m"][data["cibles"][0]] = .1
            with self.subTest(field=field), self.assertRaises(AssertionError):
                check(data)

    def test_far_guard_requires_one_shared_front_and_four_real_pushes(self):
        data = circle_witness()
        data.update(technique="garde_lointaine", reactions_m={uid: .24 for uid in data["cibles"]})
        data["images"][2]["fronts"] = 1
        data["events"] += [{"type": "recul"} for _ in data["cibles"]]
        check(data)
        for field in ["fronts", "pushes", "reaction"]:
            broken = copy.deepcopy(data)
            if field == "fronts": broken["images"][2]["fronts"] = 4
            if field == "pushes": broken["events"].pop()
            if field == "reaction": broken["reactions_m"][data["cibles"][0]] = .1
            with self.subTest(field=field), self.assertRaises(AssertionError):
                check(broken)

    def test_far_guard_front_sector_must_really_cover_the_four_targets(self):
        data = circle_witness()
        data.update(technique="garde_lointaine", reactions_m={uid:.24 for uid in data["cibles"]})
        data["events"] += [{"type":"recul"} for _ in data["cibles"]]
        shot = data["images"][2]
        shot.update(fronts=1, front_version=2, zone_front=dict(rayon_min_m=2.5, rayon_max_m=3.5,
            angle_min_rad=-.1, angle_max_rad=.1, centre_y_m=1, hauteur_m=.7, avant=[0,0,1], cote=[1,0,0]))
        for ray in shot["projectiles"]: ray.update(couvert=True, source_m=[0,1,0], cible_m=[0,1,3])
        check(data)
        for field in ["radius","angle","height","flag"]:
            broken = copy.deepcopy(data)
            ray = broken["images"][2]["projectiles"][3]
            if field == "radius": ray["cible_m"][2] = 4
            if field == "angle": ray["cible_m"][0] = 1
            if field == "height": ray["cible_m"][1] = 3
            if field == "flag": ray["couvert"] = False
            with self.subTest(field=field), self.assertRaises(AssertionError): check(broken)


if __name__ == "__main__":
    unittest.main()
