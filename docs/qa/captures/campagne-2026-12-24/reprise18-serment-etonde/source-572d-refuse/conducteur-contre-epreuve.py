import sys,subprocess,json,time,hashlib,os
from pathlib import Path
repo=Path.cwd();qa=Path('/private/tmp/codex-adjo-prototype-play');sys.path.insert(0,str(repo/'tools/qa'))
from campaign_audit import isolated_profile
from compile_probe import compile_probe
os.environ['TV_QA_TIER']='haut';meta=json.loads((qa/'build/source-mbanda-final.json').read_text());allowed=['tests/helpers/skin_contact_probe.gd'];manifest=meta['sources'];overlay={f:hashlib.sha256((qa/f).read_bytes()).hexdigest() for f in allowed}
assert not [f for f,h in manifest.items() if f not in allowed and hashlib.sha256((qa/f).read_bytes()).hexdigest()!=h]
print(compile_probe(qa,'res://build/etonde_target/before_regression.gd')['ok'],flush=True)
for kind in ['entering_the_take','real_arrival_directions']:
 with isolated_profile(qa):
  start=time.monotonic();log=Path('/private/tmp/etonde-before-signed-'+kind+'.log')
  with log.open('w') as stream:p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--headless','--path',str(qa),'--audio-driver','Dummy','-s','addons/gut/gut_cmdln.gd','-gconfig=res://build/etonde_target/gut-before-'+kind+'.json'],stdout=stream,stderr=subprocess.STDOUT,timeout=120)
  text=log.read_text();result={'source':meta['commit'],'test':kind,'profil':'haut','overlay_instrumentation':overlay,'script_sha256':hashlib.sha256((qa/'build/etonde_target/before_regression.gd').read_bytes()).hexdigest(),'code_gut':p.returncode,'secondes_reelles':time.monotonic()-start,'echec_attendu_reproduit':p.returncode==1,'derive':[f for f,h in manifest.items() if hashlib.sha256((qa/f).read_bytes()).hexdigest()!=overlay.get(f,h)],'headless':True,'audio':'Dummy'}
  Path('/private/tmp/etonde-before-signed-'+kind+'.json').write_text(json.dumps(result,indent=2));print(result,flush=True)
  assert p.returncode==1 and not result['derive'] and not any(tag in text for tag in ['SCRIPT ERROR','ERROR:','ObjectDB instances were leaked'])
