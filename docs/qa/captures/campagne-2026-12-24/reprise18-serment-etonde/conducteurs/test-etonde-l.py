import sys,subprocess,json,time,os
from pathlib import Path
repo=Path.cwd();qa=Path('/private/tmp/codex-kossa-mother-play');sys.path.insert(0,str(repo/'tools/qa'))
from campaign_audit import isolated_profile
from compile_probe import compile_probe
tier=sys.argv[1];assert tier in ['haut','moyen'];os.environ['TV_QA_TIER']=tier;os.environ['TV_QA_ETONDE_SUPPORT']='/private/tmp/etonde-l-'+tier+'-support.json'
print(compile_probe(qa,'res://tests/integration/test_etonde_oath.gd')['ok'],flush=True)
with isolated_profile(qa):
 start=time.monotonic()
 with Path('/private/tmp/etonde-quality-l-'+tier+'.log').open('w') as stream:
  p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--headless','--path',str(qa),'--audio-driver','Dummy','-s','addons/gut/gut_cmdln.gd','-gconfig=res://build/etonde_target/gut-quality.json'],stdout=stream,stderr=subprocess.STDOUT,timeout=120)
 print(p.returncode,time.monotonic()-start,Path('/private/tmp/etonde-quality-l-'+tier+'.log').read_text()[-2000:])
