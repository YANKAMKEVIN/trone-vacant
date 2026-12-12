"""Essai : pose la tête refaite (buste TRELLIS) sur le corps du jeu et rend avant / après.
blender -b -P poser_tete.py -- corps.glb buste.glb dossier_sortie nom"""
import bpy, sys, math, bmesh
import numpy as np
from mathutils import Vector, Matrix
from mathutils.kdtree import KDTree
corps, buste, out, nom = sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
def charge(p):
    avant=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p)
    neufs=[o for o in bpy.data.objects if o not in avant]
    ms=[o for o in neufs if o.type=='MESH' and len(o.data.vertices)>100]
    bpy.ops.object.select_all(action='DESELECT')
    for o in ms: o.select_set(True)
    bpy.context.view_layer.objects.active=ms[0]
    if len(ms)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active
    m=o.matrix_world.copy(); o.parent=None
    for mod in list(o.modifiers): o.modifiers.remove(mod)
    o.data.transform(m); o.matrix_world=Matrix.Identity(4)
    return o
A=charge(corps); B=charge(buste)
def pts(o): return np.array([v.co[:] for v in o.data.vertices])
def profil(P,frac):
    """Cou : tranche la plus étroite sous le plus large de la tête."""
    top=P[:,2].max(); h=P[:,2].max()-P[:,2].min(); zs=np.linspace(top,top-frac*h,60)
    w=[]
    for a,b in zip(zs[:-1],zs[1:]):
        q=P[(P[:,2]<=a)&(P[:,2]>b)]; w.append(np.ptp(q[:,0]) if len(q)>2 else np.nan)
    w=np.array(w); n=len(w); i0=int(np.nanargmax(w[:int(n*0.6)])); k=i0+int(np.nanargmin(w[i0:]))
    return top,zs[k],w[i0],w[k]
PA,PB=pts(A),pts(B)
ta,na,wa,_=profil(PA,0.16); tb,nb,wb,_=profil(PB,0.62)
print("INFO corps top/cou/largeur",ta,na,wa,"buste",tb,nb,wb)
s=(ta-na)/(tb-nb)
ha=PA[PA[:,2]>na]; hb=PB[PB[:,2]>nb]
T=lambda P,s,R,t: s*(P@R.T)+t
R=np.eye(3); t=np.array([*(ha[:,:2].mean(0)-s*hb[:,:2].mean(0)), na-s*nb])
kd=KDTree(len(hb))
rng=np.random.default_rng(0)
cible=ha[rng.permutation(len(ha))[:3000]]
for it in range(40):
    Q=T(hb,s,R,t); kd=KDTree(len(Q))
    for i,q in enumerate(Q): kd.insert(q,i)
    kd.balance()
    idx=[];d=[]
    for c in cible:
        _,i,dist=kd.find(c); idx.append(i); d.append(dist)
    d=np.array(d); ok=d<=np.quantile(d,0.8)
    X=hb[np.array(idx)][ok]; Y=cible[ok]
    mx,my=X.mean(0),Y.mean(0); U,D,Vt=np.linalg.svd((Y-my).T@(X-mx)/len(X))
    E=np.eye(3); E[2,2]=np.sign(np.linalg.det(U@Vt)); R=U@E@Vt
    s=np.trace(np.diag(D)@E)/((X-mx)**2).sum(1).mean(); t=my-s*R@mx
print("INFO echelle",s,"rotation deg",math.degrees(math.acos(min(1,(np.trace(R)-1)/2))),"ecart median",np.median(d),"pour une tete de",ta-na)
M=np.eye(4); M[:3,:3]=s*R; M[:3,3]=t
B.data.transform(Matrix(M.tolist()))
h=PA[:,2].max()-PA[:,2].min()
coupe=na-0.004*h
def couper(o,z,haut):
    bm=bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,z),plane_no=(0,0,1),clear_outer=haut,clear_inner=not haut)
    bm.to_mesh(o.data); bm.free()
def rendre(tag,objs):
    sc=bpy.context.scene; sc.render.engine='BLENDER_WORKBENCH'; sc.view_settings.view_transform='Standard'
    sh=sc.display.shading; sh.light='STUDIO'; sh.color_type='TEXTURE'; sc.display.render_aa='16'
    for o in (A,B,A2): o.hide_render=o not in objs
    w=bpy.data.worlds.new('w'); sc.world=w; w.color=(0.12,0.12,0.12)
    sc.render.resolution_x=sc.render.resolution_y=640
    c=Vector((ha[:,0].mean(),ha[:,1].mean(),na+0.30*(ta-na)))
    for ang in (0,40,90,180):
        cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; cam.ortho_scale=0.24*h; cam.clip_end=100*h
        co=bpy.data.objects.new('c',cam); sc.collection.objects.link(co)
        a=math.radians(ang); co.location=c+Vector((math.sin(a)*3*h,-math.cos(a)*3*h,0)); co.rotation_euler=(math.pi/2,0,a); sc.camera=co
        sc.render.filepath=f"{out}/{nom}_{tag}_{ang}.png"; bpy.ops.render.render(write_still=True)
A2=A.copy(); A2.data=A.data.copy(); bpy.context.scene.collection.objects.link(A2)
rendre('avant',[A])
couper(B,coupe-0.006*h,False); couper(A2,coupe,True)
rendre('apres',[A2,B])
print("INFO tete triangles",sum(len(f.vertices)-2 for f in B.data.polygons))
bpy.ops.object.select_all(action='DESELECT'); B.select_set(True); bpy.context.view_layer.objects.active=B; B.name='tete'
bpy.ops.export_scene.gltf(filepath=f"{out}/{nom}_tete_posee.glb",export_format='GLB',use_selection=True,export_image_format='JPEG',export_jpeg_quality=90)
