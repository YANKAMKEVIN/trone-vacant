"""Lecture des GLB non compressés (numpy fourni par Blender)."""
import json,struct
from pathlib import Path
import numpy as np
def read_glb(path):
 raw=Path(path).read_bytes();size=struct.unpack_from('<I',raw,12)[0];return json.loads(raw[20:20+size]),raw[28+size:]

def accessor_array(g,b,i):
 a=g['accessors'][i];v=g['bufferViews'][a['bufferView']];dt={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}[a['componentType']];n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];start=v.get('byteOffset',0)+a.get('byteOffset',0);stride=v.get('byteStride',np.dtype(dt).itemsize*n);out=np.ndarray((a['count'],n),dtype=dt,buffer=b,offset=start,strides=(stride,np.dtype(dt).itemsize)).copy()
 if a.get('normalized') and a['componentType']!=5126:out=np.maximum(-1.,out.astype(float)/np.iinfo(dt).max)
 return out


