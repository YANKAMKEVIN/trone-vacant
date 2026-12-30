"""Vérifier le dérivé sans modifier le châle partagé, ses couleurs ou sa topologie."""
import argparse,hashlib,json,sys
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).parent.parent/'robe_tamo'))
from glb_io import read_glb,accessor_array
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--project',type=Path,required=True);p.add_argument('--report',type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:]);source=a.project/'assets/personnages/variantes/acc_chale.glb';target=a.project/'assets/personnages/variantes/acc_chale_ngono.glb'
g,b=read_glb(source);h,c=read_glb(target);rows=[]
assert g['nodes']==h['nodes'];assert g.get('skins',[])==h.get('skins',[]);assert g.get('animations',[])==h.get('animations',[])
assert g.get('materials',[])==h.get('materials',[]);assert g.get('images',[])==h.get('images',[])
for old,new in zip(g['meshes'],h['meshes'],strict=True):
 assert new['extras']['targetNames']==['ChaleNgono_couche']
 for x,y in zip(old['primitives'],new['primitives'],strict=True):
  old_v=accessor_array(g,b,x['attributes']['POSITION']);v=accessor_array(h,c,y['attributes']['POSITION']);tri=accessor_array(h,c,y['indices']).reshape(-1,3).astype(int)
  assert np.array_equal(accessor_array(g,b,x['indices']),accessor_array(h,c,y['indices']))
  assert np.array_equal(accessor_array(g,b,x['attributes']['COLOR_0']),accessor_array(h,c,y['attributes']['COLOR_0']))
  assert v.shape==old_v.shape and len(v)==300 and len(tri)==444
  states=[old_v,v,v+accessor_array(h,c,y['targets'][0]['POSITION'])]
  for name,points in zip(['shared','standing','fallen'],states,strict=True):
   assert np.isfinite(points).all()
   area=np.linalg.norm(np.cross(points[tri[:,1]]-points[tri[:,0]],points[tri[:,2]]-points[tri[:,0]]),axis=1)*.5
   if name!='shared':assert not np.any(area<1e-10),'face dégénérée après projection'
   rows.append({'state':name,'vertices':len(points),'triangles':len(tri),'degenerate_under_1e_10':int((area<1e-10).sum()),'area_minimum':float(area.min()),'area_total':float(area.sum())})
  for attr in ['NORMAL']:
   assert np.isfinite(accessor_array(h,c,y['attributes'][attr])).all()
report={'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'target_sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'nodes_materials_colors_indices_unchanged':True,'meshes':rows}
a.report.write_text(json.dumps(report,indent=2)+'\n');print('NGONO_SHAWL_VALIDATION',json.dumps(report))
