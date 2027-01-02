import sys,json,hashlib,subprocess,time,shutil
from pathlib import Path
repo=Path.cwd();qa=Path('/private/tmp/codex-kossa-mother-play');sys.path.insert(0,str(repo/'tools/qa'))
from campaign_audit import isolated_profile
from compile_probe import compile_probe
meta=json.loads((qa/'build/source-mbanda-final.json').read_text());manifest=meta['sources'];overlay=[]
f='tests/integration/test_fleuve_boat_contact.gd'
assert all(hashlib.sha256((qa/f).read_bytes()).hexdigest()==h for f,h in manifest.items());print(compile_probe(qa,'res://'+f)['ok'],flush=True)
(qa/'build/boat-paddle-baace.json').write_text(json.dumps({'tests':['res://'+f,'res://tests/integration/test_fleuve_paddle.gd','res://tests/integration/test_fleuve_bank_fall.gd','res://tests/integration/test_chenal_paddle.gd','res://tests/unit/test_ch9_staging.gd'],'exit':True,'log_level':1,'post_run_script':'res://build/ekok_night_audio_drain.gd'}))
start=time.monotonic()
with isolated_profile(qa):
 with Path('/private/tmp/boat-paddle-baace.log').open('w') as stream:
  p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--headless','--path',str(qa),'--audio-driver','Dummy','-s','addons/gut/gut_cmdln.gd','-gconfig=res://build/boat-paddle-baace.json'],stdout=stream,stderr=subprocess.STDOUT,timeout=120)
 v={'source':meta['commit'],'patch_non_committe':{f:manifest[f] for f in overlay},'derive':[f for f,h in manifest.items() if hashlib.sha256((qa/f).read_bytes()).hexdigest()!=h],'code':p.returncode,'secondes_reelles':time.monotonic()-start,'headless':True,'audio':'Dummy'};Path('/private/tmp/boat-paddle-baace.json').write_text(json.dumps(v,indent=2));print(v,Path('/private/tmp/boat-paddle-baace.log').read_text()[-6000:])
