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


if __name__ == "__main__":
    unittest.main()
