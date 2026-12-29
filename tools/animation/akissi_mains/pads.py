"""Repères de pulpes du maillage réellement livré, côté palmaire. Blender fournit numpy."""
import sys,json,argparse
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).parent.parent/'robe_tamo'))
from glb_io import read_glb,accessor_array
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--project",type=Path,required=True)
parser.add_argument("--model",type=Path,required=True)
parser.add_argument("--output",type=Path,required=True)
args=parser.parse_args(sys.argv[sys.argv.index("--")+1:]);p=args.model;g,b=read_glb(p);skin=g['skins'][0];names=[g['nodes'][n]['name'] for n in skin['joints']];inv=accessor_array(g,b,skin['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1);hand=names.index('mixamorig_LeftHand');base=np.linalg.inv(inv[hand]);a=g['meshes'][0]['primitives'][0]['attributes'];v=accessor_array(g,b,a['POSITION']);n=accessor_array(g,b,a['NORMAL']);j=accessor_array(g,b,a['JOINTS_0']).astype(int);w=accessor_array(g,b,a['WEIGHTS_0']);q=np.c_[v,np.ones(len(v))]@inv[hand].T;normal=n@base[:3,:3];pads={}
for finger in ['Index','Middle']:
 slot=names.index('mixamorig_LeftHand'+finger+'3');share=(w*(j==slot)).sum(1);local=np.c_[v,np.ones(len(v))]@inv[slot].T;ids=np.flatnonzero((share>.65)&(normal[:,2]>.35));assert len(ids)>4
 maxy=local[ids,1].max();target=local[ids[np.argmax(local[ids,1])]].copy();target[1]=maxy-.003
 chosen=ids[np.argsort(((local[ids,:3]-target[:3])**2).sum(1))[:4]];parts={}
 for i in chosen:
  for bone,weight in zip(j[i],w[i]):
   if weight<1e-8:continue
   key=int(bone);row=parts.setdefault(key,{'poids':0.,'sum':np.zeros(3)});amount=float(weight)/len(chosen);row['poids']+=amount;row['sum']+=(inv[key]@np.r_[v[i],1])[:3]*amount
 pads[finger]={'liaisons':[{'os':names[k],'poids':x['poids'],'point':(x['sum']/x['poids']).tolist()} for k,x in parts.items()],'sommets':chosen.tolist()}
 print('PAD',finger,len(ids),chosen.tolist(),'hand_mean',q[chosen,:3].mean(0).tolist())
source=json.loads((args.project/'data/personnages/mains.json').read_text())
e=source['mains']['alma_adulte']['paumes']['Left'].copy();e['points_doigts']=pads;e['pouce_releve_deg']=30
args.output.write_text(json.dumps(e,ensure_ascii=False,indent=2)+'\n');print('HAND_PADS_COMPLETE',args.output)
