import numpy as np
from mathutils import kdtree

def weld_points(positions):
 tree=kdtree.KDTree(len(positions))
 for i,point in enumerate(positions):tree.insert(point,i)
 tree.balance();parent=list(range(len(positions)))
 def root(i):
  while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
  return i
 for i,point in enumerate(positions):
  for _,j,_ in tree.find_range(point,.000002):
   a,b=root(i),root(int(j))
   if a!=b:parent[max(a,b)]=min(a,b)
 _,first,weld=np.unique([root(i) for i in range(len(positions))],return_index=True,return_inverse=True)
 return first,weld


def refine(positions, dense, triangles, selected, attributes):
 first,weld=weld_points(positions)
 points=positions[first];weights=dense[first];faces=weld[triangles];edges={};neighbors=[set() for _ in points];incident=[set() for _ in points]
 for index,(a,b,c) in enumerate(faces):
  for v in [a,b,c]:incident[v].add(index)
  for x,y,z in [(a,b,c),(b,c,a),(c,a,b)]:
   edges.setdefault(tuple(sorted([int(x),int(y)])),[]).append((index,int(z)));neighbors[x].add(int(y));neighbors[y].add(int(x))
 eligible={key:value for key,value in edges.items() if len(value)==2 and all(selected[row[0]] for row in value)}
 smooth=points.copy();smooth_weights=weights.copy()
 for i in np.unique(faces[selected]):
  if incident[i] and all(selected[j] for j in incident[i]):
   adjacent=sorted(neighbors[i]);n=len(adjacent)
   if n<3:continue
   beta=3/16 if n==3 else 3/(8*n)
   smooth[i]=(1-n*beta)*points[i]+beta*points[adjacent].sum(0);smooth_weights[i]=(1-n*beta)*weights[i]+beta*weights[adjacent].sum(0)
 result=list(smooth[weld]);skin=list(smooth_weights[weld]);extras={k:list(v) for k,v in attributes.items()};midpoints={};new_faces=[]
 def midpoint(a,b):
  raw=tuple(sorted([int(a),int(b)]));key=tuple(sorted([int(weld[a]),int(weld[b])]))
  if key not in eligible:return None
  if raw in midpoints:return midpoints[raw]
  x,y=key;opposite=[row[1] for row in eligible[key]];index=len(result)
  result.append(3/8*(points[x]+points[y])+1/8*points[opposite].sum(0));skin.append(3/8*(weights[x]+weights[y])+1/8*weights[opposite].sum(0))
  for k,v in attributes.items():extras[k].append((v[a]+v[b])*.5)
  midpoints[raw]=index;return index
 for a,b,c in triangles:
  ab,bc,ca=midpoint(a,b),midpoint(b,c),midpoint(c,a);n=sum(v is not None for v in [ab,bc,ca])
  if n==3:new_faces.extend([(a,ab,ca),(ab,b,bc),(ca,bc,c),(ab,bc,ca)])
  elif n==0:new_faces.append((a,b,c))
  elif n==1:
   if ab is not None:new_faces.extend([(a,ab,c),(ab,b,c)])
   elif bc is not None:new_faces.extend([(b,bc,a),(bc,c,a)])
   else:new_faces.extend([(c,ca,b),(ca,a,b)])
  else:
   if ab is None:new_faces.extend([(c,ca,bc),(ca,a,b),(ca,b,bc)])
   elif bc is None:new_faces.extend([(a,ab,ca),(ab,b,c),(ab,c,ca)])
   else:new_faces.extend([(b,bc,ab),(bc,c,a),(bc,a,ab)])
 result=np.array(result);new_faces=np.array(new_faces,dtype=np.uint32);vectors=np.cross(result[new_faces[:,1]]-result[new_faces[:,0]],result[new_faces[:,2]]-result[new_faces[:,0]])
 first,weld=weld_points(result);normals=np.zeros((len(first),3))
 for column in range(3):np.add.at(normals,weld[new_faces[:,column]],vectors)
 normals/=np.maximum(np.linalg.norm(normals,axis=1,keepdims=True),1e-12)
 return result,np.array(skin),new_faces,{k:np.array(v) for k,v in extras.items()},normals[weld]
