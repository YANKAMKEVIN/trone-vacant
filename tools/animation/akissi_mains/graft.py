"""Main anatomique dérivée de Sika, raccordée au poignet d’Akissi sans remplacer son corps."""
import sys,json,struct,hashlib,argparse
from pathlib import Path
import numpy as np
from mathutils import Matrix
sys.path.insert(0,str(Path(__file__).parent.parent/'robe_tamo'))
sys.path.insert(0,str(Path(__file__).parent))
from glb_io import read_glb,accessor_array
from glb_compact import compact
from refine import refine,weld_points
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--project",type=Path,required=True)
parser.add_argument("--target",type=Path,required=True)
parser.add_argument("--report",type=Path,required=True)
args=parser.parse_args(sys.argv[sys.argv.index("--")+1:])
ROOT=args.project.resolve();TARGET=args.target
source=ROOT/'assets/personnages/akissi/akissi.glb'
donor_source=ROOT/'assets/personnages/alma_adulte/alma_adulte.glb'
report={"source_sha256":hashlib.sha256(source.read_bytes()).hexdigest(),"donor_sha256":hashlib.sha256(donor_source.read_bytes()).hexdigest(),"uv_island_center":[.21509116888,.18548867106],"uv_island_span":.0015,"method":"main Sika + raccord fermé 13/12 + raffinement local ; atlas peau original Akissi"}
g,blob=read_glb(source);d,db=read_glb(donor_source)
skin=g['skins'][0];ds=d['skins'][0];nodes=g['nodes'];dn=d['nodes'];bones={nodes[n]['name']:i for i,n in enumerate(skin['joints'])};donor={dn[n]['name']:i for i,n in enumerate(ds['joints'])}
inv=accessor_array(g,blob,skin['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1).astype(float);di=accessor_array(d,db,ds['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1).astype(float)
hand=bones['mixamorig_LeftHand'];base=np.linalg.inv(inv[hand]);donorhand=donor['mixamorig_LeftHand'];transform=base@di[donorhand];updated=list(inv);new_globals={};changed=[]
for name,slot in donor.items():
 if not name.startswith('mixamorig_LeftHand') or name=='mixamorig_LeftHand':continue
 glob=transform@np.linalg.inv(di[slot]);new_globals[name]=glob
 if name not in bones:
  bones[name]=len(skin['joints']);skin['joints'].append(len(nodes));nodes.append({'name':name});updated.append(np.linalg.inv(glob))
 else:updated[bones[name]]=np.linalg.inv(glob)
 changed.append(skin['joints'][bones[name]])
parents={child:parent for parent,node in enumerate(dn) for child in node.get('children',[])}
for node in nodes:
 if 'children' in node:node['children']=[n for n in node['children'] if n not in changed]
for name,glob in new_globals.items():
 dsnode=ds['joints'][donor[name]];parentname=dn[parents[dsnode]]['name'];parent=skin['joints'][bones[parentname]];node=skin['joints'][bones[name]]
 pg=base if parentname=='mixamorig_LeftHand' else new_globals[parentname];local=np.linalg.inv(pg)@glob;q=Matrix(local[:3,:3].tolist()).to_quaternion();nodes[node].pop('matrix',None);nodes[node].update(translation=local[:3,3].tolist(),rotation=[q.x,q.y,q.z,q.w]);nodes[node].pop('scale',None);nodes[parent].setdefault('children',[]).append(node)
removed=0
for anim in g.get('animations',[]):
 before=len(anim['channels']);anim['channels']=[c for c in anim['channels'] if c['target']['node'] not in changed];removed+=before-len(anim['channels'])
report['removed_finger_animation_channels']=removed
report['animations']=[a['name'] for a in g.get('animations',[])]
out=bytearray(blob)
def append(values,kind,component):
 values=np.ascontiguousarray(values);raw=values.tobytes()
 while len(out)%4:out.append(0)
 vi=len(g['bufferViews']);g['bufferViews'].append({'buffer':0,'byteOffset':len(out),'byteLength':len(raw)});out.extend(raw);ai=len(g['accessors']);g['accessors'].append({'bufferView':vi,'componentType':component,'count':len(values),'type':kind})
 if kind=='VEC3':g['accessors'][ai].update(min=values.min(0).tolist(),max=values.max(0).tolist())
 return ai
skin['inverseBindMatrices']=append(np.array(updated).transpose(0,2,1).reshape(-1,16).astype(np.float32),'MAT4',5126)
sp=next(m for m in d['meshes'] if m.get('name')=='unamedmesh')['primitives'][0];a=sp['attributes'];sv=accessor_array(d,db,a['POSITION']);sj=accessor_array(d,db,a['JOINTS_0']).astype(int);sw=accessor_array(d,db,a['WEIGHTS_0']);sn=accessor_array(d,db,a['NORMAL']);st=accessor_array(d,db,sp['indices']).reshape(-1,3).astype(int);sq=np.c_[sv,np.ones(len(sv))]@di[donorhand].T;shares=(sw*np.isin(sj,[i for n,i in donor.items() if 'LeftHand' in n])).sum(1);touch=(shares>.1)&(sq[:,1]>-.025);selected=st[np.any(touch[st],axis=1)];used,remap=np.unique(selected,return_inverse=True);pt=remap.reshape(-1,3);pv=(np.c_[sv[used],np.ones(len(used))]@transform.T)[:,:3];pn=sn[used]@np.linalg.inv(transform[:3,:3]);pn/=np.maximum(np.linalg.norm(pn,axis=1,keepdims=True),1e-12);pj=np.array([[bones.get(dn[ds['joints'][i]]['name'],0) for i in row] for row in sj[used]]);pw=sw[used].copy()
unmapped=[]
for row,weights in zip(sj[used],sw[used]):
 for bone,weight in zip(row,weights):
  name=dn[ds['joints'][int(bone)]]['name']
  if weight>1e-8 and name not in bones:unmapped.append(name)
assert not unmapped,'Influences donneur inconnues : '+str(set(unmapped))
report['unmapped_nonzero_influences']=[]
modified=False
for mesh in g['meshes']:
 for p in mesh['primitives']:
  if mesh.get('name')!='unamedmesh':continue
  a=p['attributes'];v=accessor_array(g,blob,a['POSITION']);j=accessor_array(g,blob,a['JOINTS_0']).astype(int);w=accessor_array(g,blob,a['WEIGHTS_0']);n=accessor_array(g,blob,a['NORMAL']);uv=accessor_array(g,blob,a['TEXCOORD_0']);tris=accessor_array(g,blob,p['indices']).reshape(-1,3).astype(int);q=np.c_[v,np.ones(len(v))]@inv[hand].T;shares=(w*np.isin(j,[slot for name,slot in bones.items() if 'LeftHand' in name and slot<len(inv)])).sum(1);cut=(shares>.1)&(q[:,1]>-.025);keep=~np.any(cut[tris],axis=1)
  # Un îlot continu dans une plage de peau. Transférer chaque UV à son plus proche
  # voisin traversait les îlots de l'ancien atlas et dessinait des motifs de robe.
  def boundary(verts,faces,flags):
   _,weld=weld_points(verts);edges={}
   for face,kept in zip(faces,flags):
    for x,y in [(face[0],face[1]),(face[1],face[2]),(face[2],face[0])]:edges.setdefault(tuple(sorted((int(weld[x]),int(weld[y])))),[]).append((int(x),int(y),bool(kept)))
   return [(rows[0][0],rows[0][1]) for rows in edges.values() if len(rows)==2 and sum(x[2] for x in rows)==1]
  hostedge=boundary(v,tris,keep);donoredge=boundary(sv,st,np.any(touch[st],axis=1));mapused={int(old):i for i,old in enumerate(used)}
  _,hostweld=weld_points(v)
  unique_host={int(hostweld[i]):int(i) for pair in hostedge for i in pair}
  hostids=list(unique_host.values());donorids=sorted({mapused[int(i)] for pair in donoredge for i in pair if int(i) in mapused})
  def ordered(points,ids):
   at=(np.c_[points[ids],np.ones(len(ids))]@inv[hand].T)[:,:3];center=at[:,[0,2]].mean(0);angles=np.arctan2(at[:,2]-center[1],at[:,0]-center[0]);return [ids[i] for i in np.argsort(angles)]
  hostids=ordered(v,hostids);donorids=ordered(pv,donorids)
  nearest=min((np.linalg.norm(v[h]-pv[d_]),i,k) for i,h in enumerate(hostids) for k,d_ in enumerate(donorids));hi,di_=nearest[1:];hostids=hostids[hi:]+hostids[:hi];donorids=donorids[di_:]+donorids[:di_]
  oldcount=len(pv);pv=np.concatenate([pv,v[hostids]]);pn=np.concatenate([pn,n[hostids]]);pj=np.concatenate([pj,j[hostids]]);pw=np.concatenate([pw,w[hostids]])
  local=(np.c_[pv,np.ones(len(pv))]@inv[hand].T)[:,:3];lo=local[:,:2].min(0);high=local[:,:2].max(0);patchuv=np.array([.21509116888,.18548867106])+(local[:,:2]-(lo+high)*.5)/np.maximum(high-lo,1e-8)*.0015
  hring=list(range(oldcount,len(pv)));dring=donorids
  def fractions(ids):
   lengths=[np.linalg.norm(pv[ids[(i+1)%len(ids)]]-pv[ids[i]]) for i in range(len(ids))];return np.r_[0,np.cumsum(lengths)/sum(lengths)]
  hf=fractions(hring);df=fractions(dring);bridge=[];ii=jj=0
  center=local[hring+dring][:,[0,2]].mean(0)
  while ii<len(hring) or jj<len(dring):
   if ii<len(hring) and (jj>=len(dring) or hf[ii+1]<=df[jj+1]):
    tri=[hring[ii%len(hring)],hring[(ii+1)%len(hring)],dring[jj%len(dring)]];ii+=1
   else:tri=[hring[ii%len(hring)],dring[(jj+1)%len(dring)],dring[jj%len(dring)]];jj+=1
   a_,b_,c_=local[tri];normal=np.cross(b_-a_,c_-a_);radial=(a_+b_+c_)/3.;radial[0]-=center[0];radial[1]=0.;radial[2]-=center[1]
   if normal@radial<0:tri[1],tri[2]=tri[2],tri[1]
   bridge.append(tri)
  pt=np.concatenate([pt,np.array(bridge,dtype=int)]);seam=[nearest[0]]
  report['wrist_bridge']={'host_ring':len(hring),'donor_ring':len(dring),'triangles':len(bridge),'duplicated_host_boundary_has_identical_position_and_weights':True}
  count=len(v);v=np.concatenate([v,pv]);j=np.concatenate([j,pj]);w=np.concatenate([w,pw]);n=np.concatenate([n,pn]);uv=np.concatenate([uv,patchuv]);tris=np.concatenate([tris[keep],pt+count]);used,remap=np.unique(tris,return_inverse=True)
  v=v[used];j=j[used];w=w[used];n=n[used];uv=uv[used];tris=remap.reshape(-1,3)
  dense=np.zeros((len(v),len(updated)))
  for k in range(4):np.add.at(dense,(np.arange(len(v)),j[:,k]),w[:,k])
  shares=dense[:,[slot for name,slot in bones.items() if 'LeftHand' in name]].sum(1)
  local=(np.c_[v,np.ones(len(v))]@inv[hand].T)[:,:3]
  selected_faces=np.all((shares>.5)[tris],axis=1)&np.all((local[:,1]>0.)[tris],axis=1)
  from refine import refine
  v,dense,tris,extra,newnormals=refine(v,dense,tris,selected_faces,{'uv':uv,'normal':n})
  uv=extra['uv'];n=extra['normal'];shares=dense[:,[slot for name,slot in bones.items() if 'LeftHand' in name]].sum(1);local=(np.c_[v,np.ones(len(v))]@inv[hand].T)[:,:3];smooth=(shares>.5)&(local[:,1]>.005);n[smooth]=newnormals[smooth]
  # Le donneur comporte deux petites boucles ouvertes au poignet : les fermer
  # explicitement, après le raccord, sans déplacer ni inventer d'influences.
  _,weld=weld_points(v);edges={}
  for tri in tris:
   for x,y in [(tri[0],tri[1]),(tri[1],tri[2]),(tri[2],tri[0])]:edges.setdefault(tuple(sorted((int(weld[x]),int(weld[y])))),[]).append((int(x),int(y)))
  remaining=[]
  for rows in edges.values():
   if len(rows)!=1:continue
   x,y=rows[0];at=(local[x]+local[y])*.5
   if -.11<at[1]<.02 and np.linalg.norm(at[[0,2]])<.06:remaining.append((x,y))
  caps=[];loops=[]
  while remaining:
   x,y=remaining.pop();loop=[x,y]
   while weld[loop[-1]]!=weld[loop[0]]:
    found=next((i for i,(u,z) in enumerate(remaining) if weld[u]==weld[loop[-1]] or weld[z]==weld[loop[-1]]),None)
    assert found is not None,'Boucle de poignet non orientable'
    u,z=remaining.pop(found);loop.append(z if weld[u]==weld[loop[-1]] else u)
   loop=loop[:-1];assert 3<=len(loop)<=8;loops.append(len(loop))
   for k in range(1,len(loop)-1):
    cap=[loop[0],loop[k+1],loop[k]];a_,b_,c_=local[cap];radial=(a_+b_+c_)/3.;radial[1]=0.
    if np.cross(b_-a_,c_-a_)@radial<0:cap[1],cap[2]=cap[2],cap[1]
    caps.append(cap)
  if caps:tris=np.concatenate([tris,np.array(caps,dtype=np.uint32)])
  report['wrist_closed_loops']=loops;report['wrist_cap_triangles']=len(caps)
  j=np.argsort(dense,axis=1)[:,-4:];w=np.take_along_axis(dense,j,axis=1);w/=w.sum(1,keepdims=True)
  used=np.arange(len(v));remap=tris.reshape(-1)
  report['geometry']={'vertices':len(v),'triangles':len(tris),'selected_refinement_faces':int(selected_faces.sum())}
  for key,values,kind,component in [('POSITION',v[used].astype(np.float32),'VEC3',5126),('NORMAL',n[used].astype(np.float32),'VEC3',5126),('TEXCOORD_0',uv[used].astype(np.float32),'VEC2',5126),('JOINTS_0',j[used].astype(np.uint16),'VEC4',5123),('WEIGHTS_0',w[used].astype(np.float32),'VEC4',5126)]:a[key]=append(values,kind,component)
  p['indices']=append(remap.reshape(-1).astype(np.uint32),'SCALAR',5125);report['donor_patch']={'vertices_with_bridge':len(pv),'triangles_with_bridge':len(pt)};modified=True
assert modified
for image in g.get('images',[]):
 texture=ROOT/'assets/personnages/akissi'/('akissi_'+str(image['name'])+'.jpg')
 if texture.exists():image['uri']='../'+texture.name;image.pop('bufferView',None)
g,out=compact(g,out);g['buffers'][0]['byteLength']=len(out);g.setdefault('extras',{})['akissi_hand_provenance']={'source_sha256':report['source_sha256'],'donor_sha256':report['donor_sha256']};header=json.dumps(g,separators=(',',':')).encode();header+=b' '*(-len(header)%4);out.extend(b'\0'*(-len(out)%4));raw=struct.pack('<4sII',b'glTF',2,28+len(header)+len(out))+struct.pack('<I4s',len(header),b'JSON')+header+struct.pack('<I4s',len(out),b'BIN\0')+out;TARGET.parent.mkdir(parents=True,exist_ok=True);TARGET.write_bytes(raw);report.update({'bytes':len(raw),'joints':len(skin['joints']),'target_sha256':hashlib.sha256(raw).hexdigest()});args.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n');print('GRAFT_COMPLETE',len(raw),'bones',len(skin['joints']))
