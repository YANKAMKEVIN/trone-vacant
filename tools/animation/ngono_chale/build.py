"""Dérivé du châle partagé : drapé court sur les vrais corps, deux états correctifs."""
import argparse,hashlib,json,struct,sys
from pathlib import Path
import numpy as np
from mathutils import Vector,kdtree
from mathutils.bvhtree import BVHTree
sys.path.insert(0,str(Path(__file__).parent.parent/'robe_tamo'))
from glb_io import read_glb,accessor_array
from glb_compact import compact
p=argparse.ArgumentParser(description=__doc__)
for name in ['project','standing','fallen','target','report']:p.add_argument('--'+name,type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:]);source=a.project/'assets/personnages/variantes/acc_chale.glb';g,blob=read_glb(source);out=bytearray(blob)
def append(values,kind):
 values=np.ascontiguousarray(values,dtype=np.float32)
 while len(out)%4:out.append(0)
 vi=len(g['bufferViews']);raw=values.tobytes();g['bufferViews'].append({'buffer':0,'byteOffset':len(out),'byteLength':len(raw)});out.extend(raw)
 index=len(g['accessors']);g['accessors'].append({'bufferView':vi,'componentType':5126,'count':len(values),'type':kind,'min':values.min(0).tolist(),'max':values.max(0).tolist()});return index

def matrix(raw):
 result=np.eye(4);result[:3,:3]=np.array(raw[:3]).T;result[:3,3]=raw[3];return result

def collider(path):
 d=json.loads(path.read_text());row=d['meshes'][0];piece=d['accessories'][0];world=matrix(piece['world']);inverse=np.linalg.inv(world)
 points=(np.c_[row['posed'],np.ones(len(row['posed']))]@inverse.T)[:,:3]
 j=np.array(row['joints']);w=np.array(row['weights']);names=row['bone_names'];labels=[names[i] for i in j[np.arange(len(j)),np.argmax(w,axis=1)]]
 selected=np.array([any(word in label for word in ['Spine','Neck','Shoulder']) for label in labels]);tri=np.array(row['indices']).reshape(-1,3);tri=tri[np.all(selected[tri],axis=1)]
 skin=np.array(row['skinning']);basis=skin[:,:3,:].transpose(0,2,1);normals=np.einsum('nij,nj->ni',np.linalg.inv(basis).transpose(0,2,1),row['normals']);normals=normals@world[:3,:3]
 normals/=np.maximum(np.linalg.norm(normals,axis=1,keepdims=True),1e-12)
 bvh=BVHTree.FromPolygons([Vector(v) for v in points],tri.tolist(),all_triangles=True)
 return bvh,normals[tri].mean(1),piece

def normals(v,tri):
 # Soudure des coutures géométriques avant moyennage, couleurs inchangées.
 _,weld=np.unique(np.round(v,6),axis=0,return_inverse=True);n=np.zeros((weld.max()+1,3));cross=np.cross(v[tri[:,1]]-v[tri[:,0]],v[tri[:,2]]-v[tri[:,0]])
 for col in range(3):np.add.at(n,weld[tri[:,col]],cross)
 return n[weld]/np.maximum(np.linalg.norm(n[weld],axis=1,keepdims=True),1e-12)

states=[collider(a.standing),collider(a.fallen)];report={'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'standing_sha256':hashlib.sha256(a.standing.read_bytes()).hexdigest(),'fallen_sha256':hashlib.sha256(a.fallen.read_bytes()).hexdigest(),'method':'surface du thorax mesurée dans Godot ; état debout et état couché, sans simulation','offset_local_m':.007,'meshes':[]}
for mesh in g['meshes']:
 for primitive in mesh['primitives']:
  attrs=primitive['attributes'];v=accessor_array(g,blob,attrs['POSITION']).astype(float);colors=accessor_array(g,blob,attrs['COLOR_0']);tri=accessor_array(g,blob,primitive['indices']).reshape(-1,3).astype(int)
  cloth=colors[:,0]>colors[:,1]*1.3;brooch=~cloth;assert cloth.sum()>100 and brooch.sum()>4
  shapes=[]
  for bvh,outward,piece in states:
   tree=kdtree.KDTree(len(piece['vertices']))
   for i,point in enumerate(piece['vertices']):tree.insert(point,i)
   tree.balance();error=max(tree.find(point)[2] for point in v);assert error<.00001,('repère de pièce différent',error)
   new=v.copy();distances=[]
   for i in np.flatnonzero(cloth):
    point,normal,index,distance=bvh.find_nearest(Vector(v[i]));normal=np.array(normal)
    if normal@outward[index]<0:normal=-normal
    # Quelques plis fins, la surface reste à l'extérieur du thorax.
    offset=.007+.0015*np.sin(i*1.7)**2
    new[i]=np.array(point)+normal*offset;distances.append(float(distance))
   # La projection peut confondre deux sommets voisins sur une même arête du thorax.
   # Un déplacement tangent millimétrique, soudé aux coutures d’origine, évite les faces nulles.
   repaired=0
   for iteration in range(8):
    area=np.linalg.norm(np.cross(new[tri[:,1]]-new[tri[:,0]],new[tri[:,2]]-new[tri[:,0]]),axis=1)*.5
    bad=np.flatnonzero(area<1e-9)
    if not len(bad):break
    for face in bad:
     ids=tri[face];assert np.all(cloth[ids]),'broche dégénérée'
     _,normal,index,_=bvh.find_nearest(Vector(new[ids[2]]));normal=np.array(normal)
     if normal@outward[index]<0:normal=-normal
     edge=new[ids[1]]-new[ids[0]]
     direction=np.cross(normal,edge)
     if np.linalg.norm(direction)<1e-8:direction=np.cross(normal,[1.,0.,0.])
     if np.linalg.norm(direction)<1e-8:direction=np.cross(normal,[0.,0.,1.])
     direction/=np.linalg.norm(direction)
     welded=np.all(np.abs(v-v[ids[2]])<1e-6,axis=1)&cloth
     new[welded]+=direction*.0015;repaired+=1
   assert np.all(np.linalg.norm(np.cross(new[tri[:,1]]-new[tri[:,0]],new[tri[:,2]]-new[tri[:,0]]),axis=1)>.0000000002)
   # La broche conserve sa géométrie ; seul son ancrage suit le tissu.
   center=v[brooch].mean(0);point,normal,index,_=bvh.find_nearest(Vector(center));normal=np.array(normal)
   if normal@outward[index]<0:normal=-normal
   cloth_tri=tri[np.all(cloth[tri],axis=1)];fabric=BVHTree.FromPolygons([Vector(point_) for point_ in new],cloth_tri.tolist(),all_triangles=True)
   anchor,_,_,_=fabric.find_nearest(Vector(np.array(point)+normal*.008))
   relative=v[brooch]-center;clearance=.001-float((relative@normal).min())
   new[brooch]=relative+np.array(anchor)+normal*clearance
   shapes.append(new);report['meshes'].append({'state':len(shapes)-1,'repaired_projected_faces':repaired,'cloth_vertices':int(cloth.sum()),'brooch_vertices':int(brooch.sum()),'mean_original_gap_local_m':float(np.mean(distances)),'max_original_gap_local_m':float(max(distances))})
  base,fallen=shapes;nb=normals(base,tri);nf=normals(fallen,tri)
  attrs['POSITION']=append(base,'VEC3');attrs['NORMAL']=append(nb,'VEC3')
  primitive['targets']=[{'POSITION':append(fallen-base,'VEC3'),'NORMAL':append(nf-nb,'VEC3')}]
  mesh['weights']=[0.];mesh.setdefault('extras',{})['targetNames']=['ChaleNgono_couche'];report['vertices']=len(v);report['triangles']=len(tri)
g,out=compact(g,out);g['buffers'][0]['byteLength']=len(out);g.setdefault('extras',{})['ngono_chale']=report
header=json.dumps(g,separators=(',',':')).encode();header+=b' '*(-len(header)%4);out.extend(b'\0'*(-len(out)%4));raw=struct.pack('<4sII',b'glTF',2,28+len(header)+len(out))+struct.pack('<I4s',len(header),b'JSON')+header+struct.pack('<I4s',len(out),b'BIN\0')+out
a.target.parent.mkdir(parents=True,exist_ok=True);a.target.write_bytes(raw);report['target_sha256']=hashlib.sha256(raw).hexdigest();a.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n');print('NGONO_SHAWL_COMPLETE',json.dumps(report,ensure_ascii=False))
