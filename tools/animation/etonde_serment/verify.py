"""Vérifie le dérivé contre le GLB source ; Blender fournit numpy."""
import argparse,json,sys,hashlib
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).parent.parent/'robe_tamo'))
from glb_io import read_glb,accessor_array
p=argparse.ArgumentParser(description=__doc__)
p.add_argument("--project",type=Path,required=True);p.add_argument("--report",type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index("--")+1:]);r=a.project
source=r/"assets/personnages/etonde/etonde.glb";target=r/"assets/personnages/etonde/serment/etonde.glb"
s,sb=read_glb(source);t,tb=read_glb(target)
assert s["nodes"]==t["nodes"],"nœuds / transformées changés"
assert len(s["meshes"])==len(t["meshes"])
arrays=0;triangles=0
for sm,tm in zip(s["meshes"],t["meshes"]):
 assert sm.get("name")==tm.get("name")
 for sp,tp in zip(sm["primitives"],tm["primitives"]):
  assert sp["attributes"].keys()==tp["attributes"].keys()
  for key in sp["attributes"]:
   assert np.array_equal(accessor_array(s,sb,sp["attributes"][key]),accessor_array(t,tb,tp["attributes"][key])),key
   arrays+=1
  assert np.array_equal(accessor_array(s,sb,sp["indices"]),accessor_array(t,tb,tp["indices"]))
  triangles+=s["accessors"][sp["indices"]]["count"]//3
for ss,ts in zip(s["skins"],t["skins"]):
 assert ss["joints"]==ts["joints"]
 assert np.array_equal(accessor_array(s,sb,ss["inverseBindMatrices"]),accessor_array(t,tb,ts["inverseBindMatrices"]))
assert len(s.get("animations",[]))==len(t.get("animations",[]))
for sa,ta in zip(s.get("animations",[]),t.get("animations",[])):
 assert sa["name"]==ta["name"] and len(sa["channels"])==len(ta["channels"])
 for sc,tc in zip(sa["channels"],ta["channels"]):
  assert sc["target"]==tc["target"]
  ss=sa["samplers"][sc["sampler"]];ts=ta["samplers"][tc["sampler"]]
  assert ss.get("interpolation")==ts.get("interpolation")
  for key in ("input","output"):assert np.array_equal(accessor_array(s,sb,ss[key]),accessor_array(t,tb,ts[key]))
images=[]
for si,ti in zip(s.get("images",[]),t.get("images",[])):
 view=s["bufferViews"][si["bufferView"]];start=view.get("byteOffset",0);original=sb[start:start+view["byteLength"]]
 texture=(target.parent/ti["uri"]).resolve();assert original==texture.read_bytes(),"JPEG original différent"
 images.append({"path":str(texture.relative_to(r.resolve())),"sha256":hashlib.sha256(original).hexdigest()})
report={"source_sha256":hashlib.sha256(source.read_bytes()).hexdigest(),"target_sha256":hashlib.sha256(target.read_bytes()).hexdigest(),"base_arrays_identical":arrays,"triangles_unchanged":triangles,"animations_identical":len(s.get("animations",[])),"nodes_identical":len(s["nodes"]),"original_textures_identical":images}
a.report.write_text(json.dumps(report,indent=2)+"\n");print("CLOTH_ASSET_VERIFIED",arrays,triangles,len(s.get("animations",[])))
