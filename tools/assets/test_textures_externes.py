"""Images des modèles comptées deux fois : `textures_externes.py`."""
import json
import struct
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import textures_externes as te  # noqa: E402


def ecrire(chemin: Path, image: bytes, sommets: bytes) -> None:
    corps = image + b"\0" * (-len(image) % 4) + sommets
    gltf = {"asset": {"version": "2.0"}, "buffers": [{"byteLength": len(corps)}],
            "bufferViews": [{"buffer": 0, "byteLength": len(image)},
                            {"buffer": 0, "byteOffset": len(corps) - len(sommets), "byteLength": len(sommets)}],
            "accessors": [{"bufferView": 1, "componentType": 5121, "count": len(sommets), "type": "SCALAR"}],
            "images": [{"bufferView": 0, "mimeType": "image/jpeg", "name": "0"}]}
    texte = json.dumps(gltf).encode()
    texte += b" " * (-len(texte) % 4)
    chemin.write_bytes(struct.pack("<4sIII4s", b"glTF", 2, 28 + len(texte) + len(corps), len(texte), b"JSON")
                       + texte + struct.pack("<I4s", len(corps), b"BIN\0") + corps)


class TexturesExternes(unittest.TestCase):
    def setUp(self) -> None:
        dossier = tempfile.TemporaryDirectory()
        self.addCleanup(dossier.cleanup)
        self.glb = Path(dossier.name) / "jarre.glb"
        ecrire(self.glb, b"IMAGE" * 101, bytes(range(12)))

    def test_the_twin_leaves_and_the_mesh_stays(self) -> None:
        (self.glb.parent / "jarre_0.jpg").write_bytes(b"IMAGE" * 101)
        self.assertGreater(te.sortir(self.glb), 400)
        gltf, corps = te.lire(self.glb)
        self.assertEqual(gltf["images"], [{"name": "0", "uri": "jarre_0.jpg"}])
        vue = gltf["bufferViews"][gltf["accessors"][0]["bufferView"]]
        self.assertEqual(corps[vue["byteOffset"]:][:vue["byteLength"]], bytes(range(12)))
        self.assertEqual(te.sortir(self.glb), 0, "rien à refaire au second passage")

    def test_a_different_neighbour_is_never_used(self) -> None:
        (self.glb.parent / "jarre_0.jpg").write_bytes(b"AUTRE" * 101)
        avant = self.glb.read_bytes()
        self.assertEqual(te.sortir(self.glb), 0)
        self.assertEqual(self.glb.read_bytes(), avant)

    def test_every_address_of_the_game_has_its_file(self) -> None:
        for modele in te.modeles():
            for image in te.lire(modele)[0].get("images", []):
                if "uri" in image:
                    self.assertTrue((modele.parent / image["uri"]).exists(), f"{modele.name} : {image['uri']}")
        self.assertEqual(te.restes(), [])


if __name__ == "__main__":
    unittest.main()
