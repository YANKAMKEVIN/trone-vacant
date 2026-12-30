"""Variante de notre pirogue : retirer seulement la perche rangée du maillage joint.

La coque, ses couleurs, son repère flottant et toutes ses autres faces sont conservés.
Source originale : tools/blender/brume_lacs.py, reed_boat, segment pirogue_perche.
"""
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[2]


def build(suffix: str = '') -> None:
    source = ROOT / f'assets/decor/lacs/pirogue_roseaux{suffix}.glb'
    raw = source.read_bytes()
    size = struct.unpack_from('<I', raw, 12)[0]
    data = json.loads(raw[20:20 + size])
    binary = bytearray(raw[28 + size:])
    primitive = data['meshes'][0]['primitives'][0]

    def values(index, fmt):
        accessor = data['accessors'][index]
        view = data['bufferViews'][accessor['bufferView']]
        offset = view.get('byteOffset', 0) + accessor.get('byteOffset', 0)
        stride = view.get('byteStride', struct.calcsize('<' + fmt))
        return [struct.unpack_from('<' + fmt, binary, offset + i * stride)
                for i in range(accessor['count'])]

    vertices = values(primitive['attributes']['POSITION'], 'fff')
    accessor = data['accessors'][primitive['indices']]
    assert accessor['componentType'] == 5123
    indices = [v[0] for v in values(primitive['indices'], 'H')]
    start, end = (-1.8, .5, -.5), (1.9, .62, -.62)
    direction = [end[i] - start[i] for i in range(3)]
    length2 = sum(v * v for v in direction)

    def on_pole(point):
        t = max(0., min(1., sum((point[i] - start[i]) * direction[i]
                               for i in range(3)) / length2))
        return sum((point[i] - start[i] - t * direction[i]) ** 2
                   for i in range(3)) < .055 ** 2

    kept, removed = [], []
    for i in range(0, len(indices), 3):
        triangle = indices[i:i + 3]
        (removed if all(on_pole(vertices[v]) for v in triangle) else kept).extend(triangle)
    # Refuser une nouvelle topologie plutôt que retirer une partie de la coque par erreur.
    triangles, points = (93, 50) if suffix == '_haut' else (43, 25)
    assert len(removed) == triangles * 3 and len(set(removed)) == points
    view = data['bufferViews'][accessor['bufferView']]
    offset = view.get('byteOffset', 0) + accessor.get('byteOffset', 0)
    packed = struct.pack('<' + 'H' * len(kept), *kept)
    binary[offset:offset + view['byteLength']] = packed + bytes(view['byteLength'] - len(packed))
    view['byteLength'] = len(packed)
    accessor['count'] = len(kept)
    document = json.dumps(data, separators=(',', ':')).encode()
    document += b' ' * (-len(document) % 4)
    header = struct.pack('<4sII', b'glTF', 2, 28 + len(document) + len(binary))
    result = header + struct.pack('<I4s', len(document), b'JSON') + document
    result += struct.pack('<I4s', len(binary), b'BIN\0') + binary
    (ROOT / f'assets/decor/lacs/pirogue_chenal{suffix}.glb').write_bytes(result)
    print(f'Pirogue{suffix} : {len(kept)//3} triangles conservés ; {triangles} de perche retirés.')


if __name__ == '__main__':
    for level in ('', '_haut', '_loin'):
        build(level)
