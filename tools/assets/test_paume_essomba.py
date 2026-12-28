"""Le repère de contact doit rester sur la peau du GLB, même si les phalanges sont refaites."""
import json
from pathlib import Path
import sys
import unittest
import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE / 'coiffure')]
import main_prise as grip
import corps_etonde as body_tool
import coiffure_hd as hd
from glb_alleger import read_glb, accessor_array


class PalmSurfaceTest(unittest.TestCase):
    def test_both_contact_centres_are_on_the_actual_palm_surface(self):
        root = HERE.parent.parent
        gltf, blob = read_glb(str(root / 'assets/personnages/essomba/essomba.glb'))
        node = gltf['nodes'][hd.body_index(gltf)]
        body = body_tool.lire(gltf, blob, node)
        primitive = gltf['meshes'][node['mesh']]['primitives'][0]
        faces = accessor_array(gltf, blob, primitive['indices']).reshape(-1, 3)
        inverse = grip.matrices(gltf, blob)
        bones = grip.os_de(gltf)
        vertices = np.c_[body['pos'], np.ones(len(body['pos']))]
        data = json.loads((root / 'data/personnages/mains.json').read_text())['mains']['essomba']['paumes']
        for side, entry in data.items():
            centre = np.asarray(entry['centre_m'])
            local = vertices @ inverse[bones[side + 'Hand'][0]].T
            hits = []
            for face in faces:
                a, b, c = local[face, :3]
                matrix = np.array([[b[0]-a[0], c[0]-a[0]], [b[1]-a[1], c[1]-a[1]]])
                if abs(np.linalg.det(matrix)) < 1e-10:
                    continue
                u, v = np.linalg.solve(matrix, centre[:2] - a[:2])
                if u >= 0 and v >= 0 and u + v <= 1:
                    z = a[2] + u*(b[2]-a[2]) + v*(c[2]-a[2])
                    if abs(z) < .1:
                        hits.append(z)
            self.assertTrue(hits, side)
            self.assertLess(abs(max(hits) - centre[2]), .0005, side + ': paume, pas intérieur du poignet')
            self.assertAlmostEqual(np.linalg.norm(entry['normale']), 1., places=5)


if __name__ == '__main__':
    unittest.main()
