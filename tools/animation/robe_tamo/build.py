"""Correctifs géométriques de robe sur un relevé Godot réel ; pas une simulation de tissu."""
import json,struct,hashlib,sys
from pathlib import Path
import numpy as np
import argparse
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--project",type=Path,required=True)
parser.add_argument("--samples",type=Path,required=True)
parser.add_argument("--selection",type=Path,required=True)
parser.add_argument("--target",type=Path,required=True)
parser.add_argument("--report",type=Path,required=True)
parser.add_argument("--base-commit",required=True)
args=parser.parse_args(sys.argv[sys.argv.index("--")+1:])
ROOT=args.project.resolve();TARGET=args.target
sys.path.insert(0,str(Path(__file__).parent))
from glb_io import read_glb,accessor_array
source=ROOT/'assets/personnages/alma_adulte/alma_adulte.glb'
g,blob=read_glb(source)
out=bytearray(blob)
def append(values,kind):
 values=np.ascontiguousarray(values,dtype=np.float32)
 while len(out)%4:out.append(0)
 view=len(g['bufferViews']);raw=values.tobytes();g['bufferViews'].append({'buffer':0,'byteOffset':len(out),'byteLength':len(raw)});out.extend(raw)
 index=len(g['accessors']);g['accessors'].append({'bufferView':view,'componentType':5126,'count':len(values),'type':kind,'min':values.min(0).tolist(),'max':values.max(0).tolist()});return index

def sparse(values):
 values=np.ascontiguousarray(values,dtype=np.float32);indices=np.flatnonzero(np.any(np.abs(values)>1e-8,axis=1)).astype(np.uint32)
 if len(indices)==0:indices=np.array([0],np.uint32)
 views=[]
 for data in [indices,values[indices]]:
  while len(out)%4:out.append(0)
  raw=data.tobytes();views.append(len(g['bufferViews']));g['bufferViews'].append({'buffer':0,'byteOffset':len(out),'byteLength':len(raw)});out.extend(raw)
 index=len(g['accessors']);g['accessors'].append({'componentType':5126,'count':len(values),'type':'VEC3','min':values.min(0).tolist(),'max':values.max(0).tolist(),'sparse':{'count':len(indices),'indices':{'bufferView':views[0],'componentType':5125},'values':{'bufferView':views[1]}}});return index

def smooth_normals(positions,triangles,weld):
 edge1=positions[triangles[:,1]]-positions[triangles[:,0]];edge2=positions[triangles[:,2]]-positions[triangles[:,0]];cross=np.cross(edge1,edge2);normals=np.zeros((weld.max()+1,3))
 for column in range(3):np.add.at(normals,weld[triangles[:,column]],cross)
 normals=normals[weld];return normals/np.maximum(np.linalg.norm(normals,axis=1,keepdims=True),1e-12)

selection=json.loads(args.selection.read_text());first=json.loads((args.samples/'sika-cloth-d16.json').read_text())['meshes'][0];raw_vertices=np.array(first['vertices']);gpu_uv=np.array(first['uv']);cloth=np.zeros(len(raw_vertices),bool);cloth[selection['vertices']]=True
samples=[f'd{n:02d}' for n in range(1,17)]+[f'b{n:02d}' for n in range(1,9)]+[f'u{n:02d}' for n in range(1,8)]
sample_hashes={name:hashlib.sha256((args.samples/f'sika-cloth-{name}.json').read_bytes()).hexdigest() for name in samples}
report={'selection_sha256':hashlib.sha256(args.selection.read_bytes()).hexdigest(),'sample_sha256':sample_hashes,'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'capture_base_commit':args.base_commit,'candidate_interpretation_sha256':hashlib.sha256((ROOT/'data/recit/interpretation_3d.json').read_bytes()).hexdigest(),'method':'projection douce du seul tissu sur le vrai sol ; aucune simulation','margin_m':.004,'smoothing_m':.008,'samples':{}}
modified=False
from mathutils import kdtree
for mesh in g['meshes']:
 for primitive in mesh['primitives']:
  a=primitive['attributes'];vertices=accessor_array(g,blob,a['POSITION'])
  if mesh.get('name')!='unamedmesh':continue
  if primitive.get('targets'):raise RuntimeError('Le prototype doit préserver les morphs existants avant promotion')
  source_uv=accessor_array(g,blob,a['TEXCOORD_0']);source_normals=accessor_array(g,blob,a['NORMAL']);used=np.unique(accessor_array(g,blob,primitive['indices']).astype(int));tree=kdtree.KDTree(len(raw_vertices))
  for index,point in enumerate(raw_vertices):tree.insert(point,index)
  tree.balance();mapping=[]
  for index in used:
   candidates=tree.find_range(vertices[index],.00002);options=[item[1] for item in candidates if np.linalg.norm(gpu_uv[item[1]]-source_uv[index])<.00003]
   if not options:raise RuntimeError('Sommet source sans correspondant UV '+str(index))
   mapping.append(min(options,key=lambda k:np.linalg.norm(np.array(first['normals'][k])-source_normals[index])))
  mapping=np.array(mapping);assert len(np.unique(mapping))==len(raw_vertices),'Relevé de corps incomplet'
  assert np.max(np.abs(raw_vertices[mapping]-vertices[used]))<.00002
  normals=np.array(first['normals']);triangles=np.array(first['indices']).reshape(-1,3).astype(int);_,weld=np.unique(np.round(raw_vertices,6),axis=0,return_inverse=True)
  names=first['bone_names'];j=np.array(first['joints']);w=np.array(first['weights']);protected=(w*np.isin(j,[i for i,n in enumerate(names) if 'Hand' in n or 'Head' in n or 'Arm' in n])).sum(1)>.001
  targets=[];target_names=[]
  for name in samples:
   data=json.loads((args.samples/f'sika-cloth-{name}.json').read_text());row=data['meshes'][0];assert np.allclose(row['vertices'],raw_vertices,atol=1e-7)
   matrices=np.array(row['skinning']);basis=matrices[:,:3,:].transpose(0,2,1);origins=matrices[:,3,:];posed=np.array(row['posed']);ground=np.array(row['ground']);reconstructed=np.einsum('nij,nj->ni',basis,raw_vertices)+origins;assert np.max(np.abs(reconstructed-posed))<3e-5
   height=posed[:,1]-ground;new_height=.004+.008*np.logaddexp(0.,(height-.004)/.008);lift=np.where(cloth&(height<.08)&~protected,new_height-height,0.)
   lift[np.abs(lift)<1e-5]=0.
   desired=posed.copy();desired[:,1]+=lift
   local=np.linalg.solve(basis,(desired-origins)[...,None])[...,0];delta=local-raw_vertices;delta[lift<1e-7]=0.
   original_geom=smooth_normals(posed,triangles,weld);desired_geom=smooth_normals(desired,triangles,weld)
   normal_matrix=np.linalg.inv(basis).transpose(0,2,1);world_normals=np.einsum('nij,nj->ni',normal_matrix,normals);world_normals/=np.maximum(np.linalg.norm(world_normals,axis=1,keepdims=True),1e-12);desired_normals=world_normals+desired_geom-original_geom;desired_normals/=np.maximum(np.linalg.norm(desired_normals,axis=1,keepdims=True),1e-12)
   local_normals=np.einsum('nji,nj->ni',basis,desired_normals);local_normals/=np.maximum(np.linalg.norm(local_normals,axis=1,keepdims=True),1e-12);normal_delta=local_normals-normals;near=(np.linalg.norm(desired_geom-original_geom,axis=1)>1e-5)&cloth&~protected;normal_delta[~near]=0.
   assert np.max(np.abs(delta[protected]))==0.,'Mains / visage / bras protégés'
   source_delta=np.zeros_like(vertices);source_delta[used]=delta[mapping];source_normal_delta=np.zeros_like(vertices);source_normal_delta[used]=normal_delta[mapping]
   if np.any(np.abs(source_delta)>1e-8) or np.any(np.abs(source_normal_delta)>1e-8):
    targets.append({'POSITION':sparse(source_delta),'NORMAL':sparse(source_normal_delta)});target_names.append('RobeTamo_'+name)
   report['samples'][name]={'modified_vertices':int((lift>1e-5).sum()),'cloth_before_min':float(height[cloth].min()),'cloth_after_min':float((desired[:,1]-ground)[cloth].min()),'max_lift':float(lift.max()),'protected_drift':float(np.max(np.abs(delta[protected])))}
  primitive['targets']=targets;mesh['weights']=[0.]*len(target_names);mesh.setdefault('extras',{})['targetNames']=target_names;report['morph_names']=target_names;modified=True
if not modified:raise RuntimeError('Aucune primitive de corps identique au relevé Godot')
report['textures_reused']=[]
for image in g.get('images',[]):
 texture=ROOT/'assets/personnages/alma_adulte'/('alma_adulte_'+str(image['name'])+'.jpg')
 if not texture.is_file():raise RuntimeError('Texture source absente '+str(texture))
 image['uri']='../'+texture.name;image.pop('bufferView',None);report['textures_reused'].append(str(texture.relative_to(ROOT)))
from glb_compact import compact
g,out=compact(g,out)
g['buffers'][0]['byteLength']=len(out);g.setdefault('extras',{})['robe_tamo']=report
head=json.dumps(g,separators=(',',':')).encode();head+=b' '*(-len(head)%4);out.extend(b'\0'*(-len(out)%4));raw=struct.pack('<4sII',b'glTF',2,28+len(head)+len(out))+struct.pack('<I4s',len(head),b'JSON')+head+struct.pack('<I4s',len(out),b'BIN\0')+out
TARGET.parent.mkdir(parents=True,exist_ok=True);TARGET.write_bytes(raw);args.report.write_text(json.dumps(report,indent=2));print('CLOTH_MORPHS_COMPLETE',TARGET,len(raw),json.dumps(report['samples']))
