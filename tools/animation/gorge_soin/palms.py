"""Proposer les paumes de Tano depuis le GLB existant ; aucune géométrie modifiée."""
import argparse,hashlib,json,sys
from pathlib import Path
import numpy as np
here=Path(__file__).parent
sys.path[:0]=[str(here.parent/'robe_tamo'),str(here.parent.parent/'qa')]
from glb_io import read_glb,accessor_array
from calibrate_ndeye_support import calibrate
p=argparse.ArgumentParser(description=__doc__);p.add_argument('--project',type=Path,required=True);p.add_argument('--output',type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:]);source=a.project/'assets/personnages/tano/tano.glb';g,b=read_glb(source);skin=g['skins'][0];names=[g['nodes'][n]['name'] for n in skin['joints']];inv=accessor_array(g,b,skin['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1);glob=np.linalg.inv(inv)
prim=next(m for m in g['meshes'] if 'unamed' in m.get('name','').lower())['primitives'][0];attrs=prim['attributes'];v=accessor_array(g,b,attrs['POSITION']);j=accessor_array(g,b,attrs['JOINTS_0']).astype(int);w=accessor_array(g,b,attrs['WEIGHTS_0']);used=np.unique(accessor_array(g,b,prim['indices']).astype(int));labels=np.array(names)[j[np.arange(len(j)),np.argmax(w,axis=1)]];palms={};reports={}
for side in ['Left','Right']:
 hand=names.index('mixamorig_'+side+'Hand');local=np.c_[v,np.ones(len(v))]@inv[hand].T;selected=[i for i in used if side+'Hand' in labels[i]]
 rows=[{'bone':str(labels[i]).replace(side,'Left'),'point':local[i,:3].tolist()} for i in selected]
 knuckles=[]
 for finger in ['Index','Middle','Ring','Pinky']:
  bone=names.index('mixamorig_'+side+'Hand'+finger+'1');knuckles.append((inv[hand]@np.r_[glob[bone][:3,3],1])[:3].tolist())
 rebuilt=np.c_[local[:,:3],np.ones(len(local))]@glob[hand].T;error=float(np.linalg.norm(rebuilt[:,:3]-v,axis=1).max())
 report=calibrate({'rest_error_max':error,'missing_bindings':0,'whole_hand':{'Left':rows},'palm_frames':{'Left':{'knuckles':knuckles}},'world_scale':1.},25)
 entry=report['paume'];entry['contacts_surface_seulement']=True;entry['pouce_au_repos']=True;palms[side]=entry;reports[side]=report
result={'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'paumes':palms,'mesures':reports};a.output.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n');print('TANO_PALMS_PROPOSED',json.dumps(result,ensure_ascii=False))
