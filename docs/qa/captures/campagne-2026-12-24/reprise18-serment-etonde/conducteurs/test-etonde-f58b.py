import sys,json,hashlib,subprocess,time,shutil,os
from pathlib import Path
repo=Path.cwd();qa=Path('/private/tmp/codex-kossa-mother-play');sys.path.insert(0,str(repo/'tools/qa'))
from campaign_audit import isolated_profile
from compile_probe import compile_probe
tier=sys.argv[1];os.environ['TV_QA_ETONDE_SUPPORT']='/private/tmp/etonde-f58b-'+tier+'-support.json';assert tier in ['haut','moyen'];os.environ['TV_QA_TIER']=tier
os.environ['TV_QA_FUNERAL_SKIN']='/private/tmp/etonde-f58b-'+tier+'-skin.json'
os.environ['TV_QA_FUNERAL_PADDLES']='/private/tmp/etonde-f58b-'+tier+'-paddles.json'
meta=json.loads((qa/'build/source-mbanda-final.json').read_text());manifest=meta['sources'];overlay=[]
f='tests/integration/test_fleuve_stab.gd'

for path in overlay:manifest[path]=hashlib.sha256((qa/path).read_bytes()).hexdigest()
assert all(hashlib.sha256((qa/f).read_bytes()).hexdigest()==h for f,h in manifest.items());print(compile_probe(qa,'res://'+f)['ok'],flush=True)
(qa/f'build/etonde-f58b-{tier}.json').write_text(json.dumps({'tests':['res://'+f,'res://tests/integration/test_fleuve_funeral.gd','res://tests/unit/test_performance_palm.gd','res://tests/integration/test_apprenti_care.gd','res://tests/integration/test_fleuve_confession.gd','res://tests/unit/test_chapter9_story.gd','res://tests/integration/test_fleuve_pole_drop.gd','res://tests/integration/test_fleuve_bank_fall.gd','res://tests/integration/test_fleuve_boat_contact.gd','res://tests/integration/test_fleuve_paddle.gd','res://tests/integration/test_chenal_paddle.gd','res://tests/unit/test_ch9_staging.gd','res://tests/unit/test_i18n.gd','res://tests/unit/test_story_checkpoint.gd','res://tests/integration/test_gorge_surface_reference.gd','res://tests/integration/test_tamo_foot_support.gd','res://tests/integration/test_ngono_reference.gd','res://tests/integration/test_essomba_palace_performance.gd','res://tests/integration/test_etonde_oath.gd','res://tests/integration/test_player_moves.gd','res://tests/unit/test_body_moves.gd','res://tests/unit/test_performance_group_frame.gd'],'exit':True,'log_level':1,'pre_run_script':'res://build/qa_graphics_init.gd','post_run_script':'res://build/ekok_night_audio_drain.gd'}))
start=time.monotonic()
with isolated_profile(qa):
 with Path(f'/private/tmp/etonde-f58b-{tier}.log').open('w') as stream:
  p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--headless','--path',str(qa),'--audio-driver','Dummy','-s','addons/gut/gut_cmdln.gd',f'-gconfig=res://build/etonde-f58b-{tier}.json'],stdout=stream,stderr=subprocess.STDOUT,timeout=300)
 v={'source':meta['commit'],'patch_non_committe':{f:manifest[f] for f in overlay},'derive':[f for f,h in manifest.items() if hashlib.sha256((qa/f).read_bytes()).hexdigest()!=h],'code':p.returncode,'secondes_reelles':time.monotonic()-start,'headless':True,'audio':'Dummy'};Path(f'/private/tmp/etonde-f58b-{tier}.json').write_text(json.dumps(v,indent=2));print(v,Path(f'/private/tmp/etonde-f58b-{tier}.log').read_text()[-6000:])

assert p.returncode==0 and not v["derive"]
assert not any(tag in Path(f"/private/tmp/etonde-f58b-{tier}.log").read_text() for tag in ["SCRIPT ERROR","ERROR:","ObjectDB instances were leaked"])
