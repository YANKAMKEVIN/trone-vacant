import sys,json,hashlib,subprocess,time
from pathlib import Path
root=Path.cwd();qa=Path('/private/tmp/codex-adjo-prototype-play');sys.path.insert(0,str(root/'tools/qa'))
from campaign_audit import isolated_profile
from compile_probe import compile_probe
variant=sys.argv[1]
meta=json.loads((qa/'build/source-mbanda-final.json').read_text());manifest=meta['sources']
files=['data/recit/interpretation_3d.json','game/story/performance_decor.gd','game/story/performance_objects.gd'];patch={file:hashlib.sha256((qa/file).read_bytes()).hexdigest() for file in files}
assert all(hashlib.sha256((qa/f).read_bytes()).hexdigest()==patch.get(f,h) for f,h in manifest.items())
width=960 if '960' in variant else 1170
print(compile_probe(qa,'res://build/rive_target/impl.gd')['ok'],flush=True)
out=Path('/private/tmp/rive-target-'+variant);assert not out.exists()
with isolated_profile(qa):
 cfg=qa/'override.cfg';original=cfg.read_text();cfg.write_text(original+'\n[display]\nwindow/size/mode=1\n')
 try:
  start=time.monotonic()
  with Path('/private/tmp/rive-target-'+variant+'.log').open('w') as stream:
   p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--path',str(qa),'--audio-driver','Dummy','--resolution',str(width)+'x540','--fixed-fps','24','--disable-vsync','--disable-render-loop','-s','res://build/rive_target/run.gd','--','--qa-nom='+variant],stdout=stream,stderr=subprocess.STDOUT,timeout=180)
  bad=[f for f,h in manifest.items() if hashlib.sha256((qa/f).read_bytes()).hexdigest()!=patch.get(f,h)]
  log=Path('/private/tmp/rive-target-'+variant+'.log').read_text();v={'source':meta['commit'],'patch_QA':patch,'prototype_hors_jeu':bool(patch),'code':p.returncode,'secondes_reelles':time.monotonic()-start,'derive':bad,'audio':'Dummy','profil_isole':True,'minimise_des_creation':True,'resolution':[width,540]};Path('/private/tmp/rive-target-'+variant+'-execution.json').write_text(json.dumps(v,indent=2));print(v,flush=True)
  assert p.returncode==0 and not bad and not any(tag in log for tag in ['SCRIPT ERROR','ERROR:','WARNING:'])
 finally:cfg.write_text(original)
