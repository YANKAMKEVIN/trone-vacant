import unittest
from check_cour_preview import check_manifest


class CourPreviewTests(unittest.TestCase):
    def data(self):
        return {"rendu": True, "graphismes": "haut", "resolution": [1920, 1080], "images": [
            {"nom": "cour_menu", "temps_s": 1.7}, {"nom": "cour_menu_suite", "temps_s": 2.2}],
            "statistiques": {"triangles": 118571}}

    def test_native_high_preview_is_accepted(self):
        check_manifest(self.data())

    def test_uninitialised_graphics_is_rejected(self):
        data = self.data()
        data["graphismes"] = ""
        with self.assertRaises(AssertionError):
            check_manifest(data)

    def test_headless_control_is_not_a_visual_proof(self):
        data = self.data()
        data["rendu"] = False
        with self.assertRaises(AssertionError):
            check_manifest(data)

    def test_side_checks_keep_the_two_real_camera_images(self):
        data = self.data()
        data.update(raccords=[{"nom": "raccord_gauche"}, {"nom": "raccord_droite"}], decalage_controle_m=2.0)
        check_manifest(data)
        data["raccords"][0]["nom"] = "cour_menu"
        with self.assertRaises(AssertionError):
            check_manifest(data)

    def test_incomplete_resolution_is_rejected(self):
        data = self.data()
        data["resolution"] = [1170, 540]
        with self.assertRaises(AssertionError):
            check_manifest(data)

    def test_expanded_menus_must_be_visible_localised_and_inside_the_right_edge(self):
        data = self.data()
        data["menus"] = [dict(nom="cour_" + command + "_" + lang,
                              langue=lang, alpha=1, lignes=3, cadre=[1250, 400, 620, 600])
                         for lang in ["fr", "en"] for command in ["techniques", "objets"]]
        check_manifest(data)
        for field, value in [("alpha", .2), ("lignes", 0), ("langue", "de"),
                             ("cadre", [1250, 600, 620, 600]), ("cadre", [700, 400, 620, 600])]:
            original = data["menus"][0][field]
            data["menus"][0][field] = value
            with self.subTest(field=field), self.assertRaises(AssertionError):
                check_manifest(data)
            data["menus"][0][field] = original

    def test_explicit_adult_preview_cannot_use_the_child_model(self):
        data = self.data()
        data.update(adulte=True, modele="kame_adulte.glb")
        check_manifest(data)
        for adult, model in [(False, "kame_adulte.glb"), (True, "kame.glb")]:
            data.update(adulte=adult, modele=model)
            with self.subTest(adult=adult, model=model), self.assertRaises(AssertionError):
                check_manifest(data)


if __name__ == "__main__":
    unittest.main()
