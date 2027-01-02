import sys,subprocess,time,json,hashlib
from pathlib import Path
r=Path.cwd();copy=Path('/private/tmp/codex-adjo-prototype-play');sys.path.insert(0,str(r/'tools/qa'))
from campaign_audit import isolated_profile
manifest=json.loads((copy/'build/source-mbanda-final.json').read_text())['sources'];out=r/'build/qa-campagne/reprise18/fleuve-572d081b-2d-drain';out.mkdir(parents=True,exist_ok=False)
assert all(hashlib.sha256((copy/f).read_bytes()).hexdigest()==h for f,h in manifest.items()),'Source périmée avant lancement'
with isolated_profile(copy):
 cfg=copy/'override.cfg';original=cfg.read_text();cfg.write_text(original+'\n[display]\nwindow/size/mode=1\n')
 try:
  start=time.monotonic()
  with (out/'moteur.log').open('w') as stream:
   p=subprocess.run(['nice','-n','10','/opt/homebrew/bin/godot','--path',str(copy),'--audio-driver','Dummy','--resolution','1170x540','--fixed-fps','60','--disable-vsync','--disable-render-loop','-s','res://build/fleuve_572d_2d_drain/run_clean.gd','--','--bot=chapitre9','--depart=chapitre9','--langue=fr'],stdout=stream,stderr=subprocess.STDOUT,timeout=240)
  import shutil
  shutil.copy2('/private/tmp/codex-fleuve-572d-2d-drain/final-save.json',out/'final-save.json')
  state=json.loads((out/'final-save.json').read_text())['payload']
  assert state['flags'].get('combat.silure_fleuve') and state['bestiaire']['combat']['grand_silure']['vaincus']>=1
  log=(out/'moteur.log').read_text();bad=[f for f,h in manifest.items() if hashlib.sha256((copy/f).read_bytes()).hexdigest()!=h];v={'code':p.returncode,'secondes_reelles':time.monotonic()-start,'source':json.loads((copy/'build/source-mbanda-final.json').read_text())['commit'],'fichiers_figes':len(manifest),'derive':bad,'audio':'Dummy','progression_reussie':'BOT RÉUSSI' in log,'erreurs_materiau':log.count('ERROR: Parameter "material" is null.'),'erreurs_script':log.count('SCRIPT ERROR'),'controle_natif_minimise':True};(out/'execution.json').write_text(json.dumps(v,indent=2));print(v,flush=True);assert p.returncode==0 and not bad and v['progression_reussie'] and not any(tag in log for tag in ['SCRIPT ERROR','ERROR:','WARNING:'])
 finally:cfg.write_text(original)
