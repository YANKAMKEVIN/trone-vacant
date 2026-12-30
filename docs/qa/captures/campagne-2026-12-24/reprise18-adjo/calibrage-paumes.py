import json,struct,hashlib,sys
from pathlib import Path
r=Path.cwd();sys.path.insert(0,str(r/'tools/qa'));from calibrate_ndeye_support import calibrate
p=r/'assets/personnages/ahou/ahou.glb';data=p.read_bytes();n=struct.unpack_from('<I',data,12)[0];g=json.loads(data[20:20+n]);binary=data[28+n:]
def accessor(idx):
 a=g['accessors'][idx];v=g['bufferViews'][a['bufferView']];code={5126:'f',5123:'H',5121:'B',5125:'I'}[a['componentType']];cnt={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];fmt='<'+code*cnt;size=struct.calcsize(fmt);offset=v.get('byteOffset',0)+a.get('byteOffset',0);stride=v.get('byteStride',size)
 return [struct.unpack_from(fmt,binary,offset+i*stride) for i in range(a['count'])]
def mat(row):return [[row[c*4+i] for c in range(4)] for i in range(4)]
def mul(m,p):return [sum(m[i][j]*p[j] for j in range(4)) for i in range(4)]
def inv(m):
 a=[row[:]+[float(i==j) for j in range(4)] for i,row in enumerate(m)]
 for i in range(4):
  k=max(range(i,4),key=lambda j:abs(a[j][i]));a[i],a[k]=a[k],a[i];v=a[i][i];a[i]=[x/v for x in a[i]]
  for j in range(4):
   if j!=i:
    v=a[j][i];a[j]=[x-v*y for x,y in zip(a[j],a[i])]
 return [row[4:] for row in a]
skin=g['skins'][0];names=[g['nodes'][n]['name'] for n in skin['joints']];ib=[mat(row) for row in accessor(skin['inverseBindMatrices'])];glob=[inv(row) for row in ib]
prim=next(m for m in g['meshes'] if m.get('name')=='unamedmesh')['primitives'][0];attrs=prim['attributes'];vertices=accessor(attrs['POSITION']);joints=accessor(attrs['JOINTS_0']);weights=accessor(attrs['WEIGHTS_0']);used=sorted({x[0] for x in accessor(prim['indices'])});labels=[names[j[max(range(len(w)),key=lambda i:w[i])]] for j,w in zip(joints,weights)];reports={};palms={}
for side in ['Left','Right']:
 hand=names.index('mixamorig_'+side+'Hand');rows=[];error=0
 for i in used:
  if side+'Hand' not in labels[i]:continue
  point=mul(ib[hand],list(vertices[i])+[1]);rebuilt=mul(glob[hand],point);error=max(error,sum((a-b)**2 for a,b in zip(rebuilt[:3],vertices[i]))**.5);rows.append({'bone':labels[i].replace(side,'Left'),'point':point[:3]})
 knuckles=[]
 for finger in ['Index','Middle','Ring','Pinky']:
  bone=names.index('mixamorig_'+side+'Hand'+finger+'1');knuckles.append(mul(ib[hand],[glob[bone][i][3] for i in range(4)])[:3])
 source={'rest_error_max':error,'missing_bindings':0,'world_scale':1,'whole_hand':{'Left':rows},'palm_frames':{'Left':{'knuckles':knuckles}}};report=calibrate(source,15);reports[side]=report;palms[side]=report['paume']
Path('/private/tmp/adjo-paumes-proposees.json').write_text(json.dumps({'modele':str(p.relative_to(r)),'sha256':hashlib.sha256(data).hexdigest(),'paumes':palms,'mesures':reports},ensure_ascii=False,indent=2)+'\n');print(json.dumps(palms))
