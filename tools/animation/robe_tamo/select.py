"""Sélection du tissu sous la ceinture via UV / masque de peau ; Blender en ligne de commande."""
import argparse,json,sys
from pathlib import Path
import bpy,numpy as np
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--project",type=Path,required=True)
parser.add_argument("--sample",type=Path,required=True)
parser.add_argument("--output",type=Path,required=True)
args=parser.parse_args(sys.argv[sys.argv.index("--")+1:])
m=json.loads(args.sample.read_text())["meshes"][0]
v=np.array(m["vertices"]);uv=np.array(m["uv"])
image=bpy.data.images.load(str(args.project/"assets/personnages/alma_adulte/alma_adulte_peau.png"))
pixels=np.array(image.pixels[:]).reshape(image.size[1],image.size[0],4)
y=np.minimum(image.size[1]-1,((1-uv[:,1])%1*image.size[1]).astype(int))
x=np.minimum(image.size[0]-1,(uv[:,0]%1*image.size[0]).astype(int))
mask=pixels[y,x,:3]
cloth=(v[:,1]>.22)&(v[:,1]<.90)&(mask[:,0]<.3)
args.output.write_text(json.dumps({"vertices":np.flatnonzero(cloth).tolist()}))
print("CLOTH_SELECTION_COMPLETE",int(cloth.sum()))
