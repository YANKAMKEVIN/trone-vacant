import copy

def compact(document,blob):
 g=copy.deepcopy(document)
 for animation in g.get('animations',[]):
  used=sorted({c['sampler'] for c in animation['channels']});mapping={old:new for new,old in enumerate(used)};animation['samplers']=[animation['samplers'][i] for i in used]
  for channel in animation['channels']:channel['sampler']=mapping[channel['sampler']]
 refs=[]
 for mesh in g.get('meshes',[]):
  for p in mesh['primitives']:
   refs.extend((p['attributes'],key) for key in p['attributes'])
   if 'indices' in p:refs.append((p,'indices'))
   for target in p.get('targets',[]):refs.extend((target,key) for key in target)
 for skin in g.get('skins',[]):
  if 'inverseBindMatrices' in skin:refs.append((skin,'inverseBindMatrices'))
 for animation in g.get('animations',[]):
  for sampler in animation['samplers']:refs.extend([(sampler,'input'),(sampler,'output')])
 used=sorted({obj[key] for obj,key in refs});mapping={old:new for new,old in enumerate(used)};g['accessors']=[g['accessors'][i] for i in used]
 for obj,key in refs:obj[key]=mapping[obj[key]]
 views=[]
 for a in g['accessors']:
  if 'bufferView' in a:views.append((a,'bufferView'))
  for key in ['indices','values']:
   if key in a.get('sparse',{}):views.append((a['sparse'][key],'bufferView'))
 for image in g.get('images',[]):
  if 'bufferView' in image:views.append((image,'bufferView'))
 used=sorted({obj[key] for obj,key in views});mapping={old:new for new,old in enumerate(used)};out=bytearray();new=[]
 for index in used:
  v=g['bufferViews'][index].copy()
  if v.get('buffer',0)!=0 or v.get('extensions'):raise ValueError('Vue compressée ou autre buffer non pris en charge')
  while len(out)%4:out.append(0)
  start=v.get('byteOffset',0);data=blob[start:start+v['byteLength']];v['byteOffset']=len(out);v['buffer']=0;out.extend(data);new.append(v)
 for obj,key in views:obj[key]=mapping[obj[key]]
 g['bufferViews']=new;g['buffers']=[{'byteLength':len(out)}]
 return g,out
