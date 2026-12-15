"""Tests de tools/check_characters.py : version détaillée `<id>_haut.glb` des personnages
(niveau de graphismes haut, S23 à S25 ; décision de Kevin du 15 décembre)."""
from __future__ import annotations

import json
import os
import struct
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_characters as cc  # noqa: E402

CLS = {"triangles": 22000, "texture_px": 2048, "os": 65,
       "haut": {"triangles": 60000, "texture_px": 4096}}
ENTRY = {"classe": "heros", "clips": {"idle": "repos", "walk": "marche"}}
BONES = ["mixamorig:Hips", "mixamorig:Spine", "mixamorig:Head"]


def write_glb(path: str, triangles: int, bones: list[str], clips: list[str]) -> None:
    gltf = {
        "asset": {"version": "2.0"},
        "accessors": [{"count": triangles * 3}],
        "meshes": [{"name": "corps", "primitives": [{"indices": 0, "attributes": {"POSITION": 0}}]}],
        "nodes": [{"name": b} for b in bones],
        "skins": [{"joints": list(range(len(bones)))}],
        "animations": [{"name": c} for c in clips],
    }
    text = json.dumps(gltf).encode()
    text += b" " * (-len(text) % 4)
    body = struct.pack("<I4s", len(text), b"JSON") + text
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 12 + len(body)) + body)


class HighVariantTest(unittest.TestCase):
    def setUp(self) -> None:
        self.dir = tempfile.TemporaryDirectory()
        self.light = os.path.join(self.dir.name, "kame.glb")
        write_glb(self.light, 20000, BONES, ["repos", "marche"])

    def tearDown(self) -> None:
        self.dir.cleanup()

    def run_high(self, triangles: int, bones: list[str], clips: list[str]) -> tuple[str | None, list[str]]:
        write_glb(cc.high_path(self.light), triangles, bones, clips)
        errors: list[str] = []
        line = cc.check_high("kame", self.light, ENTRY, CLS, cc.stats(self.light), errors)
        return line, errors

    def test_high_path_sits_next_to_the_light_model(self) -> None:
        self.assertEqual(cc.high_path("/a/kame/kame.glb"), "/a/kame/kame_haut.glb")

    def test_no_high_version_is_fine(self) -> None:
        errors: list[str] = []
        self.assertIsNone(cc.check_high("kame", self.light, ENTRY, CLS, cc.stats(self.light), errors))
        self.assertEqual(errors, [])

    def test_high_version_gets_the_high_budget(self) -> None:
        line, errors = self.run_high(58000, BONES, ["repos", "marche"])
        self.assertEqual(errors, [])
        self.assertIn("58000 triangles", line)

    def test_high_version_over_its_budget_fails(self) -> None:
        _, errors = self.run_high(61000, BONES, ["repos", "marche"])
        self.assertTrue(any("61000 triangles > 60000" in e for e in errors), errors)

    def test_high_version_needs_the_same_bones(self) -> None:
        _, errors = self.run_high(40000, BONES[:2], ["repos", "marche"])
        self.assertTrue(any("os différents" in e for e in errors), errors)

    def test_high_version_needs_the_same_clips(self) -> None:
        _, errors = self.run_high(40000, BONES, ["repos"])
        self.assertTrue(any("'marche'" in e for e in errors), errors)

    def test_light_budget_is_unchanged_for_the_s21(self) -> None:
        errors: list[str] = []
        cc.check_budget("kame", cc.stats(self.light) | {"triangles": 30000}, CLS, "heros", errors)
        self.assertTrue(any("30000 triangles > 22000" in e for e in errors), errors)

    def test_high_budget_keeps_face_and_hair_of_the_class(self) -> None:
        cls = {**CLS, "visage": {"triangles": 24000, "texture_px": 2048}}
        merged = cc.high_budget(cls)
        self.assertEqual(merged["triangles"], 60000)
        self.assertEqual(merged["visage"]["triangles"], 24000)
        self.assertEqual(merged["os"], 65)

    def test_real_budget_has_a_high_version_for_every_class(self) -> None:
        with open(os.path.join(cc.DATA, "budget.json"), encoding="utf-8") as f:
            classes = json.load(f)["classes"]
        for name, cls in classes.items():
            self.assertIn("haut", cls, name)
            self.assertGreater(cls["haut"]["triangles"], cls["triangles"], name)
            self.assertGreaterEqual(cls["haut"]["texture_px"], cls["texture_px"], name)


if __name__ == "__main__":
    unittest.main()
