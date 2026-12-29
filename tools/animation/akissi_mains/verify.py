"""Contrôles indépendants du dérivé : corps, clips, atlas et fermeture du raccord."""
import argparse,collections,hashlib,json,sys
from pathlib import Path
import bpy,numpy as np
sys.path.insert(0,str(Path(__file__).parent.parent/'robe_tamo'))
from glb_io import read_glb,accessor_array
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--project',type=Path,required=True);p.add_argument('--model',type=Path,required=True);p.add_argument('--report',type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:]);r=a.project.resolve()
source=r/'assets/personnages/akissi/akissi.glb';target=a.model.resolve()
s,sb=read_glb(source);t,tb=read_glb(target)
def finger(name):return name.startswith('mixamorig_LeftHand') and name!='mixamorig_LeftHand'
def mesh(g,b):
 prim=next(m for m in g['meshes'] if m.get('name')=='unamedmesh')['primitives'][0];attrs=prim['attributes'];skin=g['skins'][0];names=[g['nodes'][n]['name'] for n in skin['joints']]
 return {key:accessor_array(g,b,value) for key,value in attrs.items()},accessor_array(g,b,prim['indices']).reshape(-1,3).astype(int),names
sa,st,snames=mesh(s,sb);ta,tt,tnames=mesh(t,tb)
def share(attrs,names):return (attrs['WEIGHTS_0']*np.isin(attrs['JOINTS_0'],[i for i,n in enumerate(names) if 'LeftHand' in n])).sum(1)
ss=share(sa,snames);ts=share(ta,tnames)
from mathutils import kdtree
centers=ta['POSITION'][tt].mean(1);tree=kdtree.KDTree(len(tt))
for i,center in enumerate(centers):tree.insert(center,i)
tree.balance();checked=0
for tri in st:
 if np.any(ss[tri]>.1):continue
 positions=sa['POSITION'][tri];center=positions.mean(0);found=False
 for _,index,_ in tree.find_range(center,.00001):
  target_ids=tt[index]
  for shift in range(3):
   ids=np.roll(target_ids,shift)
   if np.max(np.abs(positions-ta['POSITION'][ids]))>.000002:continue
   if np.max(np.abs(sa['NORMAL'][tri]-ta['NORMAL'][ids]))>.000002:continue
   if np.max(np.abs(sa['TEXCOORD_0'][tri]-ta['TEXCOORD_0'][ids]))>.000002:continue
   found=True;break
  if found:break
 assert found,'Triangle du corps altéré hors main : '+str(tri.tolist())
 checked+=1
for node in s['nodes']:
 name=node.get('name','')
 if finger(name):continue
 matches=[n for n in t['nodes'] if n.get('name','')==name]
 assert matches,'Nœud absent '+name
 for key in ['translation','rotation','scale','matrix']:assert node.get(key)==matches[0].get(key),(name,key)
def channels(g,b):
 result={}
 for anim in g.get('animations',[]):
  for c in anim['channels']:
   name=g['nodes'][c['target']['node']].get('name','')
   if finger(name):continue
   sample=anim['samplers'][c['sampler']]
   result[(anim['name'],name,c['target']['path'])]=(sample.get('interpolation'),accessor_array(g,b,sample['input']),accessor_array(g,b,sample['output']))
 return result
sc=channels(s,sb);tc=channels(t,tb);assert sc.keys()==tc.keys()
for key,value in sc.items():assert value[0]==tc[key][0] and np.array_equal(value[1],tc[key][1]) and np.array_equal(value[2],tc[key][2]),key
si=accessor_array(s,sb,s['skins'][0]['inverseBindMatrices']);ti=accessor_array(t,tb,t['skins'][0]['inverseBindMatrices'])
for i,name in enumerate(snames):
 if not finger(name):assert np.array_equal(si[i],ti[tnames.index(name)]),name
textures=[]
for old,new in zip(s.get('images',[]),t.get('images',[])):
 view=s['bufferViews'][old['bufferView']];start=view.get('byteOffset',0);data=sb[start:start+view['byteLength']];path=(target.parent/new['uri']).resolve();assert path.read_bytes()==data
 textures.append({'name':old.get('name'),'sha256':hashlib.sha256(data).hexdigest()})
mask=bpy.data.images.load(str(r/'assets/personnages/akissi/akissi_peau.png'));pixels=np.array(mask.pixels[:]).reshape(mask.size[1],mask.size[0],4)
uv=ta['TEXCOORD_0'];selected=tt[np.all(ts[tt]>.8,axis=1)];samples=[]
for tri in selected:
 points=uv[tri];samples.extend([*points,points.mean(0),(points[0]+points[1])*.5,(points[1]+points[2])*.5,(points[2]+points[0])*.5])
points=np.array(samples);xx=np.clip((points[:,0]*mask.size[0]).astype(int),0,mask.size[0]-1);yy=np.clip(((1-points[:,1])*mask.size[1]).astype(int),0,mask.size[1]-1);minimum=float(pixels[yy,xx,0].min());assert minimum>.9,'Un triangle de main traverse un îlot de vêtement'
def wrist_edges(g,b,attrs,triangles,names):
 inv=accessor_array(g,b,g['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)[names.index('mixamorig_LeftHand')]
 positions=attrs['POSITION'];q=(np.c_[positions,np.ones(len(positions))]@inv.T)[:,:3]
 point_tree=kdtree.KDTree(len(positions))
 for i,point in enumerate(positions):point_tree.insert(point,i)
 point_tree.balance();parent=list(range(len(positions)))
 def root(i):
  while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
  return i
 for i,point in enumerate(positions):
  for _,j_,_ in point_tree.find_range(point,.000002):
   x,y=root(i),root(int(j_))
   if x!=y:parent[max(x,y)]=min(x,y)
 weld=np.array([root(i) for i in range(len(positions))]);first=np.arange(len(positions));edges=collections.Counter()
 for tri in weld[triangles]:
  for x,y in [(tri[0],tri[1]),(tri[1],tri[2]),(tri[2],tri[0])]:edges[tuple(sorted((int(x),int(y))))]+=1
 result=[]
 for edge,count in edges.items():
  if count!=1:continue
  at=q[first[list(edge)]].mean(0)
  if -.11<at[1]<.02 and np.linalg.norm(at[[0,2]])<.06:result.append(edge)
 return len(result)
old_open=wrist_edges(s,sb,sa,st,snames);new_open=wrist_edges(t,tb,ta,tt,tnames);assert new_open<=old_open,('nouveau bord ouvert au poignet',old_open,new_open)
assert len(tnames)<=65 and len(tt)<=24000
report={'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'target_sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'unchanged_body_triangles_outside_left_hand':checked,'unchanged_nonfinger_animation_channels':len(sc),'original_texture_bytes_identical':textures,'nonfinger_bind_matrices_identical':True,'skin_uv_samples':len(samples),'minimum_skin_mask_red':minimum,'wrist_weld_tolerance_m':.000002,'wrist_open_edges_source':old_open,'wrist_open_edges_target':new_open,'triangles':len(tt),'joints':len(tnames),'budget_principal_valid':True}
a.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n');print('AKISSI_ASSET_VERIFIED',json.dumps(report,ensure_ascii=False))
