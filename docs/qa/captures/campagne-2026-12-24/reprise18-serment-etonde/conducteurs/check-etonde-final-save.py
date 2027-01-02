import sys,json,time,subprocess,hashlib
from pathlib import Path
repo=Path.cwd();qa=Path('/private/tmp/codex-adjo-prototype-play');sys.path.insert(0,str(repo/'tools/qa'))
from campaign_audit import isolated_profile
from compile_probe import compile_probe
meta=json.loads((qa/'build/source-mbanda-final.json').read_text());manifest=meta['sources'];assert all(hashlib.sha256((qa/f).read_bytes()).hexdigest()==h for f,h in manifest.items())
print(compile_probe(qa,'res://build/etonde_target/save_check.gd')['ok'],flush=True)
(qa/'build/etonde_target/gut-save.json').write_text(json.dumps({'tests':['res://build/etonde_target/save_check.gd'],'exit':True,'log_level':1,'post_run_script':'res://build/ekok_night_audio_drain.gd'}))
start=time.monotonic();log=Path('/private/tmp/etonde-19274-final-save.log')
with isolated_profile(qa):
 with log.open('w') as stream:p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--headless','--path',str(qa),'--audio-driver','Dummy','-s','addons/gut/gut_cmdln.gd','-gconfig=res://build/etonde_target/gut-save.json'],stdout=stream,stderr=subprocess.STDOUT,timeout=120)
 v={'source':meta['commit'],'code':p.returncode,'secondes_reelles':time.monotonic()-start,'sources':len(manifest),'derive':[f for f,h in manifest.items() if hashlib.sha256((qa/f).read_bytes()).hexdigest()!=h],'headless':True,'audio':'Dummy'};Path('/private/tmp/etonde-19274-final-save.json').write_text(json.dumps(v,indent=2));print(v,log.read_text()[-2400:]);assert p.returncode==0 and not v['derive'] and not any(tag in log.read_text() for tag in ['SCRIPT ERROR','ERROR:','WARNING:','ObjectDB instances were leaked'])
